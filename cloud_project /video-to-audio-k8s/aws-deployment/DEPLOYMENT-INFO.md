#  Deployment 

We deployed our Video-to-Audio Conversion Platform to AWS!

##  Access Information

**Instance Details:**
- **Instance ID**: `i-076582276d9350fe9`
- **Public IP**: `3.137.147.106`
- **Region**: `us-east-2`
- **Instance Type**: `t3.micro` 

**Service URLs:**
- ✅ **Upload Service API**: http://3.137.147.106:8000
- ✅ **API Documentation (Swagger)**: http://3.137.147.106:8000/docs
- ✅ **Storage Service API**: http://3.137.147.106:9000
- ✅ **RabbitMQ Management**: http://3.137.147.106:15672
  - Username: `guest`
  - Password: `guest`

##  SSH Access

To SSH into the instance:
```bash
ssh -i video-to-audio-key-1765152785.pem ec2-user@3.137.147.106
```

**Key File Location**: `/Users/sumit7/Downloads/cloud_project /video-to-audio-k8s/aws-deployment/video-to-audio-key-1765152785.pem`

##  Deployment Status

All services are running as follows:
- ✅ RabbitMQ (Message Queue)
- ✅ Upload Service (FastAPI - Port 8000)
- ✅ Storage Service (FastAPI - Port 9000)
- ✅ Converter Service (FFmpeg Worker)

##  Test Deployment

### 1. Test Upload Service
```bash
curl http://3.137.147.106:8000/docs
```

### 2. Upload a Video (using Swagger UI)
1. Open http://3.137.147.106:8000/docs in your browser
2. Click on `/upload` endpoint
3. Click "Try it out"
4. Choose a video file
5. Click "Execute"

### 3. Check Status
```bash
# Replace VIDEO_ID with the ID returned from upload
curl http://3.137.147.106:9000/status/VIDEO_ID
```

##  Management Commands

**SSH into instance:**
```bash
ssh -i video-to-audio-key-1765152785.pem ec2-user@3.137.147.106
```

**View logs:**
```bash
sudo docker-compose logs -f [service-name]
# Examples:
sudo docker-compose logs -f upload-service
sudo docker-compose logs -f converter-service
```

**Restart services:**
```bash
sudo docker-compose restart
```

**Stop services:**
```bash
sudo docker-compose down
```

**View service status:**
```bash
sudo docker-compose ps
```

## Cost Information

- **Instance Type**: t3.micro (Free Tier eligible)
- **Estimated Monthly Cost**: $0 (within Free Tier limits)
- **Note**: Free Tier includes 750 hours/month of t2.micro/t3.micro instances

## Security Notes

1. **Security Group**: Ports 8000, 9000, and 15672 are open to 0.0.0.0/0 (public access)
2. **Recommendation**: For production, restrict these ports to your IP address
3. **Key File**: Keep your `.pem` key file secure and never commit it to version control

## Next Steps

1. **Test the API**: Use the Swagger UI at http://3.137.147.106:8000/docs
2. **Upload a video**: Test the full workflow
3. **Monitor logs**: Check service logs if you encounter issues
4. **Scale up**: Consider upgrading to t3.medium for better performance with video processing

## Troubleshooting

If services are not accessible:
1. Check Security Group rules in AWS Console
2. Verify instance is running: `aws ec2 describe-instances --instance-ids i-076582276d9350fe9`
3. Check service logs: `sudo docker-compose logs`

## Documentation

- **Quick Start Guide**: `QUICK-START.md`
- **Full Deployment Guide**: `README-AWS.md`
- **AWS Deployment Overview**: `README.md`

---

**Deployment completed on**: $ December 3rd 
**Deployed by**: Automated deployment script

