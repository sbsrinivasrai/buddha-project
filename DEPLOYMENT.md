# Deployment Guide

This guide covers all aspects of deploying the Buddha App across different environments.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Local Development](#local-development)
3. [Docker Deployment](#docker-deployment)
4. [Kubernetes Deployment](#kubernetes-deployment)
5. [CI/CD Pipeline](#cicd-pipeline)
6. [Monitoring and Troubleshooting](#monitoring-and-troubleshooting)

## Prerequisites

### Local Machine
- Git
- Python 3.11+
- Docker & Docker Compose
- Make (optional but recommended)

### Kubernetes Cluster
- kubectl installed and configured
- Access to a Kubernetes cluster (v1.19+)
- Docker Hub account (for image registry)

### CI/CD (GitHub)
- GitHub repository
- Docker Hub account for image registry
- Kubernetes kubeconfig

## Local Development

### Quick Start with Docker Compose

```bash
# Clone the repository
git clone <repository-url>
cd buddha

# Build and start services
docker-compose up -d

# Verify service is running
curl http://localhost:8080/health

# View logs
docker-compose logs -f buddha-app

# Stop services
docker-compose down
```

### Development with Virtual Environment

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
pip install pytest pytest-cov flake8  # Development tools

# Run tests
pytest tests/ -v

# Run app
python app.py
```

## Docker Deployment

### Build Image

```bash
# Build locally
docker build -t buddha-app:latest .

# Build with specific version
docker build -t buddha-app:1.0.0 .
```

### Run Container

```bash
# Basic run
docker run -p 8080:8080 buddha-app:latest

# With environment variable
docker run -p 8080:8080 -e ENV=prod buddha-app:latest

# Run in background
docker run -d --name buddha-app -p 8080:8080 -e ENV=prod buddha-app:latest

# Check logs
docker logs -f buddha-app

# Execute command in container
docker exec buddha-app curl localhost:8080/health

# Stop container
docker stop buddha-app

# Remove container
docker rm buddha-app
```

### Push to Docker Hub

```bash
# Login to Docker Hub
docker login

# Tag image
docker tag buddha-app:latest username/buddha-app:latest
docker tag buddha-app:latest username/buddha-app:1.0.0

# Push images
docker push username/buddha-app:latest
docker push username/buddha-app:1.0.0
```

## Kubernetes Deployment

### Step 1: Prepare Cluster

```bash
# Create namespaces
kubectl create namespace dev
kubectl create namespace qa
kubectl create namespace prod

# Verify namespaces
kubectl get namespaces
```

### Step 2: Configure Image Registry (Optional)

If using private Docker Hub repository:

```bash
# Create docker registry secret
kubectl create secret docker-registry dockerhub-credentials \
  --docker-server=docker.io \
  --docker-username=<username> \
  --docker-password=<password> \
  --docker-email=<email> \
  -n dev

# Repeat for qa and prod namespaces
```

### Step 3: Update Deployment Files

Edit each deployment file to use your Docker Hub username:

```bash
# In k8s/dev/deployment.yaml, k8s/qa/deployment.yaml, k8s/prod/deployment.yaml
# Replace: dockerhub-username/buddha-app:latest
# With: your-username/buddha-app:latest
```

### Step 4: Deploy to Dev Environment

```bash
# Apply dev deployment
kubectl apply -f k8s/dev/deployment.yaml

# Apply service
kubectl apply -f k8s/service.yaml -n dev

# Check deployment
kubectl get deployment -n dev
kubectl get pods -n dev
kubectl get svc -n dev

# Port forward to access
kubectl port-forward svc/buddha-app 8080:80 -n dev

# Test app
curl http://localhost:8080/health
```

### Step 5: Deploy to QA Environment

```bash
# Apply qa deployment
kubectl apply -f k8s/qa/deployment.yaml

# Apply service
kubectl apply -f k8s/service.yaml -n qa

# Check deployment
kubectl get deployment -n qa
kubectl get pods -n qa
```

### Step 6: Deploy to Production

```bash
# Apply prod deployment
kubectl apply -f k8s/prod/deployment.yaml

# Apply service
kubectl apply -f k8s/service.yaml -n prod

# Check deployment
kubectl get deployment -n prod
kubectl get pods -n prod

# Check required pod distribution
kubectl get pods -n prod -o wide
```

### Kubernetes Verification Commands

```bash
# Get all resources in a namespace
kubectl get all -n dev

# Describe deployment for details
kubectl describe deployment buddha-app -n dev

# Watch pod creation
kubectl get pods -n dev -w

# Check pod logs
kubectl logs deployment/buddha-app -n dev

# Check specific pod logs
kubectl logs <pod-name> -n dev

# Stream logs from all pods
kubectl logs -f deployment/buddha-app -n dev

# Get deployment events
kubectl describe deployment buddha-app -n dev

# Test endpoint from inside cluster
kubectl run test-pod --rm -it --image=curlimages/curl --restart=Never -- curl http://buddha-app.dev/health
```

### Update Deployment with New Image

```bash
# Update image
kubectl set image deployment/buddha-app \
  buddha-app=username/buddha-app:new-tag \
  -n dev

# Watch rollout
kubectl rollout status deployment/buddha-app -n dev

# Rollback if needed
kubectl rollout undo deployment/buddha-app -n dev
```

## CI/CD Pipeline

### Setup GitHub Secrets

1. Go to GitHub repository → Settings → Secrets and variables → Actions
2. Add the following secrets:

```
DOCKER_USERNAME    - Your Docker Hub username
DOCKER_PASSWORD    - Your Docker Hub API token (from https://hub.docker.com/settings/security)
KUBECONFIG         - Base64-encoded kubeconfig file
```

### Encode kubeconfig for GitHub

```bash
# Linux/macOS
cat ~/.kube/config | base64 | pbcopy

# Windows PowerShell
$kubeconfig = Get-Content "$env:USERPROFILE\.kube\config" -Raw
$base64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($kubeconfig))
$base64 | Set-Clipboard
```

### Pipeline Triggers and Actions

The pipeline automatically runs on push to:
- `dev` branch → Builds, tests, pushes image → Deploys to dev namespace
- `qa` branch → Builds, tests, pushes image → Deploys to qa namespace
- `main` branch → Builds, tests, pushes image → Deploys to prod namespace

### Monitor Pipeline

1. Go to GitHub repository → Actions
2. Select the workflow run to view details
3. Check build, test, push, and deploy job logs

### Manual Deployment via Pipeline

```bash
# Create and push to dev
git checkout -b feature/example
git push origin feature/example
# Pipeline auto-triggers

# Merge to qa
git checkout qa
git pull origin qa
git merge feature/example
git push origin qa
# Pipeline auto-deploys to qa

# Merge to main for production
git checkout main
git pull origin main
git merge qa
git push origin main
# Pipeline auto-deploys to prod
```

## Monitoring and Troubleshooting

### Container Health Checks

```bash
# Check health endpoint
curl http://localhost:8080/health

# Expected response
{
  "status": "healthy",
  "env": "dev"
}
```

### Docker Troubleshooting

```bash
# Check image exists
docker image ls

# Get image details
docker inspect buddha-app:latest

# View build history
docker history buddha-app:latest

# Run interactive shell in container
docker run -it --rm buddha-app:latest /bin/bash
```

### Kubernetes Troubleshooting

```bash
# Check pod status
kubectl describe pod <pod-name> -n dev

# Check logs for errors
kubectl logs <pod-name> -n dev --tail=50

# Check events
kubectl get events -n dev

# Check resource usage
kubectl top nodes
kubectl top pods -n dev

# Check cluster info
kubectl cluster-info
kubectl get nodes -o wide
```

### Common Issues and Solutions

#### ImagePullBackOff Error
```bash
# Issue: Cannot pull image from registry
# Solution 1: Check image exists on Docker Hub
docker pull username/buddha-app:tag

# Solution 2: Check registry credentials
kubectl get secrets -n dev

# Solution 3: Verify kubeconfig connection
kubectl auth can-i get pods --all-namespaces
```

#### CrashLoopBackOff Error
```bash
# Issue: Pod crashes and restarts repeatedly
# Solution: Check logs
kubectl logs <pod-name> -n dev

# Check deployment configuration
kubectl describe deployment buddha-app -n dev

# Check resource limits
kubectl describe pod <pod-name> -n dev
```

#### Service Not Accessible
```bash
# Issue: Cannot reach service
# Solution 1: Verify service exists
kubectl get svc -n dev

# Solution 2: Check endpoints
kubectl get endpoints -n dev

# Solution 3: Test DNS (if using DNS names)
kubectl run test --rm -it --image=busybox --restart=Never -- nslookup buddha-app.dev

# Solution 4: Use port-forward
kubectl port-forward svc/buddha-app 8080:80 -n dev
```

### Performance Tuning

```bash
# View current resource usage
kubectl top pods -n dev --containers

# Check HPA status (if using autoscaling)
kubectl get hpa -n dev

# Monitor replicas
kubectl get deployment buddha-app -n dev -w
```

### Logs Aggregation

Example commands for integration with log aggregation tools:

```bash
# Export logs to file
kubectl logs deployment/buddha-app -n prod > app-logs.txt

# Get logs from all pods
kubectl logs -l app=buddha-app -n prod --all-containers=true

# Get logs with timestamps
kubectl logs deployment/buddha-app -n prod --timestamps=true
```

## Production Checklist

- [ ] Docker image pushed to registry
- [ ] Kubernetes cluster accessible via kubeconfig
- [ ] All namespaces created (dev, qa, prod)
- [ ] GitHub secrets configured (DOCKER_USERNAME, DOCKER_PASSWORD, KUBECONFIG)
- [ ] Deployment files updated with correct image username
- [ ] Health checks verified in all environments
- [ ] Pod anti-affinity working (check pod distribution)
- [ ] Resource limits appropriate for workload
- [ ] Monitoring and alerting configured
- [ ] Backup strategy in place
- [ ] Disaster recovery plan documented

## Additional Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Gunicorn Documentation](https://docs.gunicorn.org/)
