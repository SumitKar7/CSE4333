# Storage Service

This service stores:
- Video job metadata
- Audio output metadata

It provides lookup endpoints for checking processing status and audio file information.

Endpoints

POST /store/video
Stores initial video metadata.

POST /store/audio
Stores audio file metadata.

 GET /status/{video_id}
Returns status of video job.

 GET /audio/{video_id}
Returns audio file metadata.

Run Locally
uvicorn main:app --host 0.0.0.0 --port 9000


 Docker Build
docker build -t storage-service:latest .


Notes
- Uses in-memory storage only.
- No database required in this minimal version.
