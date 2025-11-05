# 🎨 Multi-Branch CI/CD - Visual Workflow

## 🔄 Complete Workflow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          LOCAL DEVELOPMENT                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  Developer Machine                                                          │
│  ├─ Edit Code                                                               │
│  ├─ Test Locally: docker compose up --build                                │
│  └─ Commit & Push                                                           │
│     ├─ git commit -m "changes"                                              │
│     └─ git push origin <branch-name>                                        │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                          GITHUB REPOSITORY                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  Branches:                                                                  │
│  ├─ main (production)                                                       │
│  ├─ develop (staging)                                                       │
│  ├─ MyNewCICDBranch (development)                                           │
│  └─ feature/* (development)                                                 │
│                                                                             │
│                      Push to ANY branch triggers ↓                          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                          GITHUB ACTIONS                                     │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  Workflow: Build and Push Docker Images                                    │
│                                                                             │
│  Steps:                                                                     │
│  1. ✓ Checkout code                                                         │
│  2. ✓ Login to ghcr.io                                                      │
│  3. ✓ Build backend image (~8 min)                                          │
│  4. ✓ Build frontend image (~5 min)                                         │
│  5. ✓ Tag images based on branch:                                           │
│     ├─ main       → :latest, :main                                          │
│     ├─ develop    → :staging, :develop                                      │
│     └─ others     → :branch-name                                            │
│  6. ✓ Push to GitHub Container Registry                                     │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                   GITHUB CONTAINER REGISTRY (ghcr.io)                       │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  Images: ghcr.io/amos-sparkco/talionthewave/                                │
│                                                                             │
│  backend:                              frontend:                            │
│  ├─ :latest ──────────┐                ├─ :latest ──────────┐              │
│  ├─ :main             │                ├─ :main             │              │
│  ├─ :staging ────────┐│                ├─ :staging ────────┐│              │
│  ├─ :develop         ││                ├─ :develop         ││              │
│  ├─ :mynewcicdbranch ││                ├─ :mynewcicdbranch ││              │
│  └─ :feature-xyz     ││                └─ :feature-xyz     ││              │
│                       ││                                    ││              │
└───────────────────────┼┼────────────────────────────────────┼┼──────────────┘
                        ││                                    ││
                        ↓↓                                    ↓↓
┌─────────────────────────────────────────────────────────────────────────────┐
│                          DROPLET SERVER                                     │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────┐       │
│  │  PRODUCTION Environment (main branch)                           │       │
│  │  docker-compose.remote.yml                                      │       │
│  ├─────────────────────────────────────────────────────────────────┤       │
│  │  Frontend :latest    → Port 8080                                │       │
│  │  Backend :latest     → Port 3000                                │       │
│  │  MongoDB             → Port 27017                               │       │
│  └─────────────────────────────────────────────────────────────────┘       │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────┐       │
│  │  STAGING Environment (develop branch)                           │       │
│  │  docker-compose.staging.yml                                     │       │
│  ├─────────────────────────────────────────────────────────────────┤       │
│  │  Frontend :staging   → Port 8081                                │       │
│  │  Backend :staging    → Port 3001                                │       │
│  │  MongoDB             → Port 27017 (shared)                      │       │
│  └─────────────────────────────────────────────────────────────────┘       │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────┐       │
│  │  DEVELOPMENT Environment (feature branches)                     │       │
│  │  docker-compose.dev.yml                                         │       │
│  ├─────────────────────────────────────────────────────────────────┤       │
│  │  Frontend :mynewcicdbranch  → Port 8082                         │       │
│  │  Backend :mynewcicdbranch   → Port 3002                         │       │
│  │  MongoDB                    → Port 27018                        │       │
│  └─────────────────────────────────────────────────────────────────┘       │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 🔀 Branch Strategy Workflow

```
┌──────────────────────────────────────────────────────────────────────┐
│                          GIT BRANCHES                                │
└──────────────────────────────────────────────────────────────────────┘

main (Production)
  │
  │   ← Merge when stable
  │
develop (Staging)
  │
  │   ← Merge features here first
  │
  ├── MyNewCICDBranch (Dev/Testing)
  │
  ├── feature/beach-alerts
  │
  └── feature/user-profiles


┌──────────────────────────────────────────────────────────────────────┐
│                     DEPLOYMENT FLOW                                  │
└──────────────────────────────────────────────────────────────────────┘

1. Feature Development:
   feature/xxx → :feature-xxx tag → Deploy to Dev (port 8082)
                                     Test & Review

2. Staging Testing:
   feature/xxx → develop → :staging tag → Deploy to Staging (port 8081)
                                          QA & Testing

3. Production Release:
   develop → main → :latest tag → Deploy to Production (port 8080)
                                   Live for Users
```

---

## 🎯 Image Tagging Logic

```
┌────────────────────────────────────────────────────────────────┐
│  Branch Name           Docker Image Tags                       │
├────────────────────────────────────────────────────────────────┤
│  main                  :latest, :main                          │
│  develop               :staging, :develop                      │
│  MyNewCICDBranch       :mynewcicdbranch                        │
│  feature/beach-alerts  :feature-beach-alerts                   │
│  bugfix/auth-issue     :bugfix-auth-issue                      │
└────────────────────────────────────────────────────────────────┘

Tag Naming Rules:
- Convert to lowercase
- Replace special chars with hyphens
- Remove spaces
```

---

## 🚀 Deployment Process

```
┌──────────────────────────────────────────────────────────────────────┐
│  Step 1: Push Code                                                   │
├──────────────────────────────────────────────────────────────────────┤
│  $ git push origin MyNewCICDBranch                                   │
└──────────────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────────────┐
│  Step 2: GitHub Actions Builds (10-15 minutes)                       │
├──────────────────────────────────────────────────────────────────────┤
│  ✓ Building backend image...                                         │
│  ✓ Building frontend image...                                        │
│  ✓ Pushing to ghcr.io...                                             │
└──────────────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────────────┐
│  Step 3: Images Available in GitHub Packages                         │
├──────────────────────────────────────────────────────────────────────┤
│  ghcr.io/amos-sparkco/talionthewave/backend:mynewcicdbranch          │
│  ghcr.io/amos-sparkco/talionthewave/frontend:mynewcicdbranch         │
└──────────────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────────────┐
│  Step 4: Deploy to Server                                            │
├──────────────────────────────────────────────────────────────────────┤
│  SSH to server:                                                      │
│  $ cd ~/talionthewave/development                                    │
│  $ echo "BRANCH_NAME=mynewcicdbranch" > .env                         │
│  $ docker compose -f docker-compose.dev.yml pull                     │
│  $ docker compose -f docker-compose.dev.yml up -d                    │
└──────────────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────────────┐
│  Step 5: Application Running!                                        │
├──────────────────────────────────────────────────────────────────────┤
│  Frontend: http://your-server-ip:8082                                │
│  Backend:  http://your-server-ip:3002                                │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Update Cycle

```
┌─────────────────────────────────────────────────────────────────┐
│  Code Changes Made Locally                                      │
└─────────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────────┐
│  Git Push → GitHub Actions → New Images Built                  │
└─────────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────────┐
│  On Server: Pull New Images                                     │
│  $ docker compose pull                                          │
└─────────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────────┐
│  Restart Services                                               │
│  $ docker compose down                                          │
│  $ docker compose up -d                                         │
└─────────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────────┐
│  New Version Running! ✓                                         │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🎨 Network Architecture on Server

```
┌───────────────────────────────────────────────────────────────────┐
│                        Droplet Server                             │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │  Production Network (tali-network)                         │  │
│  │  ┌──────────┐    ┌──────────┐    ┌──────────┐            │  │
│  │  │ Frontend │◄───┤ Backend  │◄───┤ MongoDB  │            │  │
│  │  │  :8080   │    │  :3000   │    │ :27017   │            │  │
│  │  └──────────┘    └──────────┘    └──────────┘            │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │  Staging Network (tali-network-staging)                    │  │
│  │  ┌──────────┐    ┌──────────┐    ┌──────────┐            │  │
│  │  │ Frontend │◄───┤ Backend  │◄───┤ MongoDB  │            │  │
│  │  │  :8081   │    │  :3001   │    │ :27017   │            │  │
│  │  └──────────┘    └──────────┘    └──────────┘            │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │  Development Network (tali-network-dev)                    │  │
│  │  ┌──────────┐    ┌──────────┐    ┌──────────┐            │  │
│  │  │ Frontend │◄───┤ Backend  │◄───┤ MongoDB  │            │  │
│  │  │  :8082   │    │  :3002   │    │ :27018   │            │  │
│  │  └──────────┘    └──────────┘    └──────────┘            │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                   │
│  Each network is isolated - services can't communicate           │
│  across environments                                              │
└───────────────────────────────────────────────────────────────────┘
```

---

## 📊 File Structure on Server

```
~/talionthewave/
├── production/
│   ├── docker-compose.remote.yml
│   └── .env
│
├── staging/
│   ├── docker-compose.staging.yml
│   └── .env
│
└── development/
    ├── docker-compose.dev.yml
    └── .env
```

---

**Built with ❤️ for the Israeli surfing community 🏄‍♂️🌊**
