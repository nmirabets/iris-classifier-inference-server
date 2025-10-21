# Iris Classifier Flask Application - Docker & AWS Deployment

A production-ready Flask web application for iris flower classification, containerized with Docker and ready for AWS deployment.

## 📁 Project Structure

```
iris_classifier_flask_docker/
├── app.py                    # Flask application
├── model.pkl                 # Trained ML model
├── model_info.pkl            # Model metadata
├── requirements.txt          # Python dependencies
├── templates/
│   └── index.html           # Web interface
├── Dockerfile               # Docker configuration
├── .dockerignore            # Docker ignore patterns
├── docker-compose.yml       # Docker Compose configuration
├── deploy-to-aws.sh         # Automated AWS deployment script
├── QUICK_START.md           # Quick deployment guide
├── AWS_DEPLOYMENT_GUIDE.md  # Comprehensive AWS guide
└── README.md               # This file
```

## 🚀 Quick Start

### Option 1: Automated AWS Deployment (Fastest)
```bash
./deploy-to-aws.sh
```

### Option 2: Local Testing
```bash
docker build -t iris-classifier-flask:latest .
docker run -p 8080:8080 iris-classifier-flask:latest
# Visit http://localhost:8080
```

### Option 3: Using Docker Compose
```bash
docker-compose up
# Visit http://localhost:8080
```

## 📚 Documentation

- **[QUICK_START.md](QUICK_START.md)** - Get started in 5 minutes
- **[AWS_DEPLOYMENT_GUIDE.md](AWS_DEPLOYMENT_GUIDE.md)** - Comprehensive AWS deployment guide with 3 methods:
  1. ECS Fargate (Serverless containers)
  2. Elastic Beanstalk (Platform-as-a-Service)
  3. EC2 (Full control)

## 🔧 Features

- ✅ Flask web application with REST API
- ✅ Pre-trained scikit-learn model
- ✅ Web UI for interactive predictions
- ✅ RESTful API endpoint
- ✅ Docker containerization
- ✅ Health checks
- ✅ Production-ready configuration
- ✅ AWS deployment ready

## 📊 API Usage

### Web Interface
Navigate to `http://localhost:8080` or your deployed URL

### REST API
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

Response:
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

## 🛠️ Prerequisites

- **Docker** (for containerization)
- **AWS Account** (for cloud deployment)
- **AWS CLI** (configured with credentials)
- **Python 3.9+** (for local development)

## 🧪 Testing

### Test Locally
```bash
docker run -p 8080:8080 iris-classifier-flask:latest
```

### Test API
```bash
# Test prediction endpoint
curl -X POST http://localhost:8080/api/predict \
  -H "Content-Type: application/json" \
  -d '{"feature_0": 5.1, "feature_1": 3.5, "feature_2": 1.4, "feature_3": 0.2}'
```

## 🌐 AWS Deployment Methods

### 1. ECS Fargate (Recommended for Production)
- Serverless container orchestration
- Auto-scaling
- No server management
- Pay per use

### 2. Elastic Beanstalk (Easiest)
- Platform-as-a-Service
- Automatic scaling
- Built-in monitoring
- Perfect for learning

### 3. EC2 (Full Control)
- Complete infrastructure control
- Custom configurations
- Manual scaling

See [AWS_DEPLOYMENT_GUIDE.md](AWS_DEPLOYMENT_GUIDE.md) for detailed instructions.

## 💰 Estimated Costs

| Method | Monthly Cost (Estimate) |
|--------|------------------------|
| ECS Fargate (1 task, 24/7) | ~$30 |
| Elastic Beanstalk (t2.micro) | ~$8 (Free tier eligible) |
| EC2 (t2.micro) | ~$8 (Free tier eligible) |

## 🔒 Security Best Practices

- Use HTTPS in production
- Implement API authentication
- Restrict security group rules
- Use AWS IAM roles (no hardcoded credentials)
- Enable CloudWatch logging
- Regular security updates

## 📈 Next Steps

1. ✅ **Deploy to AWS** - Use the automated script
2. ⬜ **Add Load Balancer** - For high availability
3. ⬜ **Set up CI/CD** - Automate deployments
4. ⬜ **Add Monitoring** - CloudWatch metrics
5. ⬜ **Implement Auto-scaling** - Handle traffic spikes
6. ⬜ **Add Custom Domain** - Professional URL
7. ⬜ **Implement Authentication** - Secure your API

## 🆘 Troubleshooting

See [QUICK_START.md](QUICK_START.md) for common issues and solutions.

## 📞 Support

- Check the documentation in this repository
- Review AWS documentation
- Check Docker logs: `docker logs <container_id>`
- Review CloudWatch logs on AWS

## 📝 License

Educational project for MLOps training.

---

**Ready to deploy?** Start with [QUICK_START.md](QUICK_START.md) 🚀

