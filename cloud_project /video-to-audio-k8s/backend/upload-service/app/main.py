from fastapi import FastAPI, UploadFile, File
from fastapi.responses import RedirectResponse
import pika
import json
import uuid
import os
import requests

app = FastAPI()

VIDEO_DIR = "/videos"
os.makedirs(VIDEO_DIR, exist_ok=True)

STORAGE_URL = os.getenv("STORAGE_HOST", "http://localhost:9000")
RABBIT_HOST = os.getenv("RABBIT_HOST", "localhost")

@app.get("/")
async def root():
    """Redirect to API documentation"""
    return RedirectResponse(url="/docs")

@app.post("/upload")
async def upload_video(file: UploadFile = File(...)):
    video_id = str(uuid.uuid4())
    file_path = f"{VIDEO_DIR}/{video_id}.mp4"

    # Save uploaded video
    with open(file_path, "wb") as f:
        f.write(await file.read())

    # Store video metadata
    try:
        requests.post(f"{STORAGE_URL}/store/video", json={
            "video_id": video_id,
            "status": "queued",
            "file_path": file_path
        })
    except Exception as e:
        print("Could not reach storage service:", e)

    # Publish to RabbitMQ
    try:
        connection = pika.BlockingConnection(
            pika.ConnectionParameters(host=RABBIT_HOST)
        )
        channel = connection.channel()
        channel.queue_declare(queue="video_jobs")
        channel.basic_publish(
            exchange="",
            routing_key="video_jobs",
            body=json.dumps({"video_id": video_id, "file_path": file_path})
        )
        connection.close()
    except Exception as e:
        print("RabbitMQ connection failed:", e)

    return {"status": "queued", "video_id": video_id}
