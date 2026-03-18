# Buddha App - DevOps Quick Reference

## 🚀 Essential Commands

### Local Development
```bash
# Start with Docker Compose
docker-compose up -d                # Start
docker-compose logs -f              # View logs
docker-compose down                 # Stop

# Or run directly
pip install -r requirements.txt
python app.py
```

### Testing
```bash
# Unit tests
pip install pytest pytest-cov
pytest tests/ -v --cov

# Linting
pip install flake8
flake8 app.py
```

### Docker Operations
```bash
# Build image
docker build -t buddha-app:latest .

# Run locally
docker run -p 8080:8080 -e ENV=dev buddha-app:latest

# Push to Docker Hub
docker login
docker tag buddha-app:latest username/buddha-app:latest
docker push username/buddha-app:latest
```

## ☸️ Kubernetes Essential Commands

### Cluster Setup
```bash
# Create namespaces
kubectl create namespace dev
kubectl create namespace qa
kubectl create namespace prod

# Verify
kubectl get namespaces
```

### Deployment
```bash
# Dev environment
kubectl apply -f k8s/dev/deployment.yaml
kubectl apply -f k8s/service.yaml -n dev

# QA environment
kubectl apply -f k8s/qa/deployment.yaml
kubectl apply -f k8s/service.yaml -n qa

# Production environment
kubectl apply -f k8s/prod/deployment.yaml
kubectl apply -f k8s/service.yaml -n prod
```

### Monitoring & Troubleshooting
```bash
# Check status
kubectl get deployments -n dev
kubectl get pods -n dev
kubectl get svc -n dev

# View logs
kubectl logs deployment/buddha-app -n dev
kubectl logs -f deployment/buddha-app -n dev

# Describe resources
kubectl describe pod <pod-name> -n dev
kubectl describe deployment buddha-app -n dev

# Port forward
kubectl port-forward svc/buddha-app 8080:80 -n dev

# Watch rollout
kubectl rollout status deployment/buddha-app -n dev

# Scale (manual)
kubectl scale deployment buddha-app --replicas=5 -n prod

# Rollback if needed
kubectl rollout undo deployment/buddha-app -n dev
```

## 🔄 CI/CD Pipeline

### GitHub Secrets Required
```
DOCKER_USERNAME   = your-docker-username
DOCKER_PASSWORD   = your-docker-api-token
KUBECONFIG        = base64(~/.kube/config)
```

### Get Base64 Kubeconfig
```bash
# Linux/macOS
cat ~/.kube/config | base64 | pbcopy

# Windows PowerShell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\.kube\config")) | Set-Clipboard
```

### Branch → Environment Mapping
```
dev branch  → dev namespace  (1 replica)
qa branch   → qa namespace   (2 replicas)
main branch → prod namespace (3 replicas)
```

### Pipeline Trigger
```bash
# Auto-triggers on push
git push origin dev    # Deploys to dev
git push origin qa     # Deploys to qa
git push origin main   # Deploys to prod
```

## 🧪 API Endpoints

| Endpoint | Method | Response |
|----------|--------|----------|
| `/` | GET | `Hello from Buddha App - {ENV}` |
| `/health` | GET | `{"status": "healthy", "env": "dev"}` |
| `/version` | GET | `{"version": "1.0.0"}` |

## 📊 Image Tags

The pipeline pushes 3 tags per deployment:
```
buddha-app:abc123def        # Commit SHA
buddha-app:dev              # Branch name
buddha-app:latest           # Latest tag
```

## 🔐 Production Features

| Feature | Dev | QA | Prod |
|---------|-----|----|----|
| Replicas | 1 | 2 | 3 |
| Memory Request | 128Mi | 256Mi | 512Mi |
| Memory Limit | 256Mi | 512Mi | 1Gi |
| CPU Request | 100m | 200m | 500m |
| CPU Limit | 500m | 1000m | 2000m |
| Pod Anti-Affinity | None | Preferred | Required |
| Topology Spread | No | No | Yes |

## 🛠️ Makefile Commands

```bash
make help           # Show all commands
make install        # Install dependencies
make dev            # Run app locally
make test           # Run tests
make lint           # Lint code
make build          # Build Docker image
make docker-run     # Run Docker container
make docker-push    # Push to Docker Hub
make k8s-deploy     # Deploy to Kubernetes
make clean          # Clean up generated files
```

## 🐛 Common Issues & Fixes

### Docker Image Issues
```bash
# Image not found
docker pull username/buddha-app:latest

# Build fails
docker build -t buddha-app:latest . --no-cache

# Container exits
docker run -it buddha-app:latest /bin/bash
```

### Kubernetes Issues
```bash
# Pod won't start
kubectl describe pod <pod-name> -n dev
kubectl logs <pod-name> -n dev

# Service not accessible
kubectl get endpoints -n dev
kubectl port-forward svc/buddha-app 8080:80 -n dev

# Image pull error
kubectl get events -n dev
# Check image exists: docker pull username/buddha-app:tag

# Pod pending
kubectl describe pod <pod-name> -n dev
# Check node capacity: kubectl top nodes
```

### Pipeline Failures
1. Go to GitHub → Actions → Failed workflow
2. Check logs for error messages
3. Verify secrets are set: `Settings → Secrets`
4. Confirm image pushed to Docker Hub
5. Check kubeconfig is valid base64

## 📈 Scaling & Performance

### Horizontal Scaling
```bash
# Manual scale
kubectl scale deployment buddha-app --replicas=10 -n prod

# Auto-scaling (if HPA installed)
kubectl apply -f k8s/hpa.yaml
kubectl get hpa -n prod -w
```

### View Resource Usage
```bash
# Nodes
kubectl top nodes

# Pods
kubectl top pods -n prod

# Deployment details
kubectl describe deployment buddha-app -n prod
```

## 🔄 Rolling Updates

```bash
# Update image
kubectl set image deployment/buddha-app \
  buddha-app=username/buddha-app:new-tag \
  -n prod

# Watch update
kubectl rollout status deployment/buddha-app -n prod -w

# Rollback if issues
kubectl rollout undo deployment/buddha-app -n prod

# View history
kubectl rollout history deployment/buddha-app -n prod
```

## 📝 File Locations

| File | Purpose |
|------|---------|
| `app.py` | Flask application |
| `Dockerfile` | Container definition |
| `docker-compose.yml` | Local development |
| `.github/workflows/pipeline.yml` | CI/CD pipeline |
| `k8s/dev/deployment.yaml` | Dev deployment |
| `k8s/qa/deployment.yaml` | QA deployment |
| `k8s/prod/deployment.yaml` | Prod deployment |
| `k8s/service.yaml` | Kubernetes service |
| `k8s/hpa.yaml` | Auto-scaling config |
| `k8s/configmap.yaml` | Configuration example |

## 🆘 Emergency Commands

```bash
# Get all resources in namespace
kubectl get all -n prod

# Force delete stuck pod
kubectl delete pod <name> --grace-period=0 --force -n prod

# Check cluster health
kubectl cluster-info
kubectl get nodes -o wide

# Emergency restart
kubectl rollout restart deployment/buddha-app -n prod

# Get recent events
kubectl get events -n prod --sort-by='.lastTimestamp'
```

## 📚 Documentation Files

- **README.md** - Complete project guide
- **DEPLOYMENT.md** - Step-by-step deployment
- **PROJECT_SUMMARY.md** - Project overview
- **This file** - Quick reference

## 🎯 Development Workflow

```
1. Create feature branch from dev
   git checkout -b feature/xyz

2. Make changes & test locally
   python app.py
   pytest tests/

3. Commit & push
   git push origin feature/xyz

4. Create PR → merge to dev
   → GitHub Actions builds → Deploys to dev

5. Merge dev to qa
   → GitHub Actions builds → Deploys to qa (2 replicas)

6. Merge qa to main
   → GitHub Actions builds → Deploys to prod (3 replicas)
```

---

**Pro Tips**:
- Always test locally before pushing
- Check `kubectl get events` when debugging
- Use `kubectl logs -f` for real-time monitoring
- Tag releases with version numbers
- Keep kubeconfig secure and rotated
- Monitor resource usage regularly
- Review GitHub Actions logs for pipeline issues

**Need help?** Check DEPLOYMENT.md for detailed instructions.
