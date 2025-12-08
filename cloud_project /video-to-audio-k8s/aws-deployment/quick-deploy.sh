#!/bin/bash

# Quick Deployment Script - Run this on your EC2 instance
# This script assumes you've already uploaded the code to ~/video-to-audio-k8s

set -e

echo "🚀 Quick Deployment Script"
echo "=========================="

# Check if we're in the right directory
if [ ! -d "../backend" ]; then
    echo "❌ Error: Please run this script from the aws-deployment directory"
    echo "   Make sure the code is in ~/video-to-audio-app/video-to-audio-k8s"
    exit 1
fi

# Navigate to parent directory
cd ..

# Install Docker if not installed
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    sudo yum update -y
    sudo yum install -y docker
    sudo service docker start
    sudo usermod -a -G docker $USER
    echo "⚠️  Please log out and log back in for Docker group changes to take effect"
    echo "   Then run this script again"
    exit 0
fi

# Install Docker Compose if not installed
if ! command -v docker-compose &> /dev/null; then
    echo "📦 Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# Start Docker service
sudo service docker start

# Copy docker-compose file
echo "📋 Setting up docker-compose..."
cp aws-deployment/docker-compose.aws.yml docker-compose.yml

# Build and start services
echo "🔨 Building and starting services..."
sudo docker-compose up -d --build

# Wait for services
echo "⏳ Waiting for services to start (30 seconds)..."
sleep 30

# Check status
echo ""
echo "✅ Service Status:"
sudo docker-compose ps

# Get public IP
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "YOUR_EC2_IP")

echo ""
echo "🎉 Deployment Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 Upload Service API: http://${PUBLIC_IP}:8000"
echo "📍 API Documentation: http://${PUBLIC_IP}:8000/docs"
echo "📍 Storage Service API: http://${PUBLIC_IP}:9000"
echo "📍 RabbitMQ Management: http://${PUBLIC_IP}:15672 (guest/guest)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📝 Test your deployment:"
echo "   curl http://${PUBLIC_IP}:8000/docs"
echo ""

