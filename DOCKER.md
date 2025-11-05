# 🐳 Docker Setup Guide - TaliOnTheWave

Complete guide for running TaliOnTheWave using Docker and Docker Compose.

## 📦 What's Included

- **Backend Dockerfile** - Node.js/Express API container
- **Frontend Dockerfile** - Vue.js app with Nginx (multi-stage build)
- **docker-compose.yml** - Local development setup with MongoDB
- **docker-compose.prod.yml** - Production-optimized configuration
- **nginx.conf** - Nginx configuration for frontend (SPA routing + API proxy)
- **.dockerignore** - Optimized Docker build context

## 🚀 Quick Start

### Prerequisites

- Docker Desktop (Windows/Mac) or Docker Engine (Linux)
- Docker Compose v2.0+
- Git

**Check your Docker installation:**
```bash
docker --version
docker-compose --version
```

### 1. Clone and Setup Environment

```bash
# Navigate to project
cd TaliOnTheWave

# Copy environment template
copy .env.example .env

# Edit .env with your configuration
notepad .env
```

**Minimum required in `.env`:**
```env
NODE_ENV=development
MONGO_ROOT_USERNAME=admin
MONGO_ROOT_PASSWORD=password123
JWT_SECRET=change-this-to-a-secure-random-string-min-32-chars
```

### 2. Build and Run

```bash
# Build and start all services
docker-compose up --build

# Or run in detached mode (background)
docker-compose up -d --build
```

**Access your application:**
- Frontend: http://localhost
- Backend API: http://localhost:3000
- Health check: http://localhost:3000/ping
- MongoDB: localhost:27017

### 3. Stop Services

```bash
# Stop containers (preserves data)
docker-compose down

# Stop and remove volumes (deletes database data)
docker-compose down -v
```

---

## 🛠️ Development Workflow

### View Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f mongodb
```

### Rebuild After Code Changes

**Backend changes:**
```bash
docker-compose restart backend
```

**Frontend changes:**
```bash
docker-compose up -d --build frontend
```

**All services:**
```bash
docker-compose up -d --build
```

### Execute Commands in Containers

```bash
# Access backend shell
docker-compose exec backend sh

# Run npm commands in backend
docker-compose exec backend npm install axios

# Access MongoDB shell
docker-compose exec mongodb mongosh -u admin -p password123

# Access frontend shell
docker-compose exec frontend sh
```

### Database Management

```bash
# Backup MongoDB
docker-compose exec mongodb mongodump --out=/data/backup

# View database
docker-compose exec mongodb mongosh -u admin -p password123
> use tali-on-the-wave
> db.users.find()
> exit
```

---

## 🏭 Production Deployment

### Using docker-compose.prod.yml

**Important:** For production, use MongoDB Atlas (cloud) instead of containerized MongoDB.

1. **Setup MongoDB Atlas:**
   - Go to [mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas)
   - Create free M0 cluster
   - Get connection string

2. **Create production .env:**
```env
NODE_ENV=production
MONGODB_URI=mongodb+srv://user:password@cluster.mongodb.net/tali-on-the-wave
JWT_SECRET=your-production-secret-min-32-characters
TWILIO_ACCOUNT_SID=your-twilio-sid
TWILIO_AUTH_TOKEN=your-twilio-token
TWILIO_PHONE_NUMBER=+1234567890
VUE_APP_API_URL=https://api.yourdomain.com
```

3. **Deploy:**
```bash
# Build and run production containers
docker-compose -f docker-compose.prod.yml up -d --build

# View logs
docker-compose -f docker-compose.prod.yml logs -f

# Stop
docker-compose -f docker-compose.prod.yml down
```

### Production Best Practices

- ✅ Use external managed MongoDB (MongoDB Atlas)
- ✅ Use environment variables for all secrets
- ✅ Enable HTTPS with SSL certificates (use reverse proxy like Traefik or Caddy)
- ✅ Set up health checks and monitoring
- ✅ Implement log aggregation
- ✅ Use Docker secrets for sensitive data
- ✅ Run containers as non-root users (already configured)
- ✅ Limit container resources (CPU, memory)

---

## 🌐 Cloud Deployment Options

### Option 1: AWS ECS (Elastic Container Service)

```bash
# Install AWS CLI
aws configure

# Create ECR repositories
aws ecr create-repository --repository-name tali-backend
aws ecr create-repository --repository-name tali-frontend

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Build and tag images
docker build -t tali-backend ./backend
docker tag tali-backend:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/tali-backend:latest

docker build -t tali-frontend ./frontend
docker tag tali-frontend:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/tali-frontend:latest

# Push to ECR
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/tali-backend:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/tali-frontend:latest

# Create ECS cluster, task definitions, and services via AWS Console or CLI
```

### Option 2: Google Cloud Run

```bash
# Install gcloud CLI
gcloud auth login
gcloud config set project YOUR_PROJECT_ID

# Build and deploy backend
cd backend
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/tali-backend
gcloud run deploy tali-backend \
  --image gcr.io/YOUR_PROJECT_ID/tali-backend \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars NODE_ENV=production,MONGODB_URI=YOUR_MONGODB_URI

# Build and deploy frontend
cd ../frontend
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/tali-frontend
gcloud run deploy tali-frontend \
  --image gcr.io/YOUR_PROJECT_ID/tali-frontend \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

### Option 3: Azure Container Apps

```bash
# Install Azure CLI
az login

# Create resource group
az group create --name TaliOnTheWave --location eastus

# Create container registry
az acr create --resource-group TaliOnTheWave --name taliregistry --sku Basic

# Build and push images
az acr build --registry taliregistry --image tali-backend ./backend
az acr build --registry taliregistry --image tali-frontend ./frontend

# Create container app environment
az containerapp env create \
  --name tali-env \
  --resource-group TaliOnTheWave \
  --location eastus

# Deploy backend
az containerapp create \
  --name tali-backend \
  --resource-group TaliOnTheWave \
  --environment tali-env \
  --image taliregistry.azurecr.io/tali-backend:latest \
  --target-port 3000 \
  --ingress external \
  --env-vars NODE_ENV=production MONGODB_URI=YOUR_URI

# Deploy frontend
az containerapp create \
  --name tali-frontend \
  --resource-group TaliOnTheWave \
  --environment tali-env \
  --image taliregistry.azurecr.io/tali-frontend:latest \
  --target-port 80 \
  --ingress external
```

### Option 4: DigitalOcean App Platform

1. Connect GitHub repository
2. Select "Docker Compose" as deployment method
3. Configure environment variables in dashboard
4. Deploy automatically on git push

**Or use DigitalOcean CLI:**
```bash
# Install doctl
doctl auth init

# Create app
doctl apps create --spec .do/app.yaml
```

**Create `.do/app.yaml`:**
```yaml
name: tali-on-the-wave
services:
  - name: backend
    github:
      repo: yourusername/TaliOnTheWave
      branch: main
      deploy_on_push: true
    dockerfile_path: backend/Dockerfile
    envs:
      - key: NODE_ENV
        value: production
      - key: MONGODB_URI
        value: ${MONGODB_URI}
    http_port: 3000
  - name: frontend
    github:
      repo: yourusername/TaliOnTheWave
      branch: main
      deploy_on_push: true
    dockerfile_path: frontend/Dockerfile
    http_port: 80
```

---

## 🔍 Troubleshooting

### Container won't start

```bash
# Check logs
docker-compose logs backend

# Check container status
docker-compose ps

# Inspect container
docker inspect tali-backend
```

### Port already in use

```bash
# Windows - find process using port
netstat -ano | findstr :3000
taskkill /PID <process_id> /F

# Or change port in .env
PORT=3001
```

### Database connection failed

```bash
# Check MongoDB is running
docker-compose ps mongodb

# Test connection
docker-compose exec mongodb mongosh -u admin -p password123

# Check backend logs
docker-compose logs backend | findstr "MongoDB"
```

### Build fails

```bash
# Clean Docker cache
docker system prune -a

# Rebuild without cache
docker-compose build --no-cache

# Check Dockerfile syntax
docker build -t test ./backend
```

### Out of disk space

```bash
# Check Docker disk usage
docker system df

# Clean up
docker system prune -a --volumes

# Remove unused images
docker image prune -a
```

---

## 📊 Monitoring & Health Checks

### Built-in Health Checks

All containers have health checks configured:

```bash
# Check health status
docker-compose ps

# View health check logs
docker inspect tali-backend --format='{{json .State.Health}}' | jq
```

### Manual Health Checks

```bash
# Backend health
curl http://localhost:3000/ping

# Frontend health
curl http://localhost

# MongoDB health
docker-compose exec mongodb mongosh --eval "db.adminCommand('ping')"
```

---

## 🔐 Security Checklist

- [ ] Use strong passwords in .env
- [ ] Never commit .env to git
- [ ] Run containers as non-root (already configured)
- [ ] Use Docker secrets for production
- [ ] Keep base images updated
- [ ] Scan images for vulnerabilities: `docker scan tali-backend`
- [ ] Limit container resources
- [ ] Enable Docker Content Trust
- [ ] Use private registries for production
- [ ] Implement network policies

---

## 📈 Performance Optimization

### Build Optimization

```dockerfile
# Use multi-stage builds (already implemented)
# Use .dockerignore to exclude unnecessary files (already configured)
# Leverage layer caching by ordering COPY commands correctly
```

### Runtime Optimization

```bash
# Limit container resources
docker-compose up -d --scale backend=2  # Scale backend to 2 instances
```

**Resource limits in docker-compose.prod.yml:**
```yaml
deploy:
  resources:
    limits:
      cpus: '1'
      memory: 512M
```

---

## 🧪 Testing

### Run tests in containers

```bash
# Backend tests
docker-compose exec backend npm test

# Frontend tests
docker-compose exec frontend npm run test

# Integration tests
docker-compose run --rm backend npm run test:integration
```

---

## 📚 Useful Commands Reference

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f [service_name]

# Rebuild service
docker-compose up -d --build [service_name]

# Execute command in container
docker-compose exec [service_name] [command]

# List containers
docker-compose ps

# View resource usage
docker stats

# Clean everything
docker-compose down -v
docker system prune -a

# Export/Import images
docker save -o tali-backend.tar tali-backend
docker load -i tali-backend.tar
```

---

## 🆘 Getting Help

- Docker Documentation: https://docs.docker.com
- Docker Compose Reference: https://docs.docker.com/compose/compose-file/
- MongoDB Docker: https://hub.docker.com/_/mongo
- Nginx Docker: https://hub.docker.com/_/nginx

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**

*Last updated: 2025-10-19*
