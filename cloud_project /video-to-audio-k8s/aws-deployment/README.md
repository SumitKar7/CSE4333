# AWS Deployment Package

Complete deployment solution for the Video-to-Audio Conversion Platform on AWS.

## 📁 Files Overview

| File | Purpose |
|------|---------|
| **QUICK-START.md** |  **START HERE** - Fastest way to deploy (5 minutes) |
| **README-AWS.md** | Comprehensive deployment guide with all options |
| **quick-deploy.sh** |  One-command deployment script (recommended) |
| **deploy.sh** |  Full deployment script with setup |
| **docker-compose.aws.yml** | Docker Compose config for AWS |
| **cloudformation-template.yaml** |  AWS CloudFormation template (automated setup) |
| **test-deployment.sh** |  Test script to verify deployment |
| **get-ami-id.sh** |  Helper to find correct AMI ID for your region |

##  Choose Your Deployment Method

### Method 1: Quick Deploy (Recommended) 
**Time**: ~5 minutes | **Difficulty**: Easy

1. Launch EC2 instance (t3.medium recommended)
2. SSH into instance
3. Upload code
4. Run `./quick-deploy.sh`

**See**: `QUICK-START.md` for step-by-step instructions

### Method 2: Full Manual Setup 
**Time**: ~10 minutes | **Difficulty**: Easy

Follow the comprehensive guide in `README-AWS.md`

### Method 3: CloudFormation (Automated) 
**Time**: ~15 minutes | **Difficulty**: Medium

1. Update `cloudformation-template.yaml` with your AMI ID
2. Create CloudFormation stack in AWS Console
3. SSH into instance and deploy code

**See**: `README-AWS.md` for CloudFormation instructions

##  Prerequisites

- AWS Account
- EC2 Key Pair (create in AWS Console)
- Basic knowledge of SSH and terminal

##  Quick Reference

### After Deployment

**Access URLs:**
- Upload API: `http://YOUR_EC2_IP:8000/docs`
- Storage API: `http://YOUR_EC2_IP:9000`
- RabbitMQ: `http://YOUR_EC2_IP:15672` (guest/guest)

**Useful Commands:**
```bash
# View logs
sudo docker-compose logs -f

# Restart services
sudo docker-compose restart

# Stop services
sudo docker-compose down

# Rebuild and restart
sudo docker-compose up -d --build
```

##  Cost Estimate

- **t3.medium**: ~$30/month (~$0.0416/hour)
- **t3.small**: ~$15/month (~$0.0208/hour) - may be slow for video processing
- **Data Transfer**: First 100GB free/month

##  Need Help?

1. Check `QUICK-START.md` for fast deployment
2. See `README-AWS.md` for detailed troubleshooting
3. Run `./test-deployment.sh YOUR_EC2_IP` to verify deployment

##  What Gets Deployed

- **Upload Service** (FastAPI) - Port 8000
- **Storage Service** (FastAPI) - Port 9000  
- **Converter Service** (FFmpeg Worker) - Background processing
- **RabbitMQ** - Message queue - Ports 5672, 15672

All services run in Docker containers managed by Docker Compose.

---

**Ready to deploy?** Start with `QUICK-START.md`! 

