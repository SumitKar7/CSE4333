# Converter Service

Listens to RabbitMQ queue "video_jobs" and processes video files into MP3 audio using FFmpeg.

## Workflow

1. Receive message from RabbitMQ
2. Convert video → audio using ffmpeg_utils.py
3. Notify Storage Service with audio metadata

## Run Worker Locally

python3 worker.py


## Docker Build
docker build -t converter-service:latest .


## Requirements

- ffmpeg must be installed (handled in Dockerfile)
- RabbitMQ must be running