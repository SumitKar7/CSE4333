import pika
import json
import os
import requests
from ffmpeg_utils import convert_to_audio

AUDIO_DIR = "/audio"
os.makedirs(AUDIO_DIR, exist_ok=True)

STORAGE_URL = os.getenv("STORAGE_HOST", "http://localhost:9000")
RABBIT_HOST = os.getenv("RABBIT_HOST", "localhost")

connection = pika.BlockingConnection(pika.ConnectionParameters(host=RABBIT_HOST))
channel = connection.channel()
channel.queue_declare(queue="video_jobs")

def callback(ch, method, properties, body):
    job = json.loads(body)
    video_path = job["file_path"]
    video_id = job["video_id"]

    output_path = f"{AUDIO_DIR}/{video_id}.mp3"
    convert_to_audio(video_path, output_path)

    try:
        requests.post(f"{STORAGE_URL}/store/audio", json={
            "video_id": video_id,
            "audio_path": output_path
        })
    except Exception as e:
        print("Failed to notify storage:", e)

channel.basic_consume(queue="video_jobs", on_message_callback=callback, auto_ack=True)

print("Converter worker started.")
channel.start_consuming()
