# AWS Deployment Guide

This guide will help you deploy the Video-to-Audio Conversion Platform to AWS using EC2 (the easiest method).

## Prerequisites

1. **AWS Account** - Sign up at https://aws.amazon.com
2. **AWS CLI** - Install from https://aws.amazon.com/cli/
3. **EC2 Key Pair** - Create one in AWS Console (EC2 → Key Pairs)
4. **Basic AWS knowledge** - Familiarity with EC2 and security groups

##  Quick Start (Easiest Method)

### Option 1: Manual EC2 Setup (Recommended for First-Time Users)

#### Step 1: Launch EC2 Instance

1. Go to **AWS Console → EC2 → Launch Instance**
2. Choose **Amazon Linux 2023 AMI** (or Amazon Linux 2)
3. Select instance type: **t3.medium** (minimum recommended for FFmpeg processing)
   - t3.small works but may be slower for video conversion
4. Configure instance:
   - Create or select a **Key Pair** (save the .pem file!)
   - Create a **Security Group** with these inbound rules:
     - SSH (22) - Your IP
     - Custom TCP (8000) - 0.0.0.0/0 (Upload Service)
     - Custom TCP (9000) - 0.0.0.0/0 (Storage Service)
     - Custom TCP (15672) - 0.0.0.0/0 (RabbitMQ Management)
5. Launch the instance

#### Step 2: Connect to EC2 Instance

```bash
# Replace with your key file and instance IP
ssh -i your-key.pem ec2-user@YOUR_EC2_PUBLIC_IP
```

#### Step 3: Upload Your Code

**Option A: Using SCP (from your local machine)**
```bash
# From your local machine
scp -i your-key.pem -r /path/to/video-to-audio-k8s ec2-user@YOUR_EC2_PUBLIC_IP:~/
```

**Option B: Using Git (if your code is in a repository)**
```bash
# On EC2 instance
sudo yum install -y git
git clone YOUR_REPO_URL
cd video-to-audio-k8s
```

#### Step 4: Run Deployment Script

```bash
# Make script executable
chmod +x aws-deployment/deploy.sh

# Run deployment
cd aws-deployment
./deploy.sh
```

#### Step 5: Access Your Application

After deployment completes, you'll see URLs like:
- **Upload Service**: `http://YOUR_EC2_PUBLIC_IP:8000`
- **API Docs**: `http://YOUR_EC2_PUBLIC_IP:8000/docs`
- **Storage Service**: `http://YOUR_EC2_PUBLIC_IP:9000`
- **RabbitMQ Management**: `http://YOUR_EC2_PUBLIC_IP:15672` (guest/guest)

### Option 2: Using CloudFormation (Automated)

1. **Upload CloudFormation Template**:
   - Go to AWS Console → CloudFormation → Create Stack
   - Upload `cloudformation-template.yaml`
   - Fill in parameters:
     - Instance Type: t3.medium
     - Key Pair Name: Your existing key pair
     - Allowed CIDR: 0.0.0.0/0 (or your IP for security)

2. **After Stack Creation**:
   - Note the Public IP from CloudFormation Outputs
   - SSH into the instance
   - Upload your code (see Step 3 above)
   - Run the deployment script

### Option 3: Using Docker Compose Directly

If you prefer manual control:

```bash
# On EC2 instance
cd ~/video-to-audio-app

# Copy docker-compose.aws.yml
cp /path/to/aws-deployment/docker-compose.aws.yml docker-compose.yml

# Build and start
sudo docker-compose up -d --build

# Check status
sudo docker-compose ps
sudo docker-compose logs -f
```

##  Post-Deployment

### View Logs
```bash
sudo docker-compose logs -f [service-name]
# Examples:
sudo docker-compose logs -f upload-service
sudo docker-compose logs -f converter-service
```

### Restart Services
```bash
sudo docker-compose restart [service-name]
```

### Stop Services
```bash
sudo docker-compose down
```

### Update Code
```bash
# Pull latest code
git pull  # or upload new files

# Rebuild and restart
sudo docker-compose up -d --build
```

##  Update UI to Use Your EC2 IP

Edit `ui/simple-upload-page/index.html`:
```html
<!-- Change this line -->
let res = await fetch("http://YOUR_EC2_PUBLIC_IP:8000/upload", {
```

Then serve the UI (you can use a simple HTTP server):
```bash
cd ui/simple-upload-page
python3 -m http.server 8080
# Access at http://YOUR_EC2_PUBLIC_IP:8080
```

##  Security Recommendations

1. **Restrict Security Group**: Change 0.0.0.0/0 to your specific IP
2. **Use HTTPS**: Set up Application Load Balancer with SSL certificate
3. **Use ECS/EKS**: For production, consider ECS Fargate or EKS
4. **Add Monitoring**: Set up CloudWatch alarms
5. **Backup**: Configure EBS snapshots for data persistence

##  Cost Estimation

- **t3.medium**: ~$0.0416/hour (~$30/month)
- **t3.small**: ~$0.0208/hour (~$15/month) - may be slow for video processing
- **Data Transfer**: First 100GB free, then $0.09/GB

## Troubleshooting

### Services won't start
```bash
# Check Docker
sudo service docker status
sudo service docker start

# Check logs
sudo docker-compose logs
```

### Port already in use
```bash
# Check what's using the port
sudo netstat -tulpn | grep :8000


