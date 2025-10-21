#!/bin/bash

# AWS Deployment Script for Iris Classifier Flask App
# This script automates the deployment process to AWS ECR

set -e

echo "🚀 Starting AWS Deployment Process..."
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed. Please install it first."
    echo "Visit: https://aws.amazon.com/cli/"
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install it first."
    echo "Visit: https://www.docker.com/get-started"
    exit 1
fi

# Get AWS Account ID
echo "📋 Getting AWS Account ID..."
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
if [ -z "$AWS_ACCOUNT_ID" ]; then
    echo "❌ Failed to get AWS Account ID. Please configure AWS CLI."
    echo "Run: aws configure"
    exit 1
fi
echo "✅ AWS Account ID: $AWS_ACCOUNT_ID"

# Set variables
AWS_REGION=${AWS_REGION:-us-east-1}
ECR_REPOSITORY="iris-classifier-flask"
IMAGE_TAG=${IMAGE_TAG:-latest}

echo ""
echo "📝 Configuration:"
echo "   AWS Account ID: $AWS_ACCOUNT_ID"
echo "   AWS Region: $AWS_REGION"
echo "   ECR Repository: $ECR_REPOSITORY"
echo "   Image Tag: $IMAGE_TAG"
echo ""

# Create ECR repository if it doesn't exist
echo "🔍 Checking if ECR repository exists..."
if aws ecr describe-repositories --repository-names $ECR_REPOSITORY --region $AWS_REGION &> /dev/null; then
    echo "✅ ECR repository already exists"
else
    echo "📦 Creating ECR repository..."
    aws ecr create-repository \
        --repository-name $ECR_REPOSITORY \
        --region $AWS_REGION \
        --image-scanning-configuration scanOnPush=true \
        --encryption-configuration encryptionType=AES256
    echo "✅ ECR repository created"
fi

# Authenticate Docker to ECR
echo ""
echo "🔐 Authenticating Docker to ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
echo "✅ Docker authenticated to ECR"

# Build Docker image
echo ""
echo "🏗️  Building Docker image..."
docker build -t ${ECR_REPOSITORY}:${IMAGE_TAG} .
echo "✅ Docker image built successfully"

# Tag image for ECR
echo ""
echo "🏷️  Tagging image for ECR..."
docker tag ${ECR_REPOSITORY}:${IMAGE_TAG} ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}
echo "✅ Image tagged"

# Push image to ECR
echo ""
echo "⬆️  Pushing image to ECR..."
docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}
echo "✅ Image pushed to ECR successfully"

# Get the image URI
IMAGE_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}"

echo ""
echo "✅ Deployment to ECR completed successfully!"
echo ""
echo "📝 Image URI: $IMAGE_URI"
echo ""
echo "📚 Next Steps:"
echo "   1. Deploy to ECS: See AWS_DEPLOYMENT_GUIDE.md (Method 1)"
echo "   2. Deploy to Elastic Beanstalk: See AWS_DEPLOYMENT_GUIDE.md (Method 2)"
echo "   3. Deploy to EC2: See AWS_DEPLOYMENT_GUIDE.md (Method 3)"
echo ""
echo "🧪 To test locally:"
echo "   docker run -p 8080:8080 ${ECR_REPOSITORY}:${IMAGE_TAG}"
echo "   Then visit: http://localhost:8080"
echo ""

