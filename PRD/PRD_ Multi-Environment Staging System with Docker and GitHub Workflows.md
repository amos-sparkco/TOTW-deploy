\# PRD: Multi-Environment Staging System with Docker and GitHub Workflows

\#\# 1\. Executive Summary

מערכת לניהול סביבות staging מרובות המאפשרת לכל developer לבנות ולהריץ גרסאות שונות של האפליקציה על סרברי staging ייעודיים, תוך שימוש ב-Docker Compose, GitHub Actions ומנגנון deployment חכם עם fallback ל-latest.

\#\# 2\. System Architecture

\#\#\# 2.1 Environments  
\- \*\*Production Server\*\*: סרבר אחד ייעודי (tag: latest/main)  
\- \*\*Staging Servers\*\*: מספר סרברים גנריים (A, B, C, D)  
  \- כל סרבר מוקצה ל-developer ספציפי  
  \- Developers: dotan, amos, itai, edan, reute  
  \- כל developer יכול להריץ branches שונים על הסרבר שלו

\#\#\# 2.2 Repositories Structure  
\`\`\`  
sparkco-org/  
├── backend/           \# Backend repository  
├── frontend/          \# Frontend repository    
├── other-services/    \# Additional services  
└── deploy/           \# Deployment repository (single, shared)  
\`\`\`

\#\# 3\. Workflow Components

\#\#\# 3.1 Development Flow (Step 1\)  
\`\`\`bash  
\# Developer works on feature branch  
Owner: amos  
Branch: feature/secure

\# Commits to multiple repos:  
backend: feature/secure  
frontend: feature/secure  
\`\`\`

\#\#\# 3.2 Build & Push Flow (Step 2\)

\#\#\#\# GitHub Actions Workflow: \`docker\_build.yml\`

\*\*Trigger\*\*: Manual dispatch with dropdown selection

\*\*Input Parameters\*\*:  
\- \`owner\`: Dropdown selection from predefined list  
\- \`branch\`: Branch name (defaults to current branch)

\*\*Implementation for each repository\*\*:  
\`\`\`yaml  
name: Build and Push Docker Image  
on:  
  workflow\_dispatch:  
    inputs:  
      owner:  
        description: "Select owner"  
        required: true  
        type: choice  
        options:  
          \- main  
          \- develop  
          \- dotan  
          \- amos  
          \- itai  
          \- edan  
          \- reute  
      branch:  
        description: 'Branch name (leave empty for current branch)'  
        required: false  
        type: string

jobs:  
  build:  
    runs-on: ubuntu-latest  
    steps:  
      \- uses: actions/checkout@v3  
        with:  
          ref: ${{ github.event.inputs.branch || github.ref\_name }}  
        
      \- name: Generate tag  
        id: tag  
        run: |  
          BRANCH="${{ github.event.inputs.branch || github.ref\_name }}"  
          BRANCH\_CLEAN=$(echo "${BRANCH}" | sed 's/\\//-/g')  
            
          if \[\[ "${{ github.event.inputs.owner }}" \== "main" \]\]; then  
            echo "tag=latest" \>\> $GITHUB\_OUTPUT  
          else  
            echo "tag=${{ github.event.inputs.owner }}-${BRANCH\_CLEAN}" \>\> $GITHUB\_OUTPUT  
          fi  
        
      \- name: Login to GitHub Container Registry  
        uses: docker/login-action@v2  
        with:  
          registry: ghcr.io  
          username: ${{ github.actor }}  
          password: ${{ secrets.GITHUB\_TOKEN }}  
        
      \- name: Build and push Docker image  
        run: |  
          docker build \-t ghcr.io/sparkco-org/${{ github.event.repository.name }}:${{ steps.tag.outputs.tag }} .  
          docker push ghcr.io/sparkco-org/${{ github.event.repository.name }}:${{ steps.tag.outputs.tag }}  
\`\`\`

\#\#\# 3.3 Deployment Flow (Step 3\)

\#\#\#\# Deploy Repository Structure  
\`\`\`  
deploy/  
├── deploy.sh              \# Main deployment script  
├── docker-compose.yml     \# Static compose file  
├── env.template.generic   \# Template for environment variables  
└── .env                   \# Generated environment file (gitignored)  
\`\`\`

\#\#\#\# Environment Variables System

\*\*env.template.generic\*\*:  
\`\`\`env  
\# Static configurations  
DB\_HOST=localhost  
DB\_PORT=5432  
REDIS\_HOST=localhost

\# Dynamic image tags (will be replaced)  
\# Baseline default: latest  
BACKEND\_IMAGE=ghcr.io/sparkco-org/backend:{{BACKEND\_TAG}}  
FRONTEND\_IMAGE=ghcr.io/sparkco-org/frontend:{{FRONTEND\_TAG}}  
OTHER\_SERVICE\_IMAGE=ghcr.io/sparkco-org/other-service:{{OTHER\_SERVICE\_TAG}}  
\`\`\`

\*\*docker-compose.yml\*\* (Static):  
\`\`\`yaml  
version: '3.8'  
services:  
  backend:  
    image: ${BACKEND\_IMAGE}  
    restart: always  
    env\_file: .env  
    ports:  
      \- "8000:8000"  
      
  frontend:  
    image: ${FRONTEND\_IMAGE}  
    restart: always  
    env\_file: .env  
    ports:  
      \- "3000:3000"  
      
  other-service:  
    image: ${OTHER\_SERVICE\_IMAGE}  
    restart: always  
    env\_file: .env  
\`\`\`

\#\#\#\# Deploy Script (\`deploy.sh\`)

\*\*Core Functionality\*\*:  
1\. List available images from GHCR registry (not local\!)  
2\. Generate .env file with smart fallback to 'latest'  
3\. Execute Docker Compose operations  
4\. Manual selection mode for individual services

\*\*Script Interface\*\*:  
\`\`\`bash  
\# Set server environment variable  
export SERVER=amos  \# or 'production'

\# List all available images for specific developer  
./deploy.sh list amos

\# List images for current SERVER with branch pattern  
./deploy.sh list feature-secure

\# Deploy specific version (auto mode \- all services same tag)  
./deploy.sh deploy feature-secure

\# Deploy with manual selection per service  
./deploy.sh deploy-manual  
\`\`\`

\*\*Script Implementation\*\*:  
\`\`\`bash  
\#\!/bin/bash

SERVER=${SERVER:-production}  
ACTION=$1  
PARAM=$2

\# GitHub Container Registry settings  
GHCR\_TOKEN=${GHCR\_TOKEN:-$GITHUB\_TOKEN}  
REPOS=("backend" "frontend" "other-service")

\# Function to list images from GHCR  
list\_ghcr\_images() {  
    local filter=$1  
    echo "Fetching images from ghcr.io/sparkco-org..."  
      
    for repo in "${REPOS\[@\]}"; do  
        echo ""  
        echo "Repository: $repo"  
        echo "===================="  
          
        \# Use GitHub API to list package versions  
        curl \-s \-H "Authorization: Bearer $GHCR\_TOKEN" \\  
            "https://api.github.com/orgs/sparkco-org/packages/container/$repo/versions" \\  
            | jq \-r '.\[\].metadata.container.tags\[\]' \\  
            | grep \-E "$filter" \\  
            | sort \-V  
    done  
}

\# Function to check if image exists in GHCR  
image\_exists() {  
    local repo=$1  
    local tag=$2  
      
    curl \-s \-H "Authorization: Bearer $GHCR\_TOKEN" \\  
        "https://api.github.com/orgs/sparkco-org/packages/container/$repo/versions" \\  
        | jq \-r '.\[\].metadata.container.tags\[\]' \\  
        | grep \-q "^$tag$"  
      
    return $?  
}

\# Function to generate .env with fallback to latest  
generate\_env() {  
    local base\_tag=$1  
      
    cp env.template.generic .env  
      
    for repo in "${REPOS\[@\]}"; do  
        local repo\_upper=$(echo $repo | tr '\[:lower:\]' '\[:upper:\]' | tr '-' '\_')  
        local tag=$base\_tag  
          
        \# Check if specific tag exists, fallback to latest if not  
        if \! image\_exists "$repo" "$tag"; then  
            echo "Warning: Tag '$tag' not found for $repo, using 'latest'"  
            tag="latest"  
        fi  
          
        sed \-i "s/{{${repo\_upper}\_TAG}}/$tag/g" .env  
        echo "$repo: using tag '$tag'"  
    done  
}

\# Main script logic  
case $ACTION in  
    "list")  
        if \[\[ "$PARAM" \=\~ ^(dotan|amos|itai|edan|reute)$ \]\]; then  
            \# List images for specific developer  
            echo "Images for developer: $PARAM"  
            list\_ghcr\_images "^$PARAM-"  
        elif \[ \-n "$PARAM" \]; then  
            \# List images matching pattern for current SERVER  
            if \[ "$SERVER" \== "production" \]; then  
                list\_ghcr\_images "^latest$|^main$"  
            else  
                list\_ghcr\_images "$SERVER-$PARAM"  
            fi  
        else  
            \# List all images for current SERVER  
            if \[ "$SERVER" \== "production" \]; then  
                list\_ghcr\_images "^latest$|^main$"  
            else  
                list\_ghcr\_images "^$SERVER-"  
            fi  
        fi  
        ;;  
      
    "deploy")  
        if \[ \-z "$PARAM" \]; then  
            echo "Error: Branch/tag required for deploy"  
            exit 1  
        fi  
          
        \# Generate tag  
        if \[ "$SERVER" \== "production" \]; then  
            TAG="latest"  
        else  
            TAG="$SERVER-$PARAM"  
        fi  
          
        echo "Deploying with base tag: $TAG"  
        generate\_env "$TAG"  
          
        \# Docker Compose operations  
        echo "Stopping current services..."  
        docker compose down  
          
        echo "Pulling new images..."  
        docker compose pull  
          
        echo "Starting services..."  
        docker compose up \-d  
          
        echo "Deployment complete\!"  
        docker compose ps  
        ;;  
      
    "deploy-manual")  
        echo "Manual deployment mode \- select tag for each service"  
          
        cp env.template.generic .env  
          
        for repo in "${REPOS\[@\]}"; do  
            echo ""  
            echo "Available tags for $repo:"  
              
            if \[ "$SERVER" \== "production" \]; then  
                filter="^latest$|^main$"  
            else  
                filter="^$SERVER-"  
            fi  
              
            \# Show available tags  
            tags=$(curl \-s \-H "Authorization: Bearer $GHCR\_TOKEN" \\  
                "https://api.github.com/orgs/sparkco-org/packages/container/$repo/versions" \\  
                | jq \-r '.\[\].metadata.container.tags\[\]' \\  
                | grep \-E "$filter" \\  
                | sort \-V)  
              
            echo "$tags" | nl  
            echo "0) Use 'latest' (baseline)"  
              
            read \-p "Select tag number for $repo (0 for latest): " selection  
              
            if \[ "$selection" \-eq 0 \]; then  
                selected\_tag="latest"  
            else  
                selected\_tag=$(echo "$tags" | sed \-n "${selection}p")  
            fi  
              
            if \[ \-z "$selected\_tag" \]; then  
                echo "Invalid selection, using 'latest'"  
                selected\_tag="latest"  
            fi  
              
            repo\_upper=$(echo $repo | tr '\[:lower:\]' '\[:upper:\]' | tr '-' '\_')  
            sed \-i "s/{{${repo\_upper}\_TAG}}/$selected\_tag/g" .env  
            echo "→ $repo will use: $selected\_tag"  
        done  
          
        echo ""  
        echo "Configuration complete. Starting deployment..."  
          
        \# Docker Compose operations  
        docker compose down  
        docker compose pull  
        docker compose up \-d  
          
        echo "Manual deployment complete\!"  
        docker compose ps  
        ;;  
      
    \*)  
        echo "Usage:"  
        echo "  ./deploy.sh list \[dev-name|branch-pattern\]  \# List available images"  
        echo "  ./deploy.sh deploy \<branch\>                  \# Deploy with auto-tag"  
        echo "  ./deploy.sh deploy-manual                    \# Deploy with manual selection"  
        echo ""  
        echo "Environment: SERVER=$SERVER"  
        ;;  
esac  
\`\`\`

\#\# 4\. User Journey Examples

\#\#\# Example 1: Developer Amos deploys feature/secure  
\`\`\`bash  
\# Step 1: Code and commit  
git checkout \-b feature/secure  
git commit \-m "Add secure feature"  
git push

\# Step 2: Build images (GitHub UI)  
\# Go to Actions → docker\_build.yml → Run workflow  
\# Select from dropdown: owner=amos  
\# Input: branch=feature/secure (or leave empty for current)  
\# Creates: amos-feature-secure tag

\# Step 3: Deploy to staging server  
ssh staging-server-a  
cd /opt/deploy  
export SERVER=amos  
./deploy.sh list amos                \# See all my images from GHCR  
./deploy.sh deploy feature-secure    \# Deploy (with auto-fallback to latest if needed)  
\`\`\`

\#\#\# Example 2: Production deployment  
\`\`\`bash  
ssh production-server  
cd /opt/deploy  
export SERVER=production  
./deploy.sh deploy main  \# Uses 'latest' tag  
\`\`\`

\#\#\# Example 3: Manual selection deployment  
\`\`\`bash  
ssh staging-server-b  
cd /opt/deploy  
export SERVER=dotan  
./deploy.sh deploy-manual  
\# Select:  
\#   backend: dotan-feature-auth  
\#   frontend: latest (baseline)  
\#   other-service: dotan-feature-auth  
\`\`\`

\#\# 5\. Technical Requirements

\#\#\# 5.1 Prerequisites  
\- Docker and Docker Compose v2 installed on all servers  
\- GitHub Container Registry access configured  
\- GitHub API token for querying GHCR  
\- Linux servers (Ubuntu/Debian preferred)  
\- jq installed for JSON parsing  
\- curl for API calls

\#\#\# 5.2 Security  
\- Use GitHub secrets for registry authentication  
\- Secure GHCR\_TOKEN environment variable  
\- Implement proper RBAC for GitHub Actions  
\- Secure SSH access to servers

\#\#\# 5.3 Baseline Strategy  
\- \*\*Default fallback\*\*: Always 'latest' tag when specific tag not found  
\- \*\*Production baseline\*\*: Always uses 'latest' or 'main' tags  
\- \*\*Staging baseline\*\*: Developer-specific tags with 'latest' fallback

\#\# 6\. Success Criteria

1\. \*\*Simplicity\*\*: Minimal manual steps required  
2\. \*\*Isolation\*\*: Each developer has independent staging environment  
3\. \*\*Consistency\*\*: Same deployment process for all environments  
4\. \*\*Maintainability\*\*: Deploy repo rarely needs updates  
5\. \*\*Visibility\*\*: Clear view of available versions from GHCR  
6\. \*\*Resilience\*\*: Automatic fallback to 'latest' when tags missing  
7\. \*\*Flexibility\*\*: Manual selection mode for complex deployments

\#\# 7\. Implementation Phases

\#\#\# Phase 1: Basic Setup (Week 1\)  
\- Setup GitHub Actions workflows with dropdown  
\- Create deploy repository structure  
\- Implement GHCR querying functionality  
\- Test with single service and fallback mechanism

\#\#\# Phase 2: Multi-Service & Manual Mode (Week 2\)  
\- Extend to all repositories  
\- Implement deploy-manual selection mode  
\- Refine listing functionality with developer filter  
\- Add proper error handling and fallbacks

\#\#\# Phase 3: Production Ready (Week 3\)  
\- Add comprehensive logging  
\- Implement rollback capability  
\- Documentation and training  
\- Setup monitoring and alerts

\#\# 8\. Future Enhancements

\- Web UI for deployment management  
\- Automated rollback on health check failure  
\- Slack/Discord notifications for deployments  
\- Deployment history tracking  
\- Blue-green deployment support  
\- Automated tag cleanup for old images  
\- Integration with CI/CD pipeline for automatic staging deployments  
