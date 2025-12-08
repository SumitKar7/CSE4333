#!/bin/bash

# Helper script to get the correct Amazon Linux 2023 AMI ID for your region
# Usage: ./get-ami-id.sh [region]

REGION=${1:-us-east-1}

echo "🔍 Finding Amazon Linux 2023 AMI for region: $REGION"

AMI_ID=$(aws ec2 describe-images \
    --region $REGION \
    --owners amazon \
    --filters "Name=name,Values=al2023-ami-*-x86_64" "Name=state,Values=available" \
    --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
    --output text 2>/dev/null)

if [ -z "$AMI_ID" ] || [ "$AMI_ID" == "None" ]; then
    echo "❌ Could not find AMI. Trying alternative method..."
    # Fallback: Try to get latest Amazon Linux 2
    AMI_ID=$(aws ec2 describe-images \
        --region $REGION \
        --owners amazon \
        --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" "Name=state,Values=available" \
        --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
        --output text 2>/dev/null)
fi

if [ -z "$AMI_ID" ] || [ "$AMI_ID" == "None" ]; then
    echo "❌ Error: Could not find AMI ID"
    echo "💡 Tip: Make sure AWS CLI is configured: aws configure"
    echo "💡 Or manually find AMI ID in AWS Console: EC2 → Launch Instance → Amazon Linux"
    exit 1
fi

echo "✅ Found AMI ID: $AMI_ID"
echo ""
echo "Update your CloudFormation template:"
echo "  ImageId: $AMI_ID"
echo ""
echo "Or use this in the CloudFormation parameter:"
echo "  ImageId: $AMI_ID"

