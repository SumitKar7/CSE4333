##This readme file has not been updated it is based on the project mid point evaulation

# 🎵 Video-to-Audio Conversion Platform (Kubernetes + FastAPI + RabbitMQ)

A cloud-native microservices system that allows users to upload a video, converts it to audio (MP3), and provides endpoints for downloading the final audio output.

This project is fully containerized with Docker and deployed to Kubernetes.  
It uses asynchronous background workers powered by RabbitMQ.

---

## Features

- Upload any video file (MP4, MOV, MKV…)
- Asynchronous background audio conversion (FFmpeg)
- RabbitMQ message queue for job processing
- Distributed microservice architecture
- Kubernetes-ready YAML manifests
- Scalable worker deployment
- Storage service for retrieving final audio
- Upload service with public LoadBalancer access

---

## Microservice Architecture

The following is the folder structure of this project : 
 ```bash
video-to-audio-k8s/
│
|── aws-deployment
├── backend/
│   ├── upload-service/
│   │   ├── app/
│   │   │   ├── main.py
│   │   │   ├── requirements.txt
│   │   │   ├── Dockerfile
│   │   │   └── __init__.py
│   │   └── README.md
│   │
│   ├── storage-service/
│   │   ├── app/
│   │   │   ├── main.py
│   │   │   ├── requirements.txt
│   │   │   ├── Dockerfile
│   │   │   └── __init__.py
│   │   └── README.md
│   │
│   ├── converter-service/
│   │   ├── app/
│   │   │   ├── worker.py
│   │   │   ├── ffmpeg_utils.py
│   │   │   ├── requirements.txt
│   │   │   ├── Dockerfile
│   │   │   └── __init__.py
│   │   └── README.md
│
├── infrastructure/
│   ├── docker-compose/
│   │   └── docker-compose.yml
│   │
│   └── k8s/
│       ├── namespace.yaml
│       ├── rabbitmq.yaml
│       ├── upload-service.yaml
│       ├── storage-service.yaml
│       ├── converter-service.yaml
│       └── README.md
│
├── ui/
│   └── simple-upload-page/
│       ├── index.html
│       └── upload.js
│
└── README.md
```

---

## Docker Images

Each service must be built and pushed to Docker Hub:

```bash
docker build -t upload-service:latest backend/upload-service
docker tag upload-service:latest <dockerhub-username>/upload-service
docker push <dockerhub-username>/upload-service
```
Repeat for:
converter-service
storage-service


##  Kubernetes Deployment
1️⃣ Apply Namespace
```bash
kubectl apply -f infrastructure/k8s/namespace.yaml
```
2️⃣ Apply All Services
```bash
kubectl apply -f infrastructure/k8s/rabbitmq.yaml
kubectl apply -f infrastructure/k8s/storage-service.yaml
kubectl apply -f infrastructure/k8s/converter-service.yaml
kubectl apply -f infrastructure/k8s/upload-service.yaml
```

##  Verify Deployment
```bash 
kubectl get pods -n video-app
kubectl get svc -n video-app
```

### Expected output:
``` bash
NAME                  READY   STATUS    RESTARTS   AGE
upload-service        1/1     Running   0          1m
converter-service     1/1     Running   0          1m
storage-service       1/1     Running   0          1m
rabbitmq              1/1     Running   0          1m
 ```

##  Access Upload API (Public LoadBalancer)
# Get the LoadBalancer details:
```bash
kubectl get svc -n video-app
```
### Example:

``` bash
upload-service → http://localhost:8000
```

### Open:
```bash
http://localhost:8000/docs
```

## You can upload videos directly from the Swagger UI as well

Testing Endpoints
Upload video:
POST /upload

Check status:
GET /status/{video_id}

Download audio:
GET /audio/{video_id}