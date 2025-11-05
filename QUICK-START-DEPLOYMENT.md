# 🚀 Quick Start - Deploy MyNewCICDBranch to Droplet Server

This is a step-by-step guide to deploy your `MyNewCICDBranch` branch to your droplet server.

---

## ⚡ Prerequisites

Make sure your GitHub Actions workflow has completed successfully and images are available:
- `ghcr.io/amos-sparkco/talionthewave/backend:mynewcicdbranch`
- `ghcr.io/amos-sparkco/talionthewave/frontend:mynewcicdbranch`

---

## 📝 Step-by-Step Deployment

### **Step 1: SSH into Your Droplet Server**

```bash
ssh root@your-droplet-ip
# or
ssh your-username@your-droplet-ip
```

---

### **Step 2: Create Deployment Directory**

```bash
# Create directory structure
mkdir -p ~/talionthewave/development
cd ~/talionthewave/development
```

---

### **Step 3: Download docker-compose.dev.yml**

```bash
# Download the docker-compose file
wget https://raw.githubusercontent.com/amos-sparkco/TaliOnTheWave/main/docker-compose.dev.yml
```

Or manually create it:

```bash
cat > docker-compose.dev.yml << 'EOF'
# Docker Compose for DEV environment (feature branches)

services:
  mongodb:
    image: mongo:7
    container_name: tali-mongodb-dev
    ports:
      - "27018:27017"
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: ${MONGODB_PASSWORD:-devpassword123}
    volumes:
      - mongodb-dev-data:/data/db
    networks:
      - tali-network-dev

  backend:
    image: ghcr.io/amos-sparkco/talionthewave/backend:${BRANCH_NAME:-main}
    container_name: tali-backend-dev
    ports:
      - "3002:3000"
    environment:
      - NODE_ENV=development
      - PORT=3000
      - MONGODB_URI=mongodb://admin:${MONGODB_PASSWORD:-devpassword123}@mongodb:27017/tali-on-the-wave-dev?authSource=admin
      - JWT_SECRET=${JWT_SECRET:-dev-jwt-secret-not-for-prod}
    depends_on:
      - mongodb
    networks:
      - tali-network-dev
    restart: unless-stopped

  frontend:
    image: ghcr.io/amos-sparkco/talionthewave/frontend:${BRANCH_NAME:-main}
    container_name: tali-frontend-dev
    ports:
      - "8082:8080"
    depends_on:
      - backend
    networks:
      - tali-network-dev
    environment:
      - VUE_APP_API_URL=${VUE_APP_API_URL:-http://localhost:3002}
    restart: unless-stopped

networks:
  tali-network-dev:
    driver: bridge

volumes:
  mongodb-dev-data:
EOF
```

---

### **Step 4: Create .env File**

```bash
cat > .env << 'EOF'
# Branch name (IMPORTANT - must match your GitHub branch name, lowercase)
BRANCH_NAME=mynewcicdbranch

# MongoDB Configuration
MONGODB_PASSWORD=devpassword123

# JWT Secret
JWT_SECRET=dev-jwt-secret-not-for-production

# API URL (use your server IP)
VUE_APP_API_URL=http://localhost:3002
EOF
```

**⚠️ IMPORTANT:** Replace `mynewcicdbranch` with your actual branch name (lowercase, no special characters except hyphens)

---

### **Step 5: Pull Docker Images**

```bash
# Pull the branch-specific images from GitHub
docker compose -f docker-compose.dev.yml pull
```

Expected output:
```
[+] Pulling 3/3
 ✔ mongodb Pulled
 ✔ backend Pulled
 ✔ frontend Pulled
```

---

### **Step 6: Start the Services**

```bash
# Start all services in detached mode
docker compose -f docker-compose.dev.yml up -d
```

Expected output:
```
[+] Running 3/3
 ✔ Container tali-mongodb-dev    Started
 ✔ Container tali-backend-dev    Started
 ✔ Container tali-frontend-dev   Started
```

---

### **Step 7: Verify Everything is Running**

```bash
# Check container status
docker compose -f docker-compose.dev.yml ps
```

You should see all three containers with status "Up":
```
NAME                  STATUS          PORTS
tali-mongodb-dev      Up 5 seconds    0.0.0.0:27018->27017/tcp
tali-backend-dev      Up 4 seconds    0.0.0.0:3002->3000/tcp
tali-frontend-dev     Up 3 seconds    0.0.0.0:8082->8080/tcp
```

---

### **Step 8: Check Logs (Optional)**

```bash
# View all logs
docker compose -f docker-compose.dev.yml logs -f

# View specific service logs
docker compose -f docker-compose.dev.yml logs -f backend
docker compose -f docker-compose.dev.yml logs -f frontend
docker compose -f docker-compose.dev.yml logs -f mongodb
```

Press `Ctrl+C` to exit logs.

---

### **Step 9: Test the Application**

**Find your server IP:**
```bash
curl ifconfig.me
# or
hostname -I | awk '{print $1}'
```

**Access the application:**
- Frontend: `http://YOUR_SERVER_IP:8082`
- Backend API: `http://YOUR_SERVER_IP:3002`

**Test backend health:**
```bash
curl http://localhost:3002/api/health
# or
curl http://YOUR_SERVER_IP:3002/api/health
```

---

## 🔄 Update to Latest Version

When you push new changes to `MyNewCICDBranch` and GitHub Actions builds new images:

```bash
cd ~/talionthewave/development

# Pull latest images
docker compose -f docker-compose.dev.yml pull

# Restart with new images
docker compose -f docker-compose.dev.yml down
docker compose -f docker-compose.dev.yml up -d

# Or use restart (but won't pull new images)
docker compose -f docker-compose.dev.yml restart
```

---

## 🛑 Stop the Application

```bash
cd ~/talionthewave/development

# Stop all services
docker compose -f docker-compose.dev.yml down

# Stop and remove volumes (WARNING: deletes database data)
docker compose -f docker-compose.dev.yml down -v
```

---

## 🔍 Troubleshooting

### Problem: Images Not Found

**Error:** `pull access denied, repository does not exist or may require 'docker login'`

**Solution:**
```bash
# For private repositories, login to GitHub Container Registry
docker login ghcr.io -u YOUR_GITHUB_USERNAME
# Enter your Personal Access Token when prompted
```

### Problem: Port Already in Use

**Error:** `Bind for 0.0.0.0:8082 failed: port is already allocated`

**Solution:**
```bash
# Check what's using the port
sudo lsof -i :8082

# Stop the conflicting service or change port in docker-compose.dev.yml
```

### Problem: Backend Can't Connect to MongoDB

**Check:**
1. MongoDB is running: `docker ps | grep mongodb`
2. Check MongoDB logs: `docker logs tali-mongodb-dev`
3. Verify .env file has correct MONGODB_PASSWORD
4. Check backend logs: `docker logs tali-backend-dev`

### Problem: Frontend Shows API Error

**Check:**
1. Backend is running: `curl http://localhost:3002/api/health`
2. Check VUE_APP_API_URL in .env file
3. Check backend logs for errors

---

## 📋 Useful Commands Cheat Sheet

```bash
# Navigate to deployment directory
cd ~/talionthewave/development

# View running containers
docker compose -f docker-compose.dev.yml ps

# View logs (all services)
docker compose -f docker-compose.dev.yml logs -f

# View logs (specific service)
docker compose -f docker-compose.dev.yml logs -f backend

# Restart specific service
docker compose -f docker-compose.dev.yml restart backend

# Stop all services
docker compose -f docker-compose.dev.yml down

# Start all services
docker compose -f docker-compose.dev.yml up -d

# Pull latest images
docker compose -f docker-compose.dev.yml pull

# Execute command in container
docker compose -f docker-compose.dev.yml exec backend sh
docker compose -f docker-compose.dev.yml exec mongodb mongosh

# View resource usage
docker stats

# Clean up unused images
docker image prune -a
```

---

## 🎯 Next Steps

1. ✅ Deploy production (main branch) to port 8080
2. ✅ Set up Nginx reverse proxy
3. ✅ Configure SSL with Let's Encrypt
4. ✅ Set up automated backups
5. ✅ Configure monitoring

---

## 📞 Support

If you encounter issues:
1. Check GitHub Actions logs for build errors
2. Check container logs: `docker compose logs`
3. Verify images exist: `https://github.com/amos-sparkco/TaliOnTheWave/pkgs/container/talionthewave%2Fbackend`

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**

*Last updated: 2025-11-02*
