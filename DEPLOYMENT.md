# 🚀 Deployment Guide - TaliOnTheWave

A comprehensive guide to deploy your TaliOnTheWave application to an internet server.

## 📋 Application Overview

Your app consists of:
- **Backend**: Node.js/Express API (default port 3000)
- **Frontend**: Vue.js 2 SPA
- **Database**: MongoDB (with Mongoose)
- **External Services**: Twilio (SMS notifications), External wave API

---

## Option 1: Platform-as-a-Service (PaaS) - Easiest ⭐

**Recommended for beginners** - No server management required

### 🎯 Render.com (Free tier available)

#### Backend Deployment

1. **Create account** at [render.com](https://render.com)
2. Click **"New +"** → **"Web Service"**
3. Connect your GitHub repository
4. Configure:
   - **Build Command**: `cd backend && npm install`
   - **Start Command**: `cd backend && npm start`
   - **Environment**: Node
5. **Add Environment Variables**:
   ```
   NODE_ENV=production
   PORT=3000
   MONGODB_URI=<your-mongodb-atlas-uri>
   JWT_SECRET=<your-secret>
   TWILIO_ACCOUNT_SID=<your-twilio-sid>
   TWILIO_AUTH_TOKEN=<your-twilio-token>
   TWILIO_PHONE_NUMBER=<your-twilio-number>
   ```
6. Click **"Create Web Service"**
7. Note the backend URL (e.g., `https://tali-backend.onrender.com`)

**Free Tier**: 750 hours/month, sleeps after 15 min inactivity

#### Frontend Deployment

1. Click **"New +"** → **"Static Site"**
2. Connect the same GitHub repository
3. Configure:
   - **Build Command**: `cd frontend && npm install && npm run build`
   - **Publish Directory**: `frontend/dist`
4. **Environment Variables**:
   ```
   VUE_APP_API_URL=https://tali-backend.onrender.com
   ```
5. Click **"Create Static Site"**

#### Database Setup - MongoDB Atlas

1. Create free account at [mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas)
2. Create a **free cluster** (M0 Sandbox)
3. Create a database user
4. Whitelist IP: `0.0.0.0/0` (allow all - for Render servers)
5. Get connection string and use as `MONGODB_URI`

---

### 🎯 Alternative: Vercel (Frontend) + Railway (Backend)

#### Vercel for Frontend (Free, Fast)

1. Create account at [vercel.com](https://vercel.com)
2. Install Vercel CLI: `npm install -g vercel`
3. In your frontend directory:
   ```bash
   cd frontend
   vercel
   ```
4. Follow prompts and deploy
5. Add environment variable in Vercel dashboard:
   ```
   VUE_APP_API_URL=<your-backend-url>
   ```

#### Railway for Backend (Free $5/month credit)

1. Create account at [railway.app](https://railway.app)
2. Click **"New Project"** → **"Deploy from GitHub repo"**
3. Select your repository
4. Configure:
   - **Root Directory**: `backend`
   - **Start Command**: `npm start`
5. Add environment variables (same as Render)
6. Deploy automatically on git push

---

## Option 2: Traditional VPS (More Control) 🖥️

**Good for**: Learning, full control, custom configurations

### Recommended Providers:
- **DigitalOcean** ($6/month Droplet)
- **Linode** ($5/month Nanode)
- **Vultr** ($6/month)
- **AWS EC2** (t2.micro free tier for 1 year)
- **Azure VM** (B1s free tier)

### Step 1: Server Setup (Ubuntu 22.04)

```bash
# SSH into your server
ssh root@your-server-ip

# Update system
sudo apt update && sudo apt upgrade -y

# Install Node.js 18+
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install Git
sudo apt install git -y

# Install Nginx (reverse proxy & web server)
sudo apt install nginx -y

# Install PM2 (process manager for Node.js)
sudo npm install -g pm2

# Optional: Install MongoDB locally (or use MongoDB Atlas)
# See: https://www.mongodb.com/docs/manual/tutorial/install-mongodb-on-ubuntu/
```

### Step 2: Deploy Application

```bash
# Create app directory
sudo mkdir -p /var/www
cd /var/www

# Clone your repository
sudo git clone https://github.com/yourusername/TaliOnTheWave.git
cd TaliOnTheWave

# Set permissions
sudo chown -R $USER:$USER /var/www/TaliOnTheWave

# Install all dependencies
npm run install:all

# Build frontend
cd frontend
npm run build
cd ..

# Setup backend environment variables
cd backend
nano .env
```

**Backend `.env` file**:
```env
NODE_ENV=production
PORT=3000
MONGODB_URI=mongodb://localhost:27017/tali-on-the-wave
# Or use MongoDB Atlas URI

JWT_SECRET=your-super-secret-jwt-key-change-this
TWILIO_ACCOUNT_SID=your-twilio-sid
TWILIO_AUTH_TOKEN=your-twilio-token
TWILIO_PHONE_NUMBER=your-twilio-number
```

Save and exit (Ctrl+X, Y, Enter)

### Step 3: Start Backend with PM2

```bash
# In the backend directory
cd /var/www/TaliOnTheWave/backend

# Start the application
pm2 start server.js --name tali-backend

# Configure PM2 to start on system reboot
pm2 startup
# Run the command it outputs (will configure systemd)

# Save PM2 process list
pm2 save

# Useful PM2 commands:
# pm2 list          - Show all processes
# pm2 logs          - Show logs
# pm2 restart all   - Restart all apps
# pm2 stop all      - Stop all apps
# pm2 delete all    - Delete all apps
```

### Step 4: Configure Nginx

```bash
# Remove default Nginx config
sudo rm /etc/nginx/sites-enabled/default

# Create new config file
sudo nano /etc/nginx/sites-available/tali-on-the-wave
```

**Nginx Configuration**:
```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    # Or use your server IP: 123.45.67.89

    # Increase max body size for file uploads (if needed)
    client_max_body_size 10M;

    # Frontend - serve built Vue app
    location / {
        root /var/www/TaliOnTheWave/frontend/dist;
        try_files $uri $uri/ /index.html;

        # Cache static assets
        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }

    # Backend API proxy
    location /api {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Backend health check endpoint
    location /ping {
        proxy_pass http://localhost:3000/ping;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }

    # Additional backend routes (add as needed)
    location ~ ^/(waves|beaches|forecast|notifications|cache) {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

Save and exit (Ctrl+X, Y, Enter)

```bash
# Enable the site
sudo ln -s /etc/nginx/sites-available/tali-on-the-wave /etc/nginx/sites-enabled/

# Test Nginx configuration
sudo nginx -t

# If test passes, restart Nginx
sudo systemctl restart nginx

# Enable Nginx to start on boot
sudo systemctl enable nginx
```

### Step 5: Setup SSL Certificate (HTTPS) with Let's Encrypt

```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx -y

# Obtain and install certificate
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Follow the prompts
# Certbot will automatically modify your Nginx config

# Test auto-renewal
sudo certbot renew --dry-run

# Certificates auto-renew every 90 days
```

### Step 6: Configure Firewall

```bash
# Allow SSH, HTTP, and HTTPS
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw enable

# Check status
sudo ufw status
```

### Step 7: Update and Redeploy

```bash
# SSH into server
ssh user@your-server-ip

# Navigate to project
cd /var/www/TaliOnTheWave

# Pull latest changes
git pull origin main

# Update backend
cd backend
npm install
pm2 restart tali-backend

# Update frontend
cd ../frontend
npm install
npm run build

# That's it! Nginx serves the updated dist folder
```

---

## Option 3: Docker + Cloud (Professional) 🐳

**Good for**: Production environments, scaling, microservices

### Create Dockerfile for Backend

Create `backend/Dockerfile`:
```dockerfile
FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy application files
COPY . .

# Expose port
EXPOSE 3000

# Start application
CMD ["node", "server.js"]
```

### Create Dockerfile for Frontend

Create `frontend/Dockerfile`:
```dockerfile
# Build stage
FROM node:18-alpine as build-stage

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# Production stage
FROM nginx:alpine as production-stage

COPY --from=build-stage /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### Create docker-compose.yml

Create `docker-compose.yml` in project root:
```yaml
version: '3.8'

services:
  backend:
    build: ./backend
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - MONGODB_URI=${MONGODB_URI}
      - JWT_SECRET=${JWT_SECRET}
      - TWILIO_ACCOUNT_SID=${TWILIO_ACCOUNT_SID}
      - TWILIO_AUTH_TOKEN=${TWILIO_AUTH_TOKEN}
      - TWILIO_PHONE_NUMBER=${TWILIO_PHONE_NUMBER}
    depends_on:
      - mongodb
    restart: unless-stopped

  frontend:
    build: ./frontend
    ports:
      - "80:80"
    depends_on:
      - backend
    restart: unless-stopped

  mongodb:
    image: mongo:7
    ports:
      - "27017:27017"
    volumes:
      - mongodb_data:/data/db
    restart: unless-stopped

volumes:
  mongodb_data:
```

### Deploy to Cloud Platforms

#### AWS ECS (Elastic Container Service)
```bash
# Install AWS CLI and configure
aws configure

# Push images to ECR and create ECS service
# See: https://docs.aws.amazon.com/AmazonECS/latest/developerguide/
```

#### Google Cloud Run
```bash
# Install gcloud CLI
gcloud auth login

# Build and deploy
gcloud builds submit --tag gcr.io/PROJECT-ID/tali-backend ./backend
gcloud run deploy --image gcr.io/PROJECT-ID/tali-backend --platform managed
```

#### Azure Container Apps
```bash
# Install Azure CLI
az login

# Create container apps
az containerapp up --name tali-backend --source ./backend
```

---

## 📝 Pre-Deployment Checklist

### 1. Environment Variables

Create `.env.example` in backend:
```env
# Server
NODE_ENV=production
PORT=3000

# Database
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/database

# Authentication
JWT_SECRET=your-super-secret-key-minimum-32-characters

# Twilio SMS
TWILIO_ACCOUNT_SID=your-account-sid
TWILIO_AUTH_TOKEN=your-auth-token
TWILIO_PHONE_NUMBER=+1234567890

# Wave API (if using external API)
WAVE_API_KEY=your-api-key
WAVE_API_URL=https://api.example.com
```

### 2. Update Frontend API Configuration

Update `frontend/src/config.js` or similar:
```javascript
const API_BASE_URL = process.env.VUE_APP_API_URL ||
  (process.env.NODE_ENV === 'production'
    ? 'https://your-backend-url.com'
    : 'http://localhost:3000');

export default {
  apiUrl: API_BASE_URL
};
```

### 3. Configure CORS in Backend

Update `backend/server.js`:
```javascript
const cors = require('cors');

const corsOptions = {
  origin: process.env.NODE_ENV === 'production'
    ? ['https://your-frontend-domain.com', 'https://www.your-frontend-domain.com']
    : '*',
  credentials: true
};

app.use(cors(corsOptions));
```

### 4. Add Production Build Script

Update root `package.json`:
```json
{
  "scripts": {
    "install:all": "npm run install:backend && npm run install:frontend",
    "build": "cd frontend && npm run build",
    "build:production": "cd frontend && NODE_ENV=production npm run build",
    "deploy": "npm run install:all && npm run build:production"
  }
}
```

### 5. Security Best Practices

- ✅ Use environment variables for all secrets
- ✅ Enable HTTPS/SSL certificates
- ✅ Set up proper CORS configuration
- ✅ Use helmet.js for security headers (already installed)
- ✅ Keep dependencies updated: `npm audit fix`
- ✅ Add rate limiting for API endpoints
- ✅ Validate and sanitize user inputs
- ✅ Use MongoDB Atlas with IP whitelist
- ✅ Set secure JWT expiration times

### 6. MongoDB Atlas Setup

1. Go to [mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas)
2. Create free M0 cluster
3. Create database user (username + password)
4. Network Access → Add IP: `0.0.0.0/0` (or specific IPs)
5. Get connection string:
   ```
   mongodb+srv://username:password@cluster.mongodb.net/tali-on-the-wave?retryWrites=true&w=majority
   ```

---

## 🔄 CI/CD - Automatic Deployments

### GitHub Actions (Free)

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy to Production

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v3

    - name: Deploy to Render
      run: |
        curl -X POST ${{ secrets.RENDER_DEPLOY_HOOK }}
```

Add `RENDER_DEPLOY_HOOK` secret in GitHub repo settings.

---

## 🧪 Testing Before Deployment

```bash
# Test backend
cd backend
npm test

# Test frontend
cd frontend
npm run test

# Build test
npm run build

# Check for vulnerabilities
npm audit
```

---

## 📊 Monitoring & Logging

### Free Monitoring Tools:
- **Uptime monitoring**: UptimeRobot.com
- **Error tracking**: Sentry.io (free tier)
- **Analytics**: Google Analytics
- **Server monitoring**: Netdata (self-hosted)

### PM2 Monitoring:
```bash
# View logs
pm2 logs tali-backend

# Monitor resources
pm2 monit

# Web-based monitoring
pm2 plus
```

---

## 🆘 Troubleshooting

### Backend won't start
```bash
# Check logs
pm2 logs tali-backend

# Check if port is in use
sudo lsof -i :3000

# Check environment variables
pm2 env tali-backend
```

### Frontend shows 404
```bash
# Check Nginx logs
sudo tail -f /var/nginx/error.log

# Verify dist folder exists
ls -la /var/www/TaliOnTheWave/frontend/dist

# Test Nginx config
sudo nginx -t
```

### Database connection fails
- Check MongoDB Atlas IP whitelist
- Verify connection string in `.env`
- Test connection: `mongosh "your-connection-string"`

### SSL certificate issues
```bash
# Renew certificate manually
sudo certbot renew

# Check certificate status
sudo certbot certificates
```

---

## 💰 Cost Estimates

### Free Tier Options:
- **Render**: Free (with limitations)
- **Vercel**: Free (hobby projects)
- **MongoDB Atlas**: Free M0 cluster
- **Total**: $0/month

### Budget VPS Option:
- **DigitalOcean Droplet**: $6/month
- **Domain**: $10-15/year
- **MongoDB Atlas**: Free
- **Total**: ~$7/month

### Professional Setup:
- **AWS EC2 t3.small**: ~$15/month
- **MongoDB Atlas M10**: ~$57/month
- **CloudFront CDN**: ~$1-5/month
- **Route 53**: ~$1/month
- **Total**: ~$75-80/month

---

## 🎓 Additional Resources

- [Node.js Production Best Practices](https://nodejs.org/en/docs/guides/nodejs-docker-webapp/)
- [Vue.js Deployment](https://vuejs.org/guide/best-practices/production-deployment.html)
- [PM2 Documentation](https://pm2.keymetrics.io/docs/usage/quick-start/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [MongoDB Atlas Documentation](https://www.mongodb.com/docs/atlas/)
- [Let's Encrypt](https://letsencrypt.org/getting-started/)

---

## 📞 Need Help?

If you encounter issues:
1. Check application logs
2. Review error messages
3. Search for specific errors on Stack Overflow
4. Check official documentation
5. Ask in relevant Discord/Slack communities

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**

*Last updated: 2025-10-19*
