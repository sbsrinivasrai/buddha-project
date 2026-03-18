# Buddha App - Production-Ready DevOps Project

A complete production-ready microservice application with a full CI/CD pipeline, Kubernetes deployment, and Docker containerization.

## Overview

Buddha App is a simple yet robust Flask-based web server designed to demonstrate DevOps best practices including:
- Modern CI/CD pipeline with GitHub Actions
- Multi-environment Kubernetes deployments (dev, qa, prod)
- Docker containerization with security hardening
- Health checks and monitoring endpoints
- Production-grade configuration

## Features

### Application Endpoints

- **`GET /`** - Returns greeting with environment
  ```
  Hello from Buddha App - {ENV}
  ```

- **`GET /health`** - Health check endpoint for deployments
  ```json
  {
    "status": "healthy",
    "env": "prod"
  }
  ```

- **`GET /version`** - Version information
  ```json
  {
    "version": "1.0.0"
  }
  ```

## Project Structure

```
buddha/
├── app.py                          # Main Flask application
├── requirements.txt                # Python dependencies
├── Dockerfile                      # Production Docker image
├── docker-compose.yml              # Local development setup
├── .dockerignore                   # Docker build exclusions
├── .gitignore                      # Git exclusions
├── .env.example                    # Environment variables template
├── README.md                       # This file
│
├── .github/workflows/
│   └── pipeline.yml               # Complete CI/CD pipeline
│
└── k8s/                           # Kubernetes manifests
    ├── service.yaml               # Service definition (shared)
    ├── dev/
    │   └── deployment.yaml        # Dev deployment (1 replica)
    ├── qa/
    │   └── deployment.yaml        # QA deployment (2 replicas)
    └── prod/
        └── deployment.yaml        # Prod deployment (3 replicas)
```

## Quick Start

### Local Development

#### Prerequisites
- Python 3.11+
- Docker & Docker Compose (optional)

#### Option 1: Direct Python
```bash
# Install dependencies
pip install -r requirements.txt

# Run the application
export ENV=dev
python app.py
```

#### Option 2: Docker Compose
```bash
# Build and run
docker-compose up -d

# View logs
docker-compose logs -f buddha-app

# Stop
docker-compose down
```

Visit http://localhost:8080 in your browser.

### Verify Installation

```bash
# Check main endpoint
curl http://localhost:8080
# Output: Hello from Buddha App - dev

# Check health
curl http://localhost:8080/health
# Output: {"status":"healthy","env":"dev"}

# Check version
curl http://localhost:8080/version
# Output: {"version":"1.0.0"}
```

## Docker

### Build Image
```bash
docker build -t buddha-app:latest .
```

### Run Container
```bash
docker run -p 8080:8080 -e ENV=prod buddha-app:latest
```

### Push to Docker Hub
```bash
docker tag buddha-app:latest your-username/buddha-app:latest
docker push your-username/buddha-app:latest
```

## CI/CD Pipeline

### GitHub Actions Workflow (`.github/workflows/pipeline.yml`)

The pipeline automatically runs on push to `dev`, `qa`, and `main` branches.

#### Pipeline Stages

1. **Build** - Builds Docker image and caches layers
2. **Test** - Runs unit tests, linting, and code coverage
3. **Push** - Pushes image to Docker Hub with multiple tags:
   - `{username}/buddha-app:{commit-sha}`
   - `{username}/buddha-app:{branch-name}`
   - `{username}/buddha-app:latest`
4. **Deploy** - Deploys to Kubernetes with namespace-based routing:
   - `dev` branch → `dev` namespace (1 replica)
   - `qa` branch → `qa` namespace (2 replicas)
   - `main` branch → `prod` namespace (3 replicas)

### Required GitHub Secrets

Add these secrets to your GitHub repository settings:

```
DOCKER_USERNAME    - Your Docker Hub username
DOCKER_PASSWORD    - Your Docker Hub API token or password
KUBECONFIG         - Base64-encoded kubeconfig file
```

#### Encoding KUBECONFIG for GitHub Secrets
```bash
# On macOS/Linux
cat ~/.kube/config | base64 | pbcopy

# On Windows PowerShell
[Convert]::ToBase64String([System.IO.File]::ReadAllBytes("$env:USERPROFILE\.kube\config")) | Set-Clipboard
```

## Kubernetes Deployment

### Prerequisites
- Kubernetes cluster running
- kubectl configured
- Namespaces created: `dev`, `qa`, `prod`

### Create Namespaces
```bash
kubectl create namespace dev
kubectl create namespace qa
kubectl create namespace prod
```

### Manual Deployment

#### Dev Environment
```bash
kubectl apply -f k8s/dev/deployment.yaml
kubectl apply -f k8s/service.yaml -n dev
```

#### QA Environment
```bash
kubectl apply -f k8s/qa/deployment.yaml
kubectl apply -f k8s/service.yaml -n qa
```

#### Production Environment
```bash
kubectl apply -f k8s/prod/deployment.yaml
kubectl apply -f k8s/service.yaml -n prod
```

### Verify Deployment
```bash
# List deployments
kubectl get deployments -n dev

# Check pods
kubectl get pods -n dev

# View services
kubectl get svc -n dev

# Check deployment status
kubectl rollout status deployment/buddha-app -n dev

# View logs
kubectl logs -f deployment/buddha-app -n dev

# Port forward to local machine
kubectl port-forward svc/buddha-app 8080:80 -n dev
```

### Access Application

#### Via NodePort
```bash
# Get node IP
kubectl get nodes -o jsonpath='{.items[0].status.addresses[0].address}'

# Access via: http://{NODE_IP}:30080
```

#### Via Port Forward
```bash
kubectl port-forward svc/buddha-app 8080:80 -n dev
# Access via: http://localhost:8080
```

## Kubernetes Features

### Health Checks
- **Liveness Probe**: Restarts unhealthy containers
- **Readiness Probe**: Removes unhealthy pods from load balancer

### Resource Management
- **Requests**: Minimum guaranteed resources
- **Limits**: Maximum allowed resources
- Scales across environments:
  - Dev: 128Mi RAM, 100m CPU
  - QA: 256Mi RAM, 200m CPU
  - Prod: 512Mi RAM, 500m CPU

### Security
- Non-root user execution (UID 1000)
- Read-only filesystem where possible
- Dropped capabilities
- Security contexts enforced

### High Availability
- **QA**: Pod anti-affinity (prefer different nodes)
- **Prod**: Required pod anti-affinity + topology spread constraints
- Rolling updates with zero downtime

## Environment Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ENV` | `dev` | Deployment environment |
| `PYTHONUNBUFFERED` | `1` | Python output buffering |

### .env File
```bash
cp .env.example .env
# Edit .env with your configuration
```

## Production Best Practices Implemented

✅ **Container Security**
- Non-root user
- Minimal base image (python:3.11-slim)
- Security scanning in pipeline

✅ **Resource Management**
- CPU and memory requests/limits
- Environment-specific sizing

✅ **Reliability**
- Health checks (liveness + readiness)
- Rolling updates with surge control
- Graceful termination (30s grace period)

✅ **Scalability**
- Horizontal pod autoscaling ready
- Load balanced across zones
- Anti-affinity rules for distribution

✅ **Observability**
- Health endpoint for monitoring
- Kubernetes native probes
- Structured logging

✅ **CI/CD Automation**
- Automated builds on push
- Multi-stage pipeline
- Image tagging strategy
- Automated Kubernetes deployment

## Testing

### Run Unit Tests (with pytest)
```bash
pip install pytest pytest-cov
pytest tests/ -v
```

### Linting
```bash
pip install flake8
flake8 app.py
```

## Troubleshooting

### Container Won't Start
```bash
# Check logs
docker-compose logs buddha-app

# Verify health endpoint
curl http://localhost:8080/health
```

### Pod Not Ready
```bash
# Check pod status
kubectl describe pod <pod-name> -n <namespace>

# Check logs
kubectl logs <pod-name> -n <namespace>

# Check health endpoint
kubectl exec <pod-name> -n <namespace> -- curl localhost:8080/health
```

### Pipeline Failures
1. Check GitHub Actions logs: Settings → Actions → Workflow runs
2. Verify secrets are set correctly
3. Check Docker Hub credentials
4. Verify kubeconfig is base64 encoded properly

## Monitoring & Metrics

With the health endpoints, you can integrate with monitoring tools:

```bash
# Prometheus scrape example
curl http://localhost:8080/health | jq .

# Grafana dashboard can track status
# ELK stack can aggregate logs
```

## Scaling

### Horizontal Scaling

#### Kubernetes
```bash
# Scale deployment
kubectl scale deployment buddha-app --replicas=5 -n prod
```

#### CI/CD Update
Modify replica count in `k8s/{env}/deployment.yaml`

### Vertical Scaling
Update `resources.requests` and `resources.limits` in deployment files

## Performance Tuning

### Gunicorn Settings (Dockerfile)
- Workers: 4 (adjust based on CPU cores: `2 * cpu_cores + 1`)
- Timeout: 60s (adjust for long-running requests)
- Bind: 0.0.0.0:8080 (all interfaces)

## Security Considerations

1. **Image Tags**: Use specific versions, not `latest` in production
2. **Secrets**: Store sensitive data in Kubernetes Secrets
3. **RBAC**: Implement role-based access control
4. **Network Policies**: Restrict pod-to-pod communication
5. **Image Scanning**: Scan for vulnerabilities in CI/CD
6. **Secret Rotation**: Regularly update Docker credentials

## Contributing

1. Create feature branch: `git checkout -b feature/xyz`
2. Make changes and commit: `git commit -m 'Add feature'`
3. Push to branch: `git push origin feature/xyz`
4. Create pull request to appropriate branch (dev/qa/main)

## Deployment Strategy

```
Feature Branch → git push → dev
                    ↓
      GitHub Actions (build/test/push)
                    ↓
         Auto-deploy to dev namespace
                    ↓
      PR to qa branch → git merge
                    ↓
    Auto-deploy to qa namespace (2 replicas)
                    ↓
      PR to main branch → git merge
                    ↓
 Auto-deploy to prod namespace (3 replicas)
```

## License

MIT

## Support

For issues and questions:
1. Check the troubleshooting section
2. Review GitHub Actions logs
3. Check Kubernetes event logs: `kubectl describe pod <pod> -n <namespace>`

---

**Last Updated**: March 2026  
**Version**: 1.0.0

