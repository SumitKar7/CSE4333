#!/bin/bash

# AWS Deployment Script for Video-to-Audio Conversion Platform
# This script sets up the application on an EC2 instance

set -e

echo "🚀 Starting AWS Deployment..."

# Update system
echo "📦 Updating system packages..."
sudo yum update -y

# Install Docker
echo "🐳 Installing Docker..."
sudo yum install -y docker
sudo service docker start
sudo usermod -a -G docker ec2-user

# Install Docker Compose
echo "📦 Installing Docker Compose..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Create application directory
echo "📁 Creating application directory..."
mkdir -p ~/video-to-audio-app
cd ~/video-to-audio-app

# Check if code is already uploaded
if [ ! -d "video-to-audio-k8s" ]; then
    echo "⚠️  Code not found in ~/video-to-audio-app/video-to-audio-k8s"
    echo "📤 Please upload your code using one of these methods:"
    echo ""
    echo "   Option 1 - Using SCP (from your local machine):"
    echo "   scp -i your-key.pem -r /path/to/video-to-audio-k8s ec2-user@YOUR_EC2_IP:~/video-to-audio-app/"
    echo ""
    echo "   Option 2 - Using Git:"
    echo "   git clone YOUR_REPO_URL video-to-audio-k8s"
    echo ""
    echo "   Then run this script again."
    exit 1
fi

cd video-to-audio-k8s

# Copy docker-compose.yml
echo "📋 Setting up docker-compose..."
cp aws-deployment/docker-compose.aws.yml docker-compose.yml
# Wait for Docker to be ready
echo "⏳ Waiting for Docker to be ready..."
sleep 10

# Build and start services
echo "🔨 Building and starting services..."
sudo docker-compose up -d --build

# Wait for services to be healthy
echo "⏳ Waiting for services to start..."
sleep 30

# Check service status
echo "✅ Checking service status..."
sudo docker-compose ps

# Get public IP
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)

echo ""
echo "🎉 Deployment complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 Upload Service API: http://${PUBLIC_IP}:8000"
echo "📍 Storage Service API: http://${PUBLIC_IP}:9000"
echo "📍 RabbitMQ Management: http://${PUBLIC_IP}:15672"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📝 API Documentation: http://${PUBLIC_IP}:8000/docs"
echo ""
echo "🔧 Useful commands:"
echo "   View logs: sudo docker-compose logs -f"
echo "   Stop services: sudo docker-compose down"
echo "   Restart services: sudo docker-compose restart"
echo ""

