# AWS EC2 Deployment Guide for Iris Classifier Flask App

This guide provides step-by-step instructions to deploy the Iris Classifier Flask application on AWS EC2.

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
3. **Docker** installed on your local machine
4. **IAM User** with the following permissions:
   - AmazonEC2FullAccess
   - AmazonEC2ContainerRegistryFullAccess
5. **SSH Key Pair** created in AWS EC2 console

## Configure AWS CLI

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Default region name: us-east-1 (or your preferred region)
# Default output format: json
```

Verify configuration:
```bash
aws sts get-caller-identity
```

---

## Step 1: Build and Test Docker Image Locally

Before deploying to AWS, ensure your Docker image works correctly:

```bash
# Navigate to the application directory
cd /Users/nmirabets/GitHub/ds-ai-course/01-course/module-7/Week\ 1/Day\ 4\ -\ Docker/Lesson/iris_classifier_flask_docker

# Build the Docker image
docker build -t iris-classifier-flask:latest .

# Test locally
docker run -p 8080:8080 iris-classifier-flask:latest

# Open browser to http://localhost:8080 to test
# Press Ctrl+C to stop when done testing
```

---

## Step 2: Push Image to AWS ECR (Optional but Recommended)

Using ECR makes it easier to pull images on EC2 and provides better version control.

### 2.1 Create ECR Repository

```bash
# Set your AWS region
export AWS_REGION=us-east-1

# Create ECR repository
aws ecr create-repository \
    --repository-name iris-classifier-flask \
    --region $AWS_REGION \
    --image-scanning-configuration scanOnPush=true
```

### 2.2 Authenticate Docker to ECR

```bash
# Get your AWS Account ID
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Authenticate Docker to ECR
aws ecr get-login-password --region $AWS_REGION | \
docker login --username AWS --password-stdin \
${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
```

### 2.3 Tag and Push Image

```bash
# Tag the image for ECR
docker tag iris-classifier-flask:latest \
${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/iris-classifier-flask:latest

# Push to ECR
docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/iris-classifier-flask:latest
```

---

## Step 3: Create Security Group

Create a security group that allows HTTP and SSH access:

```bash
# Create security group
aws ec2 create-security-group \
    --group-name iris-classifier-sg \
    --description "Security group for Iris Classifier Flask app" \
    --region $AWS_REGION

# Get the security group ID
export SG_ID=$(aws ec2 describe-security-groups \
    --group-names iris-classifier-sg \
    --query 'SecurityGroups[0].GroupId' \
    --output text \
    --region $AWS_REGION)

echo "Security Group ID: $SG_ID"
```

### 3.1 Add Inbound Rules

```bash
# Allow HTTP traffic (port 80) from anywhere
aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0 \
    --region $AWS_REGION

# Allow SSH traffic (port 22) from your IP only
# First, get your public IP
export MY_IP=$(curl -s https://checkip.amazonaws.com)

aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 22 \
    --cidr ${MY_IP}/32 \
    --region $AWS_REGION

echo "Security group configured with your IP: $MY_IP"
```

---

## Step 4: Create SSH Key Pair (if you don't have one)

```bash
# Create a new key pair
aws ec2 create-key-pair \
    --key-name iris-classifier-key \
    --query 'KeyMaterial' \
    --output text \
    --region $AWS_REGION > iris-classifier-key.pem

# Set correct permissions
chmod 400 iris-classifier-key.pem

echo "Key pair created: iris-classifier-key.pem"
```

**Important**: Keep this `.pem` file safe. You'll need it to SSH into your EC2 instance.

---

## Step 5: Launch EC2 Instance

### 5.1 Find the Latest Amazon Linux 2 AMI

```bash
# Get the latest Amazon Linux 2 AMI ID
export AMI_ID=$(aws ec2 describe-images \
    --owners amazon \
    --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" \
    "Name=state,Values=available" \
    --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
    --output text \
    --region $AWS_REGION)

echo "Using AMI: $AMI_ID"
```

### 5.2 Launch the Instance

```bash
# Launch EC2 instance
aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type t2.micro \
    --key-name iris-classifier-key \
    --security-group-ids $SG_ID \
    --region $AWS_REGION \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=iris-classifier-app}]' \
    --count 1

# Get the instance ID
export INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=iris-classifier-app" \
    "Name=instance-state-name,Values=running,pending" \
    --query 'Reservations[0].Instances[0].InstanceId' \
    --output text \
    --region $AWS_REGION)

echo "Instance ID: $INSTANCE_ID"
echo "Waiting for instance to be running..."

# Wait for instance to be running
aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $AWS_REGION

echo "Instance is now running!"
```

### 5.3 Get Public IP Address

```bash
# Get the public IP
export EC2_PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text \
    --region $AWS_REGION)

echo "Public IP: $EC2_PUBLIC_IP"
echo "SSH Command: ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}"
```

---

## Step 6: Connect to EC2 and Setup Docker

### 6.1 SSH into the Instance

```bash
# Connect to the instance
ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}
```

### 6.2 Install and Configure Docker

Once connected to the EC2 instance, run these commands:

```bash
# Update system packages
sudo yum update -y

# Install Docker
sudo yum install docker -y

# Start Docker service
sudo service docker start

# Add ec2-user to docker group (to run docker without sudo)
sudo usermod -a -G docker ec2-user

# Enable Docker to start on boot
sudo systemctl enable docker

# Install AWS CLI (usually pre-installed on Amazon Linux 2)
sudo yum install aws-cli -y

echo "Docker installation complete!"
```

**Important**: Log out and log back in for the group changes to take effect:
```bash
exit
# Then SSH back in
ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}
```

Verify Docker installation:
```bash
docker --version
docker ps
```

---

## Step 7: Deploy the Docker Container

### Option A: Using ECR Image (Recommended)

```bash
# Configure AWS credentials on EC2 (if not already configured)
aws configure
# Enter your AWS credentials

# Authenticate Docker to ECR
aws ecr get-login-password --region us-east-1 | \
docker login --username AWS --password-stdin \
<YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com

# Pull the image from ECR
docker pull <YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/iris-classifier-flask:latest

# Run the container (map port 80 to container's port 8080)
docker run -d \
    --name iris-classifier \
    --restart unless-stopped \
    -p 80:8080 \
    <YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/iris-classifier-flask:latest

echo "Container is running!"
```

### Option B: Build Docker Image on EC2

If you prefer to build the image directly on EC2:

```bash
# Clone your repository or copy files (example using git)
git clone <your-repository-url>
cd iris_classifier_flask_docker

# Build the image
docker build -t iris-classifier-flask:latest .

# Run the container
docker run -d \
    --name iris-classifier \
    --restart unless-stopped \
    -p 80:8080 \
    iris-classifier-flask:latest

echo "Container is running!"
```

### Option C: Transfer Local Image via SCP

If you want to use your local image without ECR:

```bash
# On your local machine, save the Docker image
docker save iris-classifier-flask:latest | gzip > iris-classifier-flask.tar.gz

# Transfer to EC2
scp -i iris-classifier-key.pem iris-classifier-flask.tar.gz ec2-user@${EC2_PUBLIC_IP}:~

# On EC2, load the image
ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}
docker load < iris-classifier-flask.tar.gz

# Run the container
docker run -d \
    --name iris-classifier \
    --restart unless-stopped \
    -p 80:8080 \
    iris-classifier-flask:latest
```

---

## Step 8: Verify Deployment

### 8.1 Check Container Status

```bash
# Check if container is running
docker ps

# View container logs
docker logs iris-classifier

# Follow logs in real-time
docker logs -f iris-classifier
```

### 8.2 Test the Application

From your local machine:

```bash
# Test web interface
curl http://${EC2_PUBLIC_IP}

# Or open in browser
echo "Access your app at: http://${EC2_PUBLIC_IP}"

# Test API endpoint
curl -X POST http://${EC2_PUBLIC_IP}/api/predict \
  -H "Content-Type: application/json" \
  -d '{
    "feature_0": 5.1,
    "feature_1": 3.5,
    "feature_2": 1.4,
    "feature_3": 0.2
  }'
```

Expected response:
```json
{
  "prediction": "setosa",
  "confidence": 0.98,
  "probabilities": {
    "setosa": 0.98,
    "versicolor": 0.01,
    "virginica": 0.01
  }
}
```

---

## Container Management Commands

### View Container Information

```bash
# List all containers
docker ps -a

# View container logs
docker logs iris-classifier

# Follow logs
docker logs -f iris-classifier

# View container stats (CPU, memory usage)
docker stats iris-classifier

# Inspect container
docker inspect iris-classifier
```

### Stop and Start Container

```bash
# Stop container
docker stop iris-classifier

# Start container
docker start iris-classifier

# Restart container
docker restart iris-classifier
```

### Update the Application

```bash
# Pull latest image from ECR
docker pull <YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/iris-classifier-flask:latest

# Stop and remove old container
docker stop iris-classifier
docker rm iris-classifier

# Run new container with updated image
docker run -d \
    --name iris-classifier \
    --restart unless-stopped \
    -p 80:8080 \
    <YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/iris-classifier-flask:latest
```

---

## Monitoring and Logs

### View Real-time Logs

```bash
# SSH into EC2
ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}

# View logs
docker logs -f iris-classifier
```

### Monitor System Resources

```bash
# Check disk space
df -h

# Check memory usage
free -h

# Check CPU usage
top

# Docker stats
docker stats
```

### Enable CloudWatch Logs (Optional)

Install CloudWatch agent for better monitoring:

```bash
# Install CloudWatch agent
sudo yum install amazon-cloudwatch-agent -y

# Configure and start the agent
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -c default \
    -s
```

---

## Cost Considerations

- **EC2 t2.micro**: 
  - Free tier eligible: 750 hours/month for 12 months
  - After free tier: ~$0.0116/hour (~$8.50/month)
- **ECR Storage**: $0.10 per GB/month
- **Data Transfer**: 
  - First 100 GB/month free
  - After: $0.09 per GB

**Estimated monthly cost**: 
- With free tier: ~$0.50 (ECR only)
- Without free tier: ~$9.00

---

## Security Best Practices

### 1. Restrict SSH Access

```bash
# Update security group to allow SSH only from your IP
aws ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 22 \
    --cidr <YOUR_IP>/32 \
    --region $AWS_REGION
```

### 2. Use HTTPS (Production)

For production, set up SSL/TLS:
- Use AWS Certificate Manager (ACM) for free SSL certificates
- Set up Application Load Balancer with HTTPS listener
- Redirect HTTP to HTTPS

### 3. Regular Updates

```bash
# Update system packages regularly
sudo yum update -y

# Update Docker images
docker pull <image>:latest
```

### 4. Use IAM Roles

Instead of storing credentials on EC2, attach an IAM role:
- Create an IAM role with ECR read permissions
- Attach the role to your EC2 instance
- No need to run `aws configure`

### 5. Enable Docker Security Features

```bash
# Run container with limited privileges
docker run -d \
    --name iris-classifier \
    --restart unless-stopped \
    --read-only \
    --tmpfs /tmp \
    -p 80:8080 \
    iris-classifier-flask:latest
```

---

## Troubleshooting

### Container Won't Start

```bash
# Check container logs
docker logs iris-classifier

# Check if port is already in use
sudo netstat -tulpn | grep :80

# Run container in interactive mode for debugging
docker run -it --rm iris-classifier-flask:latest /bin/sh
```

### Can't Access Application

1. **Check security group**:
   ```bash
   aws ec2 describe-security-groups --group-ids $SG_ID
   ```
   Ensure port 80 is open to 0.0.0.0/0

2. **Check if container is running**:
   ```bash
   docker ps
   ```

3. **Check EC2 instance status**:
   ```bash
   aws ec2 describe-instance-status --instance-ids $INSTANCE_ID
   ```

4. **Test from EC2 instance**:
   ```bash
   curl localhost:80
   ```

### ECR Authentication Issues

```bash
# Re-authenticate to ECR
aws ecr get-login-password --region us-east-1 | \
docker login --username AWS --password-stdin \
<YOUR_ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com

# Verify credentials
aws sts get-caller-identity
```

### Out of Disk Space

```bash
# Remove unused Docker images
docker system prune -a

# Check disk usage
df -h

# Check Docker disk usage
docker system df
```

### Performance Issues

```bash
# Check system resources
top
free -h

# Check Docker stats
docker stats

# Consider upgrading to t2.small or t2.medium
```

---

## Backup and Disaster Recovery

### Create AMI Backup

```bash
# Create AMI from your instance
aws ec2 create-image \
    --instance-id $INSTANCE_ID \
    --name "iris-classifier-backup-$(date +%Y%m%d)" \
    --description "Backup of Iris Classifier application" \
    --region $AWS_REGION
```

### Backup Docker Image

```bash
# Save image to file
docker save iris-classifier-flask:latest | gzip > backup.tar.gz

# Upload to S3 (optional)
aws s3 cp backup.tar.gz s3://your-backup-bucket/
```

---

## Clean Up Resources

To avoid ongoing charges, delete resources when done:

```bash
# Stop and remove container
ssh -i iris-classifier-key.pem ec2-user@${EC2_PUBLIC_IP}
docker stop iris-classifier
docker rm iris-classifier
exit

# Terminate EC2 instance
aws ec2 terminate-instances --instance-ids $INSTANCE_ID --region $AWS_REGION

# Wait for termination
aws ec2 wait instance-terminated --instance-ids $INSTANCE_ID --region $AWS_REGION

# Delete security group
aws ec2 delete-security-group --group-id $SG_ID --region $AWS_REGION

# Delete key pair
aws ec2 delete-key-pair --key-name iris-classifier-key --region $AWS_REGION
rm iris-classifier-key.pem

# Delete ECR repository
aws ecr delete-repository \
    --repository-name iris-classifier-flask \
    --force \
    --region $AWS_REGION

echo "All resources cleaned up!"
```

---

## Next Steps and Enhancements

### 1. Auto-Start Container on Boot

Create a systemd service:

```bash
sudo tee /etc/systemd/system/iris-classifier.service << EOF
[Unit]
Description=Iris Classifier Flask App
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/docker start iris-classifier
ExecStop=/usr/bin/docker stop iris-classifier

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl enable iris-classifier
sudo systemctl start iris-classifier
```

### 2. Set Up Application Load Balancer

For production with high availability:
- Create multiple EC2 instances across availability zones
- Set up Application Load Balancer
- Configure health checks
- Enable auto-scaling

### 3. Implement CI/CD Pipeline

- Use AWS CodePipeline + CodeBuild
- Automatically build and deploy on git push
- Run tests before deployment

### 4. Add Custom Domain

- Register domain in Route 53
- Create A record pointing to EC2 public IP
- Set up SSL/TLS certificate

### 5. Implement Monitoring and Alerting

- Set up CloudWatch alarms
- Monitor CPU, memory, disk usage
- Alert on application errors
- Track API response times

### 6. Database Integration

- Add RDS for persistent storage
- Store prediction history
- User management

---

## Useful Commands Reference

### AWS CLI Commands

```bash
# List EC2 instances
aws ec2 describe-instances --region $AWS_REGION

# Get instance public IP
aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text

# List security groups
aws ec2 describe-security-groups

# List ECR repositories
aws ecr describe-repositories
```

### Docker Commands

```bash
# List all containers
docker ps -a

# View logs
docker logs -f iris-classifier

# Execute command in container
docker exec -it iris-classifier /bin/sh

# View resource usage
docker stats

# Clean up
docker system prune -a
```

---

## Support and Resources

- **AWS EC2 Documentation**: https://docs.aws.amazon.com/ec2/
- **AWS ECR Documentation**: https://docs.aws.amazon.com/ecr/
- **Docker Documentation**: https://docs.docker.com/
- **Flask Documentation**: https://flask.palletsprojects.com/
- **Amazon Linux 2 User Guide**: https://docs.aws.amazon.com/linux/

---

## Conclusion

You now have a Flask application running in a Docker container on AWS EC2! This setup provides you with:

✅ Full control over the infrastructure
✅ Cost-effective deployment (free tier eligible)
✅ Scalable architecture
✅ Production-ready containerization
✅ Easy updates and rollbacks

For production deployments, consider implementing the enhancements listed above and following AWS best practices for security, monitoring, and high availability.

**Happy deploying! 🚀**
