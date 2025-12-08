#!/bin/bash

# Automated AWS Deployment Script
# This script creates EC2 instance, sets up security groups, and deploys the application

set -e

echo "🚀 Automated AWS Deployment"
echo "============================"
echo ""

# Configuration
INSTANCE_TYPE=${INSTANCE_TYPE:-t3.medium}
KEY_NAME=${KEY_NAME:-""}
REGION=${AWS_REGION:-us-east-1}
SECURITY_GROUP_NAME="video-to-audio-sg"
INSTANCE_NAME="video-to-audio-app"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI not found. Please install it first.${NC}"
    exit 1
fi

# Check AWS credentials
echo "🔐 Checking AWS credentials..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}❌ AWS credentials not configured.${NC}"
    echo "Please run: aws configure"
    exit 1
fi

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo -e "${GREEN}✅ AWS credentials configured (Account: $ACCOUNT_ID)${NC}"
echo ""

# Get default VPC
echo "🔍 Finding default VPC..."
VPC_ID=$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text --region $REGION 2>/dev/null || echo "")

if [ -z "$VPC_ID" ] || [ "$VPC_ID" == "None" ]; then
    echo -e "${YELLOW}⚠️  No default VPC found. Creating one...${NC}"
    VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/16 --query "Vpc.VpcId" --output text --region $REGION)
    aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames --region $REGION
    echo -e "${GREEN}✅ Created VPC: $VPC_ID${NC}"
else
    echo -e "${GREEN}✅ Found VPC: $VPC_ID${NC}"
fi

# Check if security group exists
echo "🔒 Checking security group..."
SG_ID=$(aws ec2 describe-security-groups --filters "Name=group-name,Values=$SECURITY_GROUP_NAME" "Name=vpc-id,Values=$VPC_ID" --query "SecurityGroups[0].GroupId" --output text --region $REGION 2>/dev/null || echo "")

if [ -z "$SG_ID" ] || [ "$SG_ID" == "None" ]; then
    echo "Creating security group..."
    SG_ID=$(aws ec2 create-security-group \
        --group-name $SECURITY_GROUP_NAME \
        --description "Security group for video-to-audio application" \
        --vpc-id $VPC_ID \
        --query "GroupId" \
        --output text \
        --region $REGION)
    
    # Add ingress rules
    echo "Adding security group rules..."
    aws ec2 authorize-security-group-ingress \
        --group-id $SG_ID \
        --protocol tcp \
        --port 22 \
        --cidr 0.0.0.0/0 \
        --region $REGION 2>/dev/null || true
    
    aws ec2 authorize-security-group-ingress \
        --group-id $SG_ID \
        --protocol tcp \
        --port 8000 \
        --cidr 0.0.0.0/0 \
        --region $REGION 2>/dev/null || true
    
    aws ec2 authorize-security-group-ingress \
        --group-id $SG_ID \
        --protocol tcp \
        --port 9000 \
        --cidr 0.0.0.0/0 \
        --region $REGION 2>/dev/null || true
    
    aws ec2 authorize-security-group-ingress \
        --group-id $SG_ID \
        --protocol tcp \
        --port 15672 \
        --cidr 0.0.0.0/0 \
        --region $REGION 2>/dev/null || true
    
    echo -e "${GREEN}✅ Created security group: $SG_ID${NC}"
else
    echo -e "${GREEN}✅ Security group exists: $SG_ID${NC}"
fi

# Get latest Amazon Linux 2023 AMI
echo "🔍 Finding Amazon Linux 2023 AMI..."
AMI_ID=$(aws ec2 describe-images \
    --owners amazon \
    --filters "Name=name,Values=al2023-ami-*-x86_64" "Name=state,Values=available" \
    --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
    --output text \
    --region $REGION 2>/dev/null || echo "")

if [ -z "$AMI_ID" ] || [ "$AMI_ID" == "None" ]; then
    # Fallback to Amazon Linux 2
    echo "Trying Amazon Linux 2..."
    AMI_ID=$(aws ec2 describe-images \
        --owners amazon \
        --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" "Name=state,Values=available" \
        --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
        --output text \
        --region $REGION)
fi

if [ -z "$AMI_ID" ] || [ "$AMI_ID" == "None" ]; then
    echo -e "${RED}❌ Could not find AMI. Please specify manually.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Found AMI: $AMI_ID${NC}"

# Check for key pair
if [ -z "$KEY_NAME" ]; then
    # Try to find existing key pair
    EXISTING_KEYS=$(aws ec2 describe-key-pairs --query "KeyPairs[*].KeyName" --output text --region $REGION 2>/dev/null || echo "")
    
    if [ ! -z "$EXISTING_KEYS" ]; then
        # Use first existing key
        KEY_NAME=$(echo $EXISTING_KEYS | awk '{print $1}')
        echo -e "${GREEN}✅ Using existing key pair: $KEY_NAME${NC}"
    else
        # Create new key pair
        KEY_NAME="video-to-audio-key-$(date +%s)"
        echo "🔑 Creating new key pair: $KEY_NAME"
        aws ec2 create-key-pair --key-name $KEY_NAME --query "KeyMaterial" --output text --region $REGION > "${KEY_NAME}.pem" 2>/dev/null
        if [ $? -eq 0 ]; then
            chmod 400 "${KEY_NAME}.pem"
            echo -e "${GREEN}✅ Created key pair: $KEY_NAME${NC}"
            echo -e "${YELLOW}⚠️  Key file saved as: ${KEY_NAME}.pem${NC}"
        else
            echo -e "${RED}❌ Failed to create key pair${NC}"
            exit 1
        fi
    fi
fi

# Create user data script
USER_DATA=$(cat <<'EOF'
#!/bin/bash
yum update -y
yum install -y docker git
service docker start
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create app directory
mkdir -p /home/ec2-user/video-to-audio-app
chown ec2-user:ec2-user /home/ec2-user/video-to-audio-app
EOF
)

# Launch EC2 instance
echo ""
echo "🚀 Launching EC2 instance..."
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type $INSTANCE_TYPE \
    --key-name $KEY_NAME \
    --security-group-ids $SG_ID \
    --user-data "$USER_DATA" \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
    --query "Instances[0].InstanceId" \
    --output text \
    --region $REGION)

echo -e "${GREEN}✅ Instance launched: $INSTANCE_ID${NC}"
echo "⏳ Waiting for instance to be running..."

# Wait for instance to be running
aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $REGION

# Get public IP
echo "🔍 Getting public IP..."
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query "Reservations[0].Instances[0].PublicIpAddress" \
    --output text \
    --region $REGION)

# Wait a bit more for instance to be fully ready
echo "⏳ Waiting for instance to be ready (60 seconds)..."
sleep 60

echo ""
echo -e "${GREEN}✅ Instance is ready!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Instance ID: $INSTANCE_ID"
echo "Public IP: $PUBLIC_IP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Upload code
echo "📤 Uploading code to instance..."
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -f "${KEY_NAME}.pem" ]; then
    KEY_FILE="${KEY_NAME}.pem"
else
    # Try to find key file
    KEY_FILE=$(find . -name "*.pem" -type f | head -1)
    if [ -z "$KEY_FILE" ]; then
        echo -e "${YELLOW}⚠️  Could not find key file. Please upload code manually:${NC}"
        echo "   scp -i your-key.pem -r '$APP_DIR' ec2-user@$PUBLIC_IP:~/"
        echo ""
        echo "Then SSH and run:"
        echo "   ssh -i your-key.pem ec2-user@$PUBLIC_IP"
        echo "   cd ~/video-to-audio-k8s/aws-deployment"
        echo "   ./quick-deploy.sh"
        exit 0
    fi
fi

chmod 400 "$KEY_FILE" 2>/dev/null || true

# Wait for SSH to be ready
echo "⏳ Waiting for SSH to be ready..."
for i in {1..30}; do
    if ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no -o ConnectTimeout=5 ec2-user@$PUBLIC_IP "echo 'SSH ready'" &>/dev/null; then
        break
    fi
    echo "   Attempt $i/30..."
    sleep 5
done

# Upload code
echo "📤 Uploading application code..."
scp -i "$KEY_FILE" -o StrictHostKeyChecking=no -r "$APP_DIR" ec2-user@$PUBLIC_IP:~/video-to-audio-k8s

# Deploy
echo "🚀 Deploying application..."
ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no ec2-user@$PUBLIC_IP << 'DEPLOY_SCRIPT'
cd ~/video-to-audio-k8s/aws-deployment
chmod +x quick-deploy.sh
./quick-deploy.sh
DEPLOY_SCRIPT

echo ""
echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 Upload Service API: http://${PUBLIC_IP}:8000"
echo "📍 API Documentation: http://${PUBLIC_IP}:8000/docs"
echo "📍 Storage Service API: http://${PUBLIC_IP}:9000"
echo "📍 RabbitMQ Management: http://${PUBLIC_IP}:15672 (guest/guest)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🔧 SSH into instance:"
echo "   ssh -i $KEY_FILE ec2-user@$PUBLIC_IP"
echo ""
echo "📝 Test deployment:"
echo "   curl http://${PUBLIC_IP}:8000/docs"
echo ""

