#  Quick Start Guide - How we deployed our cloud_project

##  Fastest Deployment Method

### Step 1: Launch EC2 Instance 

1. **AWS Console** → **EC2** → **Launch Instance**
2. **Name**: `video-to-audio-app`
3. **AMI**: Amazon Linux 2023 
4. **Instance Type**: `t3.medium` (recommended and used) or `t3.small` (cheaper, slower)
5. **Key Pair**: Create new or select existing (download .pem file!)
6. **Network Settings** → **Edit**:
   - ✅ Allow SSH (port 22) - Your IP
   - ✅ Add security group rule:
     - Type: Custom TCP
     - Port: 8000
     - Source: 0.0.0.0/0
   - ✅ Add security group rule:
     - Type: Custom TCP  
     - Port: 9000
     - Source: 0.0.0.0/0
   - ✅ Add security group rule:
     - Type: Custom TCP
     - Port: 15672
     - Source: 0.0.0.0/0
7. **Launch Instance**

### Step 2: Connect to EC2 

```bash
# Replace with your key and IP
ssh -i your-key.pem ec2-user@YOUR_EC2_PUBLIC_IP
```

### Step 3: Upload Code 

**Option A - Using SCP (from your local machine):** What we used
```bash
# From your local machine (not on EC2)
scp -i your-key.pem -r "/Users/sumit7/Downloads/cloud_project 2/video-to-audio-k8s" ec2-user@YOUR_EC2_PUBLIC_IP:~/
```

**Option B - Using Git:**
```bash
# On EC2 instance
sudo yum install -y git
git clone YOUR_REPO_URL
```

### Step 4: Deploy 

```bash
# On EC2 instance
cd ~/video-to-audio-k8s/aws-deployment
chmod +x quick-deploy.sh
./quick-deploy.sh
```

### Step 5: Test 

Open in browser:
- **API Docs**: `http://YOUR_EC2_PUBLIC_IP:8000/docs`
- **Upload Test**: Use the Swagger UI to upload a video

Or test from command line:
```bash
# From local machine
curl http://YOUR_EC2_PUBLIC_IP:8000/docs
```

## Done!

Our application is now live at:
- **Upload API**: `http://YOUR_EC2_PUBLIC_IP:8000`
- **Storage API**: `http://YOUR_EC2_PUBLIC_IP:9000`
- **RabbitMQ**: `http://YOUR_EC2_PUBLIC_IP:15672` (guest/guest)

##  Common Commands

```bash
# View logs
sudo docker-compose logs -f

# Restart services
sudo docker-compose restart

# Stop services
sudo docker-compose down

# Update code and redeploy
git pull  # or upload new files
sudo docker-compose up -d --build
```


