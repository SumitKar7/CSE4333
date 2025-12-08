#!/bin/bash

# Test script to verify deployment
# Usage: ./test-deployment.sh [EC2_IP]

EC2_IP=${1:-localhost}

echo "🧪 Testing Deployment at $EC2_IP"
echo "=================================="
echo ""

# Test Upload Service
echo "1️⃣ Testing Upload Service..."
UPLOAD_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${EC2_IP}:8000/docs)
if [ "$UPLOAD_STATUS" == "200" ]; then
    echo "   ✅ Upload Service is running (HTTP $UPLOAD_STATUS)"
else
    echo "   ❌ Upload Service failed (HTTP $UPLOAD_STATUS)"
fi

# Test Storage Service
echo "2️⃣ Testing Storage Service..."
STORAGE_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${EC2_IP}:9000/docs)
if [ "$STORAGE_STATUS" == "200" ]; then
    echo "   ✅ Storage Service is running (HTTP $STORAGE_STATUS)"
else
    echo "   ⚠️  Storage Service returned HTTP $STORAGE_STATUS (may not have /docs endpoint)"
    # Try root endpoint
    ROOT_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${EC2_IP}:9000/)
    if [ "$ROOT_STATUS" == "200" ] || [ "$ROOT_STATUS" == "404" ]; then
        echo "   ✅ Storage Service is responding"
    fi
fi

# Test RabbitMQ Management
echo "3️⃣ Testing RabbitMQ Management..."
RABBITMQ_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${EC2_IP}:15672)
if [ "$RABBITMQ_STATUS" == "200" ] || [ "$RABBITMQ_STATUS" == "401" ]; then
    echo "   ✅ RabbitMQ Management is running (HTTP $RABBITMQ_STATUS)"
else
    echo "   ❌ RabbitMQ Management failed (HTTP $RABBITMQ_STATUS)"
fi

echo ""
echo "📝 Access URLs:"
echo "   Upload API: http://${EC2_IP}:8000/docs"
echo "   Storage API: http://${EC2_IP}:9000"
echo "   RabbitMQ: http://${EC2_IP}:15672 (guest/guest)"
echo ""

