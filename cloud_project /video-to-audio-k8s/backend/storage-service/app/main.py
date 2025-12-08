from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

VIDEO_JOBS = {}
AUDIO_FILES = {}

class VideoJob(BaseModel):
    video_id: str
    status: str
    file_path: str | None = None

class AudioFile(BaseModel):
    video_id: str
    audio_path: str

@app.post("/store/video")
def store_video(job: VideoJob):
    VIDEO_JOBS[job.video_id] = job.dict()
    return {"stored": True}

@app.post("/store/audio")
def store_audio(audio: AudioFile):
    AUDIO_FILES[audio.video_id] = audio.dict()
    if audio.video_id in VIDEO_JOBS:
        VIDEO_JOBS[audio.video_id]["status"] = "completed"
    return {"stored": True}

@app.get("/status/{video_id}")
def get_status(video_id: str):
    return VIDEO_JOBS.get(video_id, {"error": "not found"})

@app.get("/audio/{video_id}")
def get_audio(video_id: str):
    return AUDIO_FILES.get(video_id, {"error": "not found"})
