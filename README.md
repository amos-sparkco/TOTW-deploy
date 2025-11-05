# TOTW Deploy

Deployment repository for TaliOnTheWave (TOTW) multi-environment deployment system.

## Overview

This repository contains Docker Compose configurations and deployment scripts for managing TOTW application deployments across multiple environments:
- Production server
- Multiple staging servers (for different developers)

## Prerequisites

- Docker and Docker Compose v2
- GitHub Container Registry access
- GitHub API token (for querying GHCR)
- `jq` for JSON parsing
- `curl` for API calls

## Setup

1. Set your GitHub token:
```bash
export GHCR_TOKEN=your_github_token
```

2. Set your server environment:
```bash
export SERVER=production  # or: amos, dotan, itai, edan, reute
```

3. Configure environment variables:
```bash
cp env.template.generic .env
# Edit .env with your configuration
```

## Usage

### List Available Images

List all images for a specific developer:
```bash
./deploy.sh list amos
```

List images matching a pattern for current SERVER:
```bash
export SERVER=amos
./deploy.sh list feature-secure
```

### Deploy

Deploy with automatic tag generation:
```bash
export SERVER=amos
./deploy.sh deploy feature-secure
# This deploys: amos-feature-secure tag
# Falls back to 'latest' if tag doesn't exist
```

Deploy to production:
```bash
export SERVER=production
./deploy.sh deploy main
# This deploys: latest tag
```

### Manual Deployment

Select different tags for each service interactively:
```bash
./deploy.sh deploy-manual
```

## Image Tagging Convention

Images are tagged following this pattern:

- **Production**: `latest` (from owner=main)
- **Developers**: `{owner}-{branch}` (e.g., `amos-feature-secure`, `dotan-main`)

Images are pulled from GitHub Container Registry:
- `ghcr.io/sparkco-org/totw-backend:{tag}`
- `ghcr.io/sparkco-org/totw-frontend:{tag}`

## Docker Compose Files

- `docker-compose.yml` - Base configuration (uses env variables)
- `docker-compose.dev.yml` - Development overrides
- `docker-compose.staging.yml` - Staging overrides
- `docker-compose.prod.yml` - Production overrides
- `docker-compose.remote.yml` - Remote server configuration

## Deployment Flow

1. Developer pushes code to backend/frontend repos
2. GitHub Actions builds images and pushes to GHCR with tags
3. SSH into deployment server
4. Run `deploy.sh` to pull images and start services
5. Script automatically falls back to 'latest' if specific tag not found

## Environment Variables

The `env.template.generic` file contains placeholders:
- `{{BACKEND_TAG}}` - Replaced by deploy.sh with actual tag
- `{{FRONTEND_TAG}}` - Replaced by deploy.sh with actual tag

The `deploy.sh` script generates `.env` with actual image URLs.

## Documentation

- [CI/CD Setup](CI-CD-SETUP.md)
- [Deployment Guide](DEPLOYMENT.md)
- [Docker Guide](DOCKER.md)
- [Multi-Branch Deployment](MULTI-BRANCH-DEPLOYMENT.md)
- [Quick Start](QUICK-START-DEPLOYMENT.md)
- [Implementation Checklist](IMPLEMENTATION-CHECKLIST.md)
- [Workflow Diagrams](WORKFLOW-DIAGRAMS.md)

## PRD

See [PRD/](PRD/) directory for detailed product requirements and architecture documentation.

## License

Private
