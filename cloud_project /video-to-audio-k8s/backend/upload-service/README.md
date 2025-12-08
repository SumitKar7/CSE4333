# Upload Service

The Upload Service receives video files from clients and:
1. Saves them locally
2. Sends metadata to the Storage Service
3. Publishes a video conversion job to RabbitMQ

 Endpoints

 POST /upload
Upload a video file in multipart/form-data.

Environment Variables
```bash
| Variable       | Description                       |
|----------------|-----------------------------------|
| STORAGE_HOST   | URL of storage service            |
| RABBIT_HOST    | RabbitMQ hostname                 |

```

Run Locally
uvicorn main:app --host 0.0.0.0 --port 8000

 Docker Build
docker build -t upload-service:latest


Notes
- Requires RabbitMQ running.
- Requires Storage Service reachable.

