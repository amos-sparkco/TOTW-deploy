# 🚀 CI/CD Setup Guide - GitHub Actions + Docker

This guide explains how to use GitHub Actions to automatically build Docker images and deploy from GitHub Container Registry.

## 📋 Overview

**What we've set up:**
1. **GitHub Actions Workflow** - Automatically builds Docker images on every push to `main`
2. **GitHub Container Registry** - Stores your Docker images (free for public repos)
3. **Two docker-compose files**:
   - `docker-compose.yml` - Local development (builds from code)
   - `docker-compose.remote.yml` - Uses remote images from GitHub

---

## 🔧 Setup Steps

### Step 1: Push Code to GitHub

First, make sure your code is on GitHub:

```bash
# Initialize git (if not already done)
git init

# Add all files
git add .

# Commit
git commit -m "Add Docker and CI/CD setup"

# Add your GitHub repo as remote (replace with your repo URL)
git remote add origin https://github.com/YOUR_USERNAME/TaliOnTheWave.git

# Push to GitHub
git push -u origin main
```

### Step 2: Enable GitHub Container Registry

GitHub Container Registry (GHCR) is automatically available for your repository. No setup needed!

### Step 3: Make Repository Public (or configure permissions)

**Option A: Public Repository (recommended for learning)**
- Go to your repo settings on GitHub
- Scroll to "Danger Zone"
- Make repository public (images will be free)

**Option B: Private Repository**
- Images are private by default
- You'll need to authenticate to pull them

### Step 4: First Build

Once you push to GitHub:

1. Go to your repository on GitHub
2. Click **"Actions"** tab
3. You'll see the workflow running: "Build and Push Docker Images"
4. Wait for it to complete (5-10 minutes first time)

### Step 5: View Your Images

After the workflow completes:

1. Go to your GitHub profile or organization page
2. Click **"Packages"** tab
3. You'll see:
   - `talionthewave/backend`
   - `talionthewave/frontend`

---

## 🐳 Using Remote Images Locally

### Setup .env for remote images

Create `.env.remote` file:

```bash
GITHUB_REPO=YOUR_USERNAME/talionthewave
```

**Replace `YOUR_USERNAME` with your actual GitHub username!**

Example:
```bash
GITHUB_REPO=amosk/talionthewave
```

### Pull and Run Remote Images

```bash
# Set the GitHub repo variable
set GITHUB_REPO=YOUR_USERNAME/talionthewave

# Pull the latest images from GitHub
docker pull ghcr.io/YOUR_USERNAME/talionthewave/backend:latest
docker pull ghcr.io/YOUR_USERNAME/talionthewave/frontend:latest

# Run using remote images
docker compose -f docker-compose.remote.yml up
```

### Quick Commands

```bash
# Local development (builds from code)
docker compose up --build

# Using remote GitHub images
set GITHUB_REPO=YOUR_USERNAME/talionthewave
docker compose -f docker-compose.remote.yml up
```

---

## 🔐 Authentication (for Private Repos)

If your repository is private, you need to authenticate:

### Login to GitHub Container Registry

```bash
# Create a Personal Access Token (PAT) on GitHub
# 1. Go to GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
# 2. Generate new token with 'read:packages' scope
# 3. Copy the token

# Login to GHCR
echo YOUR_TOKEN | docker login ghcr.io -u YOUR_USERNAME --password-stdin
```

After login, you can pull private images.

---

## 📦 How It Works

### GitHub Actions Workflow

**File:** `.github/workflows/docker-build.yml`

**Triggers:**
- Push to `main` branch
- Pull requests to `main`
- Manual trigger from GitHub Actions UI

**What it does:**
1. Checks out your code
2. Logs into GitHub Container Registry
3. Builds backend Docker image
4. Builds frontend Docker image
5. Pushes both images to `ghcr.io/YOUR_USERNAME/talionthewave/`

**Image tags created:**
- `latest` - Always the latest from main branch
- `main-{sha}` - Tagged with git commit SHA
- `main` - Branch name tag

### Image Naming Convention

Your images are stored at:
```
ghcr.io/YOUR_USERNAME/talionthewave/backend:latest
ghcr.io/YOUR_USERNAME/talionthewave/frontend:latest
```

---

## 🔄 Development Workflow

### Local Development
```bash
# Edit your code
# Test locally
docker compose up --build

# Commit and push to GitHub
git add .
git commit -m "Your changes"
git push
```

### Automatic Build on GitHub
- GitHub Actions automatically builds new images
- Images are tagged with `latest`
- Available in ~5-10 minutes

### Deploy Using Remote Images
```bash
# On any machine, pull and run the latest version
set GITHUB_REPO=YOUR_USERNAME/talionthewave
docker compose -f docker-compose.remote.yml up
```

---

## 📊 Monitoring Builds

### View Build Status

**On GitHub:**
1. Go to your repository
2. Click **"Actions"** tab
3. See all workflow runs

**Badge in README:**

Add to your README.md:
```markdown
![Docker Build](https://github.com/YOUR_USERNAME/TaliOnTheWave/actions/workflows/docker-build.yml/badge.svg)
```

### Build Logs

Click on any workflow run to see:
- Build logs for each step
- Any errors or warnings
- Build duration
- Image digests

---

## 🎯 Deployment Scenarios

### Scenario 1: Development Team

```bash
# Developer 1: Makes changes locally
docker compose up --build  # Local build
git push  # Triggers CI/CD

# Developer 2: Gets latest version
set GITHUB_REPO=YOUR_USERNAME/talionthewave
docker compose -f docker-compose.remote.yml pull
docker compose -f docker-compose.remote.yml up
```

### Scenario 2: Production Server

```bash
# On production server (no code needed, just docker-compose.remote.yml)
set GITHUB_REPO=YOUR_USERNAME/talionthewave
docker compose -f docker-compose.remote.yml up -d

# Update to latest version
docker compose -f docker-compose.remote.yml pull
docker compose -f docker-compose.remote.yml up -d
```

### Scenario 3: Cloud Platform (AWS/GCP/Azure)

Point your cloud service to:
```
ghcr.io/YOUR_USERNAME/talionthewave/backend:latest
ghcr.io/YOUR_USERNAME/talionthewave/frontend:latest
```

---

## 🛠️ Customization

### Build on Different Branches

Edit `.github/workflows/docker-build.yml`:

```yaml
on:
  push:
    branches:
      - main
      - develop  # Add more branches
      - staging
```

### Add Environment-Specific Tags

Add to workflow:
```yaml
- name: Tag as production
  if: github.ref == 'refs/heads/main'
  run: |
    docker tag ghcr.io/${{ github.repository }}/backend:latest \
               ghcr.io/${{ github.repository }}/backend:production
```

### Build Only on Tag

```yaml
on:
  push:
    tags:
      - 'v*'  # Only build on version tags like v1.0.0
```

---

## 🔍 Troubleshooting

### Build Fails on GitHub

**Check the logs:**
1. Go to Actions tab
2. Click the failed workflow
3. Review error messages

**Common issues:**
- Dockerfile syntax errors
- Missing dependencies
- Build context problems

### Can't Pull Images

**Error: "unauthorized" or "not found"**

```bash
# Make sure you're using the correct username
echo $GITHUB_REPO

# For private repos, login first
docker login ghcr.io -u YOUR_USERNAME

# Check image exists on GitHub Packages page
```

### Images Not Updating

```bash
# Force pull latest version
docker compose -f docker-compose.remote.yml pull --no-cache

# Remove old containers
docker compose -f docker-compose.remote.yml down

# Start fresh
docker compose -f docker-compose.remote.yml up
```

---

## 📈 Best Practices

### 1. Version Your Images

Use git tags for versioning:
```bash
git tag v1.0.0
git push origin v1.0.0
```

Update workflow to build on tags.

### 2. Multi-Environment Setup

Create separate compose files:
- `docker-compose.yml` - Local development
- `docker-compose.staging.yml` - Staging environment
- `docker-compose.prod.yml` - Production

### 3. Security

- ✅ Use `GITHUB_TOKEN` (automatic, no setup needed)
- ✅ Never commit secrets to git
- ✅ Use GitHub Secrets for sensitive env vars
- ✅ Scan images for vulnerabilities
- ✅ Keep base images updated

### 4. Optimize Build Speed

```dockerfile
# Use layer caching effectively
COPY package*.json ./
RUN npm ci
COPY . .  # This layer changes most often, put it last
```

---

## 💰 Cost

**GitHub Container Registry:**
- ✅ **Free** for public repositories
- ✅ **Free** 500MB storage for private repos
- ✅ **Free** 1GB data transfer/month

**GitHub Actions:**
- ✅ **Free** unlimited minutes for public repos
- ✅ **Free** 2,000 minutes/month for private repos

---

## 📚 Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [GitHub Container Registry Guide](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Docker Build Best Practices](https://docs.docker.com/develop/dev-best-practices/)

---

## 🎓 Next Steps

1. ✅ Push code to GitHub
2. ✅ Watch first automated build
3. ✅ Pull and test remote images
4. ✅ Set up production deployment
5. ✅ Add automated testing to CI/CD
6. ✅ Configure environment-specific deployments

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**

*Last updated: 2025-10-20*
