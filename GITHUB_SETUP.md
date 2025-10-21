# Push to GitHub - Step by Step Guide

This guide will walk you through pushing your iris-classifier-inference-server to GitHub.

## Prerequisites

- Git installed on your machine
- GitHub account created
- GitHub CLI (optional but recommended) or GitHub web access

---

## Option 1: Using GitHub Web Interface (Easiest)

### Step 1: Create Repository on GitHub

1. Go to https://github.com/new
2. **Repository name**: `iris-classifier-inference-server`
3. **Description**: "Flask ML inference server for Iris classification, containerized with Docker and deployable to AWS EC2"
4. **Visibility**: Choose Public or Private
5. **DO NOT** check "Add a README file" (we already have one)
6. **DO NOT** add .gitignore or license (we'll add custom ones)
7. Click **"Create repository"**

### Step 2: Initialize Git Locally and Push

Open terminal and run:

```bash
# Navigate to the project directory
cd "/Users/nmirabets/GitHub/ds-ai-course/01-course/module-7/Week 1/Day 4 - Docker/Lesson/iris-classifier-inference-server"

# Initialize git repository
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: Flask ML inference server with Docker and AWS deployment"

# Add your GitHub repository as remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/iris-classifier-inference-server.git

# Push to GitHub
git branch -M main
git push -u origin main
```

---

## Option 2: Using GitHub CLI (Recommended)

### Step 1: Install GitHub CLI (if not installed)

```bash
# macOS
brew install gh

# Verify installation
gh --version
```

### Step 2: Authenticate with GitHub

```bash
# Login to GitHub
gh auth login

# Follow the prompts:
# - Choose: GitHub.com
# - Choose: HTTPS
# - Authenticate with: Login with a web browser (or paste token)
```

### Step 3: Create Repository and Push

```bash
# Navigate to the project directory
cd "/Users/nmirabets/GitHub/ds-ai-course/01-course/module-7/Week 1/Day 4 - Docker/Lesson/iris-classifier-inference-server"

# Initialize git repository
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: Flask ML inference server with Docker and AWS deployment"

# Create GitHub repository and push (all in one command!)
gh repo create iris-classifier-inference-server \
    --public \
    --source=. \
    --description="Flask ML inference server for Iris classification, containerized with Docker and deployable to AWS EC2" \
    --push

# The repository is now live!
gh repo view --web
```

---

## Option 3: Using SSH (For Advanced Users)

### Step 1: Set Up SSH Key (if not already done)

```bash
# Check if you have existing SSH keys
ls -al ~/.ssh

# If no keys exist, generate one
ssh-keygen -t ed25519 -C "your_email@example.com"

# Start the ssh-agent
eval "$(ssh-agent -s)"

# Add SSH key to agent
ssh-add ~/.ssh/id_ed25519

# Copy public key to clipboard
pbcopy < ~/.ssh/id_ed25519.pub
```

### Step 2: Add SSH Key to GitHub

1. Go to https://github.com/settings/keys
2. Click "New SSH key"
3. Paste your public key
4. Click "Add SSH key"

### Step 3: Create Repository and Push

```bash
# Navigate to project directory
cd "/Users/nmirabets/GitHub/ds-ai-course/01-course/module-7/Week 1/Day 4 - Docker/Lesson/iris-classifier-inference-server"

# Initialize git
git init

# Add files
git add .

# Commit
git commit -m "Initial commit: Flask ML inference server with Docker and AWS deployment"

# Add remote using SSH (replace YOUR_USERNAME)
git remote add origin git@github.com:YOUR_USERNAME/iris-classifier-inference-server.git

# Push
git branch -M main
git push -u origin main
```

---

## Create .gitignore File (Recommended)

Before committing, create a `.gitignore` file to exclude unnecessary files:

```bash
cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
env/
venv/
ENV/
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Jupyter Notebook
.ipynb_checkpoints

# IDEs
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# AWS
*.pem
*_accessKeys.csv
*_credentials.csv

# Docker
.dockerignore

# Logs
*.log

# Model artifacts (optional - remove if you want to track models)
# *.pkl
# *.h5
# *.joblib
EOF
```

**Note**: The `.pkl` files (model files) are currently set to be tracked. If they're too large, consider using Git LFS or hosting them separately.

---

## Verify Your Push

```bash
# Check remote repository
git remote -v

# View commit history
git log

# Check repository status
git status

# Open repository in browser
# If using GitHub CLI:
gh repo view --web

# Or manually visit:
# https://github.com/YOUR_USERNAME/iris-classifier-inference-server
```

---

## Update Repository After Changes

When you make changes to your code:

```bash
# Check what changed
git status

# Add specific files
git add app.py

# Or add all changes
git add .

# Commit with descriptive message
git commit -m "Update: Brief description of changes"

# Push to GitHub
git push
```

---

## Add Collaborators (Optional)

If working with others:

1. Go to your repository on GitHub
2. Click **Settings** → **Collaborators**
3. Click **Add people**
4. Enter GitHub username or email
5. Select permission level

---

## Create Repository Tags/Releases

```bash
# Tag a version
git tag -a v1.0.0 -m "First stable release"

# Push tags
git push origin v1.0.0

# Or push all tags
git push --tags

# Create release on GitHub
gh release create v1.0.0 \
    --title "Version 1.0.0" \
    --notes "Initial release with Docker and AWS EC2 deployment support"
```

---

## Repository Badges (Optional)

Add badges to your README.md for a professional look:

```markdown
# Iris Classifier Inference Server

![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=flat&logo=docker&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=flat&logo=amazon-aws&logoColor=white)
![Flask](https://img.shields.io/badge/flask-%23000.svg?style=flat&logo=flask&logoColor=white)
![Python](https://img.shields.io/badge/python-3.9+-blue.svg?style=flat&logo=python&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green.svg)

[Your existing README content...]
```

---

## Common Issues and Solutions

### Issue: Large Files (model.pkl)

If your model file is too large (>100MB), use Git LFS:

```bash
# Install Git LFS
brew install git-lfs

# Initialize Git LFS
git lfs install

# Track large files
git lfs track "*.pkl"

# Add .gitattributes
git add .gitattributes

# Now add and commit as usual
git add model.pkl
git commit -m "Add model file with Git LFS"
git push
```

### Issue: Authentication Failed

```bash
# If using HTTPS and getting auth errors, use Personal Access Token
# 1. Go to https://github.com/settings/tokens
# 2. Generate new token (classic)
# 3. Select scopes: repo (all)
# 4. Use token as password when pushing

# Or switch to SSH
git remote set-url origin git@github.com:YOUR_USERNAME/iris-classifier-inference-server.git
```

### Issue: Accidentally Committed Sensitive Files

```bash
# Remove file from git but keep locally
git rm --cached sensitive_file.csv

# Add to .gitignore
echo "sensitive_file.csv" >> .gitignore

# Commit the changes
git add .gitignore
git commit -m "Remove sensitive file from tracking"
git push
```

### Issue: Need to Undo Last Commit

```bash
# Undo last commit but keep changes
git reset --soft HEAD~1

# Undo last commit and discard changes (CAREFUL!)
git reset --hard HEAD~1
```

---

## Best Practices

1. **Write Descriptive Commit Messages**
   ```bash
   # Good
   git commit -m "Add health check endpoint to Flask app"
   
   # Bad
   git commit -m "update"
   ```

2. **Commit Often**
   - Make small, logical commits
   - Don't wait until everything is perfect

3. **Use Branches for Features**
   ```bash
   # Create feature branch
   git checkout -b feature/add-logging
   
   # Make changes and commit
   git add .
   git commit -m "Add logging to prediction endpoint"
   
   # Push branch
   git push -u origin feature/add-logging
   
   # Create pull request on GitHub
   gh pr create
   ```

4. **Keep .gitignore Updated**
   - Never commit credentials
   - Exclude IDE-specific files
   - Don't track compiled files

5. **Add Documentation**
   - Keep README.md updated
   - Add inline code comments
   - Document API endpoints

---

## Repository Structure

After pushing, your GitHub repository will look like:

```
iris-classifier-inference-server/
├── .git/                           # Git metadata (hidden)
├── .gitignore                      # Git ignore rules
├── .dockerignore                   # Docker ignore rules
├── app.py                          # Flask application
├── model.pkl                       # Trained ML model
├── model_info.pkl                  # Model metadata
├── model.ipynb                     # Model training notebook
├── requirements.txt                # Python dependencies
├── Dockerfile                      # Docker configuration
├── docker-compose.yml              # Docker Compose config
├── deploy-to-aws.sh               # AWS deployment script
├── README.md                       # Project overview
├── QUICK_START.md                 # Quick start guide
├── AWS_DEPLOYMENT_GUIDE.md        # AWS deployment guide
├── GITHUB_SETUP.md                # This file
└── templates/
    └── index.html                  # Web interface
```

---

## Next Steps After Pushing

1. **Add Topics to Repository**
   - On GitHub, click the gear icon next to "About"
   - Add topics: `flask`, `machine-learning`, `docker`, `aws`, `ec2`, `iris-dataset`

2. **Enable GitHub Pages** (optional)
   - Settings → Pages
   - Host documentation or web interface

3. **Set Up GitHub Actions** (optional)
   - Automate Docker builds
   - Run tests on push
   - Auto-deploy to AWS

4. **Add License**
   ```bash
   # Add MIT license
   gh repo license MIT
   ```

5. **Star Your Repository**
   - Makes it easier to find
   - Shows on your GitHub profile

---

## Quick Reference Commands

```bash
# Check status
git status

# Add files
git add .

# Commit
git commit -m "Your message"

# Push
git push

# Pull latest changes
git pull

# View history
git log --oneline

# View branches
git branch

# Switch branch
git checkout branch-name

# Clone repository elsewhere
git clone https://github.com/YOUR_USERNAME/iris-classifier-inference-server.git
```

---

## Support

- **Git Documentation**: https://git-scm.com/doc
- **GitHub Guides**: https://guides.github.com/
- **GitHub CLI**: https://cli.github.com/manual/

---

**Ready to push?** Choose one of the options above and let's get your code on GitHub! 🚀

