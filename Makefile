.PHONY: help install dev test lint build run docker-build docker-run docker-push k8s-deploy clean

help:
	@echo "Buddha App - DevOps Project"
	@echo ""
	@echo "Available commands:"
	@echo "  make install        - Install dependencies"
	@echo "  make dev            - Run app in development mode"
	@echo "  make test           - Run tests"
	@echo "  make lint           - Lint code"
	@echo "  make build          - Build local docker image"
	@echo "  make docker-run     - Run docker container locally"
	@echo "  make docker-push    - Push image to Docker Hub"
	@echo "  make clean          - Clean up generated files"

install:
	pip install -r requirements.txt
	pip install pytest pytest-cov flake8

dev:
	export ENV=dev && python app.py

test:
	pytest tests/ -v --cov=. --cov-report=term-missing

lint:
	flake8 app.py --count --select=E9,F63,F7,F82 --show-source --statistics

build:
	docker build -t buddha-app:latest .

docker-run: build
	docker run -p 8080:8080 -e ENV=dev buddha-app:latest

docker-push: build
	@read -p "Enter Docker Hub username: " USERNAME; \
	docker tag buddha-app:latest $$USERNAME/buddha-app:latest; \
	docker push $$USERNAME/buddha-app:latest

k8s-deploy:
	@echo "Creating namespaces..."
	kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -
	kubectl create namespace qa --dry-run=client -o yaml | kubectl apply -f -
	kubectl create namespace prod --dry-run=client -o yaml | kubectl apply -f -
	@echo "Deploying to dev..."
	kubectl apply -f k8s/dev/deployment.yaml
	kubectl apply -f k8s/service.yaml -n dev
	@echo "Deployment complete. Use 'kubectl get pods -n dev' to check status"

clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache/ .coverage htmlcov/ dist/ build/ *.egg-info/
	docker rmi buddha-app:latest 2>/dev/null || true
