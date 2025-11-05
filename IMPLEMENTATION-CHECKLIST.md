# ✅ Multi-Branch CI/CD Implementation Checklist

Use this checklist to ensure everything is set up correctly.

---

## 📋 Phase 1: Local Setup (Your Machine)

### ✅ Files Created
- [ ] `docker-compose.staging.yml` exists
- [ ] `docker-compose.dev.yml` exists
- [ ] `.github/workflows/docker-build.yml` updated
- [ ] `MULTI-BRANCH-DEPLOYMENT.md` created
- [ ] `QUICK-START-DEPLOYMENT.md` created
- [ ] `scripts/deploy.sh` created
- [ ] `SETUP-COMPLETE-SUMMARY.md` created
- [ ] `WORKFLOW-DIAGRAMS.md` created

### ✅ Git Operations
- [ ] All new files committed to `MyNewCICDBranch`
- [ ] Changes pushed to GitHub: `git push origin MyNewCICDBranch`
- [ ] GitHub repository shows the pushed changes

---

## 📋 Phase 2: GitHub Actions (GitHub Website)

### ✅ Verify Workflow Configuration
- [ ] Go to: https://github.com/amos-sparkco/TaliOnTheWave/actions
- [ ] Workflow "Build and Push Docker Images" exists
- [ ] Can see "Run workflow" button (workflow_dispatch enabled)

### ✅ Trigger Manual Build
- [ ] Click "Build and Push Docker Images" in sidebar
- [ ] Click "Run workflow" button
- [ ] Select branch: `MyNewCICDBranch`
- [ ] Click green "Run workflow" button
- [ ] Workflow starts (shows yellow dot 🟡)

### ✅ Monitor Build Progress
- [ ] Click on the running workflow
- [ ] See "build-and-push" job
- [ ] All steps show green checkmarks ✅:
  - [ ] Checkout repository
  - [ ] Log in to GitHub Container Registry
  - [ ] Extract metadata for Backend
  - [ ] Build and push Backend image (~8-10 min)
  - [ ] Extract metadata for Frontend
  - [ ] Build and push Frontend image (~5-7 min)
  - [ ] Image digest

### ✅ Verify Build Success
- [ ] Workflow shows green checkmark ✅ (not red X ❌)
- [ ] Build time: ~10-15 minutes total
- [ ] No error messages in logs

### ✅ Verify Images in GitHub Packages
- [ ] Go to: https://github.com/orgs/amos-sparkco/packages?repo_name=TaliOnTheWave
- [ ] See package: `talionthewave/backend`
- [ ] See package: `talionthewave/frontend`
- [ ] Click on `backend` package
- [ ] See tag: `mynewcicdbranch` in tags list
- [ ] Click on `frontend` package
- [ ] See tag: `mynewcicdbranch` in tags list

---

## 📋 Phase 3: Server Deployment (Droplet)

### ✅ Prerequisites
- [ ] Have SSH access to droplet: `ssh user@your-droplet-ip`
- [ ] Docker installed: `docker --version`
- [ ] Docker Compose installed: `docker compose version`

### ✅ For Private Repos Only
- [ ] Created GitHub Personal Access Token
- [ ] Token has `read:packages` scope
- [ ] Logged into GHCR: `docker login ghcr.io -u YOUR_USERNAME`

### ✅ Directory Setup
- [ ] Created directory: `mkdir -p ~/talionthewave/development`
- [ ] Changed to directory: `cd ~/talionthewave/development`

### ✅ Download Files
- [ ] Downloaded `docker-compose.dev.yml` to server
- [ ] File exists: `ls -la docker-compose.dev.yml`

### ✅ Environment Configuration
- [ ] Created `.env` file
- [ ] Set `BRANCH_NAME=mynewcicdbranch` in .env
- [ ] Set MongoDB password in .env
- [ ] Set JWT secret in .env
- [ ] Verified .env: `cat .env`

### ✅ Pull Images
- [ ] Run: `docker compose -f docker-compose.dev.yml pull`
- [ ] See "Pulling" messages for each service
- [ ] All images pulled successfully (no errors)
- [ ] Images downloaded: ~500MB - 1GB total

### ✅ Start Services
- [ ] Run: `docker compose -f docker-compose.dev.yml up -d`
- [ ] See "Creating" messages
- [ ] All containers started successfully
- [ ] Run: `docker compose -f docker-compose.dev.yml ps`
- [ ] All containers show status "Up"

### ✅ Verify Containers Running
```bash
docker ps | grep tali
```
- [ ] See: `tali-mongodb-dev` (port 27018)
- [ ] See: `tali-backend-dev` (port 3002)
- [ ] See: `tali-frontend-dev` (port 8082)

### ✅ Check Logs
- [ ] Backend logs: `docker compose -f docker-compose.dev.yml logs backend`
- [ ] No critical errors in backend logs
- [ ] See "Server listening on port 3000" or similar
- [ ] Frontend logs: `docker compose -f docker-compose.dev.yml logs frontend`
- [ ] No critical errors in frontend logs

### ✅ Test Backend API
```bash
curl http://localhost:3002/api/health
# or
curl http://YOUR_SERVER_IP:3002/api/health
```
- [ ] Get response (not connection refused)
- [ ] Response is valid JSON or HTML

### ✅ Test Frontend
- [ ] Open browser: `http://YOUR_SERVER_IP:8082`
- [ ] Frontend loads successfully
- [ ] No console errors (F12 Developer Tools)
- [ ] Can see the app UI

---

## 📋 Phase 4: Testing & Verification

### ✅ Make a Test Change
On your local machine:
- [ ] Edit a file (e.g., add comment in backend/server.js)
- [ ] Commit: `git commit -am "Test change"`
- [ ] Push: `git push origin MyNewCICDBranch`
- [ ] Wait for GitHub Actions to rebuild (~10-15 min)
- [ ] Build completes successfully

### ✅ Update Deployment
On server:
```bash
cd ~/talionthewave/development
docker compose -f docker-compose.dev.yml pull
docker compose -f docker-compose.dev.yml down
docker compose -f docker-compose.dev.yml up -d
```
- [ ] Pull gets new images
- [ ] Containers restart successfully
- [ ] App works with new changes

---

## 📋 Phase 5: Multiple Environment Testing (Optional)

### ✅ Deploy Production (main branch)
- [ ] Create directory: `~/talionthewave/production`
- [ ] Download `docker-compose.remote.yml`
- [ ] Start services on ports 8080, 3000
- [ ] Verify production runs correctly

### ✅ Deploy Staging (develop branch)
- [ ] Create `develop` branch: `git checkout -b develop`
- [ ] Push: `git push origin develop`
- [ ] GitHub Actions builds `:staging` tag
- [ ] Create directory: `~/talionthewave/staging`
- [ ] Download `docker-compose.staging.yml`
- [ ] Start services on ports 8081, 3001
- [ ] Verify staging runs correctly

### ✅ Run All Environments Simultaneously
- [ ] Production running on ports 8080, 3000
- [ ] Staging running on ports 8081, 3001
- [ ] Development running on ports 8082, 3002
- [ ] No port conflicts
- [ ] All environments accessible

---

## 📋 Phase 6: Documentation

### ✅ Team Knowledge
- [ ] Team knows how to trigger GitHub Actions manually
- [ ] Team knows how to deploy to server
- [ ] Team knows which ports are for which environment
- [ ] Team knows how to check logs
- [ ] Team knows how to update deployments

### ✅ Reference Materials
- [ ] `MULTI-BRANCH-DEPLOYMENT.md` - Complete guide
- [ ] `QUICK-START-DEPLOYMENT.md` - Quick reference
- [ ] `SETUP-COMPLETE-SUMMARY.md` - Overview
- [ ] `WORKFLOW-DIAGRAMS.md` - Visual diagrams

---

## 🎯 Success Criteria

You've successfully completed the setup when ALL of these are true:

- ✅ Push to any branch triggers automatic image build
- ✅ Images are tagged correctly based on branch name
- ✅ Can manually trigger builds from GitHub Actions UI
- ✅ Images appear in GitHub Packages
- ✅ Can pull images on server without errors
- ✅ Can run multiple environments simultaneously
- ✅ Each environment isolated with own ports and networks
- ✅ Can update deployments by pulling new images
- ✅ Application accessible and functional

---

## 🆘 Troubleshooting Guide

### ❌ Build Fails on GitHub Actions
**Check:**
1. View workflow logs for error messages
2. Verify Dockerfile syntax
3. Check for missing dependencies
4. Ensure `GITHUB_TOKEN` has permissions

### ❌ Can't Pull Images on Server
**Check:**
1. For private repos: `docker login ghcr.io`
2. Verify image exists in GitHub Packages
3. Check image tag matches branch name (lowercase)
4. Verify network connectivity

### ❌ Containers Won't Start
**Check:**
1. `docker compose logs` for error messages
2. Port conflicts: `sudo lsof -i :8082`
3. .env file has correct BRANCH_NAME
4. Docker has enough resources: `docker system df`

### ❌ Can't Access Application
**Check:**
1. Containers running: `docker ps`
2. Firewall allows ports: `sudo ufw status`
3. Correct IP address being used
4. Browser accessing correct port (8082 for dev)

---

## 📞 Quick Commands Reference

```bash
# Check build status
curl https://api.github.com/repos/amos-sparkco/TaliOnTheWave/actions/runs

# Pull latest images
docker compose -f docker-compose.dev.yml pull

# Restart services
docker compose -f docker-compose.dev.yml restart

# View logs
docker compose -f docker-compose.dev.yml logs -f

# Check container status
docker ps

# Check resources
docker stats

# Clean up
docker image prune -a
```

---

## 🎉 Completion

When all checkboxes are marked ✅, you have successfully:
- ✅ Implemented multi-branch CI/CD
- ✅ Automated Docker image building
- ✅ Set up environment-based deployments
- ✅ Enabled simultaneous environment testing
- ✅ Created comprehensive documentation

**Congratulations! Your TaliOnTheWave project now has professional-grade DevOps! 🏄‍♂️🌊**

---

**Built with ❤️ for the Israeli surfing community**

*Last updated: 2025-11-02*
