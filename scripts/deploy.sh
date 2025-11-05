#!/bin/bash

# TaliOnTheWave - Multi-Environment Deployment Script
# This script helps deploy different branches to your droplet server

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
REPO_OWNER="amos-sparkco"
REPO_NAME="TaliOnTheWave"
REGISTRY="ghcr.io"

# Functions
print_header() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  TaliOnTheWave - Multi-Environment Deployment${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Display menu
show_menu() {
    echo ""
    echo "Select deployment environment:"
    echo "1) Production (main branch - :latest)"
    echo "2) Staging (develop branch - :staging)"
    echo "3) Development (feature branch - specify branch name)"
    echo "4) Update existing deployment"
    echo "5) Stop deployment"
    echo "6) View logs"
    echo "7) Check status"
    echo "8) Exit"
    echo ""
}

# Deploy production
deploy_production() {
    print_info "Deploying Production environment (main branch)..."
    
    cd ~/talionthewave/production 2>/dev/null || {
        mkdir -p ~/talionthewave/production
        cd ~/talionthewave/production
    }
    
    # Download docker-compose if not exists
    if [ ! -f "docker-compose.remote.yml" ]; then
        print_info "Downloading docker-compose.remote.yml..."
        wget -q https://raw.githubusercontent.com/$REPO_OWNER/$REPO_NAME/main/docker-compose.remote.yml
    fi
    
    # Pull latest images
    print_info "Pulling latest production images..."
    docker compose -f docker-compose.remote.yml pull
    
    # Start services
    print_info "Starting production services..."
    docker compose -f docker-compose.remote.yml up -d
    
    print_success "Production deployed successfully!"
    echo ""
    print_info "Frontend: http://$(hostname -I | awk '{print $1}'):8080"
    print_info "Backend:  http://$(hostname -I | awk '{print $1}'):3000"
}

# Deploy staging
deploy_staging() {
    print_info "Deploying Staging environment (develop branch)..."
    
    cd ~/talionthewave/staging 2>/dev/null || {
        mkdir -p ~/talionthewave/staging
        cd ~/talionthewave/staging
    }
    
    # Download docker-compose if not exists
    if [ ! -f "docker-compose.staging.yml" ]; then
        print_info "Downloading docker-compose.staging.yml..."
        wget -q https://raw.githubusercontent.com/$REPO_OWNER/$REPO_NAME/main/docker-compose.staging.yml
    fi
    
    # Pull staging images
    print_info "Pulling staging images..."
    docker compose -f docker-compose.staging.yml pull
    
    # Start services
    print_info "Starting staging services..."
    docker compose -f docker-compose.staging.yml up -d
    
    print_success "Staging deployed successfully!"
    echo ""
    print_info "Frontend: http://$(hostname -I | awk '{print $1}'):8081"
    print_info "Backend:  http://$(hostname -I | awk '{print $1}'):3001"
}

# Deploy development (feature branch)
deploy_development() {
    echo ""
    echo -n "Enter branch name (e.g., mynewcicdbranch): "
    read BRANCH_NAME
    
    if [ -z "$BRANCH_NAME" ]; then
        print_error "Branch name cannot be empty!"
        return 1
    fi
    
    # Convert to lowercase and sanitize
    BRANCH_NAME=$(echo "$BRANCH_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')
    
    print_info "Deploying Development environment (branch: $BRANCH_NAME)..."
    
    cd ~/talionthewave/development 2>/dev/null || {
        mkdir -p ~/talionthewave/development
        cd ~/talionthewave/development
    }
    
    # Download docker-compose if not exists
    if [ ! -f "docker-compose.dev.yml" ]; then
        print_info "Downloading docker-compose.dev.yml..."
        wget -q https://raw.githubusercontent.com/$REPO_OWNER/$REPO_NAME/main/docker-compose.dev.yml
    fi
    
    # Create/update .env file with branch name
    cat > .env << EOF
BRANCH_NAME=$BRANCH_NAME
MONGODB_PASSWORD=dev-password-123
JWT_SECRET=dev-jwt-secret-not-for-prod
EOF
    
    print_info "Using branch tag: :$BRANCH_NAME"
    
    # Pull branch-specific images
    print_info "Pulling development images..."
    docker compose -f docker-compose.dev.yml pull
    
    # Start services
    print_info "Starting development services..."
    docker compose -f docker-compose.dev.yml up -d
    
    print_success "Development deployed successfully!"
    echo ""
    print_info "Frontend: http://$(hostname -I | awk '{print $1}'):8082"
    print_info "Backend:  http://$(hostname -I | awk '{print $1}'):3002"
}

# Update deployment
update_deployment() {
    echo ""
    echo "Select environment to update:"
    echo "1) Production"
    echo "2) Staging"
    echo "3) Development"
    echo -n "Choice: "
    read choice
    
    case $choice in
        1)
            print_info "Updating Production..."
            cd ~/talionthewave/production
            docker compose -f docker-compose.remote.yml pull
            docker compose -f docker-compose.remote.yml down
            docker compose -f docker-compose.remote.yml up -d
            print_success "Production updated!"
            ;;
        2)
            print_info "Updating Staging..."
            cd ~/talionthewave/staging
            docker compose -f docker-compose.staging.yml pull
            docker compose -f docker-compose.staging.yml down
            docker compose -f docker-compose.staging.yml up -d
            print_success "Staging updated!"
            ;;
        3)
            print_info "Updating Development..."
            cd ~/talionthewave/development
            docker compose -f docker-compose.dev.yml pull
            docker compose -f docker-compose.dev.yml down
            docker compose -f docker-compose.dev.yml up -d
            print_success "Development updated!"
            ;;
        *)
            print_error "Invalid choice!"
            ;;
    esac
}

# Stop deployment
stop_deployment() {
    echo ""
    echo "Select environment to stop:"
    echo "1) Production"
    echo "2) Staging"
    echo "3) Development"
    echo "4) All"
    echo -n "Choice: "
    read choice
    
    case $choice in
        1)
            cd ~/talionthewave/production
            docker compose -f docker-compose.remote.yml down
            print_success "Production stopped!"
            ;;
        2)
            cd ~/talionthewave/staging
            docker compose -f docker-compose.staging.yml down
            print_success "Staging stopped!"
            ;;
        3)
            cd ~/talionthewave/development
            docker compose -f docker-compose.dev.yml down
            print_success "Development stopped!"
            ;;
        4)
            cd ~/talionthewave/production 2>/dev/null && docker compose -f docker-compose.remote.yml down
            cd ~/talionthewave/staging 2>/dev/null && docker compose -f docker-compose.staging.yml down
            cd ~/talionthewave/development 2>/dev/null && docker compose -f docker-compose.dev.yml down
            print_success "All environments stopped!"
            ;;
        *)
            print_error "Invalid choice!"
            ;;
    esac
}

# View logs
view_logs() {
    echo ""
    echo "Select environment to view logs:"
    echo "1) Production"
    echo "2) Staging"
    echo "3) Development"
    echo -n "Choice: "
    read choice
    
    case $choice in
        1)
            cd ~/talionthewave/production
            docker compose -f docker-compose.remote.yml logs -f
            ;;
        2)
            cd ~/talionthewave/staging
            docker compose -f docker-compose.staging.yml logs -f
            ;;
        3)
            cd ~/talionthewave/development
            docker compose -f docker-compose.dev.yml logs -f
            ;;
        *)
            print_error "Invalid choice!"
            ;;
    esac
}

# Check status
check_status() {
    echo ""
    print_info "Checking all environments..."
    echo ""
    
    echo -e "${YELLOW}Production:${NC}"
    cd ~/talionthewave/production 2>/dev/null && docker compose -f docker-compose.remote.yml ps || echo "  Not deployed"
    
    echo ""
    echo -e "${YELLOW}Staging:${NC}"
    cd ~/talionthewave/staging 2>/dev/null && docker compose -f docker-compose.staging.yml ps || echo "  Not deployed"
    
    echo ""
    echo -e "${YELLOW}Development:${NC}"
    cd ~/talionthewave/development 2>/dev/null && docker compose -f docker-compose.dev.yml ps || echo "  Not deployed"
    
    echo ""
    print_info "Total running containers:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep tali || echo "  No TaliOnTheWave containers running"
}

# Main loop
main() {
    print_header
    
    while true; do
        show_menu
        echo -n "Enter choice [1-8]: "
        read choice
        
        case $choice in
            1)
                deploy_production
                ;;
            2)
                deploy_staging
                ;;
            3)
                deploy_development
                ;;
            4)
                update_deployment
                ;;
            5)
                stop_deployment
                ;;
            6)
                view_logs
                ;;
            7)
                check_status
                ;;
            8)
                print_success "Goodbye! 🏄‍♂️🌊"
                exit 0
                ;;
            *)
                print_error "Invalid choice! Please select 1-8."
                ;;
        esac
        
        echo ""
        echo -n "Press Enter to continue..."
        read
    done
}

# Run main function
main
