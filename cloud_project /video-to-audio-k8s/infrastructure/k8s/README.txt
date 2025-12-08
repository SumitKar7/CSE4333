# Kubernetes Deployment Files

This folder contains manifests for:
- Namespace
- RabbitMQ Deployment + Service
- Upload Service Deployment + Service
- Storage Service Deployment + Service
- Converter Service Deployment

## Apply All

kubectl apply -f namespace.yaml
kubectl apply -f rabbitmq.yaml
kubectl apply -f storage-service.yaml
kubectl apply -f converter-service.yaml
kubectl apply -f upload-service.yaml


## Namespace

Services are deployed under namespace: `video-app`.

## Note
This minimal Kubernetes setup runs containers but does not include:
- Persistent storage
- Ingress controller
- Secrets
- Autoscaling
