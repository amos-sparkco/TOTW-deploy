# 🌊 Multi-Branch Deployment Guide - TaliOnTheWave

This guide explains how to deploy different branches of TaliOnTheWave to your server using branch-specific Docker images.

---

## 📋 Overview

**What You Can Deploy:**
- `main` branch → **Production** environment (`:latest` tag)
- `develop` branch → **Staging** environment (`:staging` tag)
- `MyNewCICDBranch` → **Development** environment (`:mynewcicdbranch` tag)
- Any feature branch → **Development** environment (`:branch-name` tag)

**Multiple Environments Running Simultaneously:**
- ✅ Production on ports 80, 3000, 27017
- ✅ Staging on ports 8081, 3001, 27017
- ✅ Dev/Feature on ports 8082, 3002, 27018

---

## 🔧 Prerequisites on Your Droplet Server

### 1. Install Docker (if not already installed)
```bash
# Update system
sudo apt update
sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add your user to docker group (optional, to run without sudo)
sudo usermod -aG docker $USER
newgrp docker

# Install Docker Compose
sudo apt install docker-compose-plugin -y

# Verify installation
docker --version
docker compose version
```

### 2. Login to GitHub Container Registry
```bash
# If your repository is PRIVATE, you need to login
# Generate a Personal Access Token on GitHub:
# Settings → Developer settings → Personal access tokens → Generate new token
# Select scope: read:packages

# Login (replace YOUR_GITHUB_USERNAME and YOUR_TOKEN)
echo YOUR_TOKEN | docker login ghcr.io -u YOUR_GITHUB_USERNAME --password-stdin

# For PUBLIC repositories, login is not required
```

### 3. Create Directory Structure
```bash
# Create deployment directory
mkdir -p ~/talionthewave
cd ~/talionthewave

# Create environment-specific directories
mkdir -p production
mkdir -p staging
mkdir -p development
```

---

## 🎯 Deployment Scenarios

### **Scenario 1: Deploy Production (main branch)**

```bash
cd ~/talionthewave/production

# Download docker-compose file for remote images
wget https://raw.githubusercontent.com/amos-sparkco/TaliOnTheWave/main/docker-compose.remote.yml

# Create .env file for production
cat > .env << EOF
MONGODB_PASSWORD=your-secure-production-password
JWT_SECRET=your-secure-production-jwt-secret
TWILIO_ACCOUNT_SID=your-twilio-sid
TWILIO_AUTH_TOKEN=your-twilio-token
TWILIO_PHONE_NUMBER=your-twilio-phone
VUE_APP_API_URL=http://your-domain.com:3000
EOF

# Pull latest images
docker compose -f docker-compose.remote.yml pull

# Start services
docker compose -f docker-compose.remote.yml up -d

# Check status
docker compose -f docker-compose.remote.yml ps

# View logs
docker compose -f docker-compose.remote.yml logs -f
```

**Access:**
- Frontend: http://your-server-ip:8080
- Backend API: http://your-server-ip:3000

---

### **Scenario 2: Deploy Staging (develop branch)**

```bash
cd ~/talionthewave/staging

# Download docker-compose file for staging
wget https://raw.githubusercontent.com/amos-sparkco/TaliOnTheWave/main/docker-compose.staging.yml

# Create .env file for staging
cat > .env << EOF
MONGODB_PASSWORD=staging-password-123
JWT_SECRET=staging-jwt-secret-change-me
TWILIO_ACCOUNT_SID=your-twilio-sid
TWILIO_AUTH_TOKEN=your-twilio-token
TWILIO_PHONE_NUMBER=your-twilio-phone
VUE_APP_API_URL=http://your-domain.com:3001
EOF

# Pull staging images
docker compose -f docker-compose.staging.yml pull

# Start services
docker compose -f docker-compose.staging.yml up -d

# Check status
docker compose -f docker-compose.staging.yml ps

# View logs
docker compose -f docker-compose.staging.yml logs -f
```

**Access:**
- Frontend: http://your-server-ip:8081
- Backend API: http://your-server-ip:3001

---

### **Scenario 3: Deploy Feature Branch (MyNewCICDBranch)**

```bash
cd ~/talionthewave/development

# Download docker-compose file for development
wget https://raw.githubusercontent.com/amos-sparkco/TaliOnTheWave/main/docker-compose.dev.yml

# Create .env file for development
cat > .env << EOF
BRANCH_NAME=mynewcicdbranch
MONGODB_PASSWORD=dev-password-123
JWT_SECRET=dev-jwt-secret-not-for-prod
TWILIO_ACCOUNT_SID=your-twilio-sid
TWILIO_AUTH_TOKEN=your-twilio-token
TWILIO_PHONE_NUMBER=your-twilio-phone
VUE_APP_API_URL=http://your-domain.com:3002
EOF

# Pull branch-specific images
docker compose -f docker-compose.dev.yml pull

# Start services
docker compose -f docker-compose.dev.yml up -d

# Check status
docker compose -f docker-compose.dev.yml ps

# View logs
docker compose -f docker-compose.dev.yml logs -f
```

**Access:**
- Frontend: http://your-server-ip:8082
- Backend API: http://your-server-ip:3002

---

## 🔄 Update Deployment (Pull Latest Changes)

### Update Production:
```bash
cd ~/talionthewave/production
docker compose -f docker-compose.remote.yml pull
docker compose -f docker-compose.remote.yml down
docker compose -f docker-compose.remote.yml up -d
```

### Update Staging:
```bash
cd ~/talionthewave/staging
docker compose -f docker-compose.staging.yml pull
docker compose -f docker-compose.staging.yml down
docker compose -f docker-compose.staging.yml up -d
```

### Update Development (specific branch):
```bash
cd ~/talionthewave/development
# Make sure BRANCH_NAME is set in .env file
docker compose -f docker-compose.dev.yml pull
docker compose -f docker-compose.dev.yml down
docker compose -f docker-compose.dev.yml up -d
```

---

## 🛠️ Useful Commands

### View All Running Containers:
```bash
docker ps
```

### View Logs:
```bash
# Production
docker compose -f ~/talionthewave/production/docker-compose.remote.yml logs -f

# Staging
docker compose -f ~/talionthewave/staging/docker-compose.staging.yml logs -f

# Development
docker compose -f ~/talionthewave/development/docker-compose.dev.yml logs -f
```

### Stop Environment:
```bash
# Production
docker compose -f ~/talionthewave/production/docker-compose.remote.yml down

# Staging
docker compose -f ~/talionthewave/staging/docker-compose.staging.yml down

# Development
docker compose -f ~/talionthewave/development/docker-compose.dev.yml down
```

### Restart Environment:
```bash
# Production
docker compose -f ~/talionthewave/production/docker-compose.remote.yml restart

# Staging
docker compose -f ~/talionthewave/staging/docker-compose.staging.yml restart

# Development
docker compose -f ~/talionthewave/development/docker-compose.dev.yml restart
```

### Clean Up Old Images:
```bash
# Remove unused images to free up space
docker image prune -a

# Remove stopped containers
docker container prune

# Remove unused volumes
docker volume prune
```

---

## 🔍 Troubleshooting

### Issue: Can't Pull Images
```bash
# Check if you're logged in (for private repos)
docker login ghcr.io -u YOUR_GITHUB_USERNAME

# Verify image exists
docker pull ghcr.io/amos-sparkco/talionthewave/backend:mynewcicdbranch
```

### Issue: Port Already in Use
```bash
# Check what's using the port
sudo lsof -i :8080

# Stop the conflicting service or change port in docker-compose file
```

### Issue: Container Won't Start
```bash
# Check logs for errors
docker compose logs backend
docker compose logs frontend

# Check container status
docker ps -a
```

### Issue: Database Connection Failed
```bash
# Check MongoDB is running
docker ps | grep mongodb

# Check MongoDB logs
docker logs tali-mongodb-dev

# Verify connection string in .env file
```

---

## 📊 Monitoring

### Check Resource Usage:
```bash
# View container resource usage
docker stats

# View system resources
htop  # or top
```

### Health Checks:
```bash
# Check backend API
curl http://localhost:3000/api/health

# Check if frontend is serving
curl http://localhost:8080
```

---

## 🔐 Security Best Practices

1. **Never commit .env files** to git
2. **Use strong passwords** for production MongoDB
3. **Change default JWT secrets** in production
4. **Keep Docker images updated**:
   ```bash
   docker compose pull
   docker compose up -d
   ```
5. **Set up firewall rules**:
   ```bash
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw allow 22/tcp
   sudo ufw enable
   ```

---

## 🎯 Quick Reference

### Port Mapping:

| Environment | Frontend | Backend | MongoDB |
|-------------|----------|---------|---------|
| Production  | 8080     | 3000    | 27017   |
| Staging     | 8081     | 3001    | 27017   |
| Development | 8082     | 3002    | 27018   |

### Image Tags:

| Branch | Backend Tag | Frontend Tag |
|--------|-------------|--------------|
| main   | `:latest`   | `:latest`    |
| develop | `:staging`  | `:staging`   |
| MyNewCICDBranch | `:mynewcicdbranch` | `:mynewcicdbranch` |
| feature-xyz | `:feature-xyz` | `:feature-xyz` |

---

## 📚 Next Steps

1. ✅ Set up production environment
2. ✅ Configure domain and SSL (use Nginx + Let's Encrypt)
3. ✅ Set up automated backups for MongoDB
4. ✅ Configure monitoring (Prometheus + Grafana)
5. ✅ Set up log aggregation

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**

*Last updated: 2025-11-02*
