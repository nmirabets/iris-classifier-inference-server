# Quick Start Guide - Iris Classifier Docker Deployment

## 🚀 Fast Track to AWS Deployment

### Prerequisites Checklist
- [ ] AWS Account created
- [ ] AWS CLI installed (`aws --version`)
- [ ] Docker installed (`docker --version`)
- [ ] AWS CLI configured (`aws configure`)

---

## Option 1: Automated Deployment (Recommended)

### Step 1: Make the deployment script executable
```bash
chmod +x deploy-to-aws.sh
```

### Step 2: Run the deployment script
```bash
./deploy-to-aws.sh
```

This script will automatically:
- Create an ECR repository (if it doesn't exist)
- Build your Docker image
- Push it to AWS ECR
- Provide you with the image URI for further deployment

### Step 3: Choose your deployment method
After running the script, choose one of these:

**🎯 Easiest: Elastic Beanstalk** (5 minutes)
```bash
# Install EB CLI
pip install awsebcli

# Initialize and deploy
eb init -p docker iris-classifier-app --region us-east-1
eb create iris-classifier-env
eb open
```

**⚡ Production-Ready: ECS Fargate** (15 minutes)
See: [AWS_DEPLOYMENT_GUIDE.md - Method 1](AWS_DEPLOYMENT_GUIDE.md)

**🔧 Full Control: EC2** (20 minutes)
See: [AWS_DEPLOYMENT_GUIDE.md - Method 3](AWS_DEPLOYMENT_GUIDE.md)

---

## Option 2: Manual Step-by-Step

### Local Testing First

```bash
# Build the image
docker build -t iris-classifier-flask:latest .

# Run locally
docker run -p 8080:8080 iris-classifier-flask:latest

# Test in browser
open http://localhost:8080
```

### Deploy to AWS

1. **Set up your variables**
```bash
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
export AWS_REGION=us-east-1
export ECR_REPOSITORY=iris-classifier-flask
```

2. **Create ECR repository**
```bash
aws ecr create-repository \
    --repository-name $ECR_REPOSITORY \
    --region $AWS_REGION
```

3. **Authenticate Docker to ECR**
```bash
aws ecr get-login-password --region $AWS_REGION | \
docker login --username AWS --password-stdin \
${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
```

4. **Tag and push image**
```bash
docker tag iris-classifier-flask:latest \
${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:latest

docker push \
${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}:latest
```

5. **Deploy** (choose one method from AWS_DEPLOYMENT_GUIDE.md)

---

## Option 3: Using Docker Compose (Local Development)

```bash
# Start the application
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the application
docker-compose down
```

---

## 🧪 Testing the Application

### Web Interface
Navigate to your deployed URL or `http://localhost:8080`

### API Endpoint
```bash
curl -X POST http://localhost:8080/api/predict \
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

## 📊 Sample Input Values

### Iris Setosa
- Sepal length: 5.1
- Sepal width: 3.5
- Petal length: 1.4
- Petal width: 0.2

### Iris Versicolor
- Sepal length: 6.2
- Sepal width: 2.9
- Petal length: 4.3
- Petal width: 1.3

### Iris Virginica
- Sepal length: 6.3
- Sepal width: 3.3
- Petal length: 6.0
- Petal width: 2.5

---

## 🔍 Troubleshooting

### Docker build fails
```bash
# Clean Docker cache and rebuild
docker system prune -a
docker build --no-cache -t iris-classifier-flask:latest .
```

### Can't authenticate to ECR
```bash
# Reconfigure AWS CLI
aws configure

# Check credentials
aws sts get-caller-identity
```

### Container crashes
```bash
# Check logs
docker logs $(docker ps -aq --filter ancestor=iris-classifier-flask:latest)

# Run in interactive mode
docker run -it iris-classifier-flask:latest /bin/sh
```

### Port already in use
```bash
# Use a different port
docker run -p 8081:8080 iris-classifier-flask:latest
```

---

## 💰 Cost Estimate (Per Month)

| Service | Configuration | Estimated Cost |
|---------|--------------|----------------|
| ECR | 1GB storage | ~$0.10 |
| ECS Fargate | 1 task, 24/7 | ~$30 |
| Elastic Beanstalk | t2.micro | ~$8 (free tier) |
| EC2 t2.micro | 24/7 | ~$8 (free tier) |

**Recommendation**: Use Elastic Beanstalk for cost-effective learning and testing.

---

## 📚 Additional Resources

- **Full Deployment Guide**: [AWS_DEPLOYMENT_GUIDE.md](AWS_DEPLOYMENT_GUIDE.md)
- **AWS Free Tier**: https://aws.amazon.com/free/
- **Docker Documentation**: https://docs.docker.com/
- **Flask Documentation**: https://flask.palletsprojects.com/

---

## 🎓 Learning Path

1. ✅ Build and test Docker image locally
2. ✅ Push image to AWS ECR
3. ✅ Deploy to Elastic Beanstalk (easiest)
4. ⬜ Add Application Load Balancer
5. ⬜ Set up auto-scaling
6. ⬜ Implement CI/CD pipeline
7. ⬜ Add monitoring and alerting
8. ⬜ Implement blue-green deployment

---

## 🆘 Need Help?

- Review [AWS_DEPLOYMENT_GUIDE.md](AWS_DEPLOYMENT_GUIDE.md) for detailed instructions
- Check Docker logs: `docker logs <container_id>`
- Check AWS CloudWatch logs
- Verify security group rules
- Ensure IAM permissions are correctly set

**Good luck with your deployment! 🚀**

