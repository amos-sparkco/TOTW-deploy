#!/bin/bash

# TOTW Deployment Script
# Manages multi-environment deployments with smart fallback to 'latest'

SERVER=${SERVER:-production}
ACTION=$1
PARAM=$2

# GitHub Container Registry settings
GHCR_TOKEN=${GHCR_TOKEN:-$GITHUB_TOKEN}
REPOS=("totw-backend" "totw-frontend")
GHCR_ORG=${GHCR_ORG:-"sparkco-org"}

# Function to list images from GHCR
list_ghcr_images() {
    local filter=$1
    echo "Fetching images from ghcr.io/$GHCR_ORG..."

    for repo in "${REPOS[@]}"; do
        echo ""
        echo "Repository: $repo"
        echo "===================="

        # Use GitHub API to list package versions
        curl -s -H "Authorization: Bearer $GHCR_TOKEN" \
            "https://api.github.com/orgs/$GHCR_ORG/packages/container/$repo/versions" \
            | jq -r '.[].metadata.container.tags[]' \
            | grep -E "$filter" \
            | sort -V
    done
}

# Function to check if image exists in GHCR
image_exists() {
    local repo=$1
    local tag=$2

    curl -s -H "Authorization: Bearer $GHCR_TOKEN" \
        "https://api.github.com/orgs/$GHCR_ORG/packages/container/$repo/versions" \
        | jq -r '.[].metadata.container.tags[]' \
        | grep -q "^$tag$"

    return $?
}

# Function to generate .env with fallback to latest
generate_env() {
    local base_tag=$1

    cp env.template.generic .env

    for repo in "${REPOS[@]}"; do
        local repo_upper=$(echo $repo | tr '[:lower:]' '[:upper:]' | tr '-' '_')
        local tag=$base_tag

        # Check if specific tag exists, fallback to latest if not
        if ! image_exists "$repo" "$tag"; then
            echo "Warning: Tag '$tag' not found for $repo, using 'latest'"
            tag="latest"
        fi

        sed -i "s/{{${repo_upper}_TAG}}/$tag/g" .env
        echo "$repo: using tag '$tag'"
    done
}

# Main script logic
case $ACTION in
    "list")
        if [[ "$PARAM" =~ ^(dotan|amos|itai|edan|reute)$ ]]; then
            # List images for specific developer
            echo "Images for developer: $PARAM"
            list_ghcr_images "^$PARAM-"
        elif [ -n "$PARAM" ]; then
            # List images matching pattern for current SERVER
            if [ "$SERVER" == "production" ]; then
                list_ghcr_images "^latest$|^main$"
            else
                list_ghcr_images "$SERVER-$PARAM"
            fi
        else
            # List all images for current SERVER
            if [ "$SERVER" == "production" ]; then
                list_ghcr_images "^latest$|^main$"
            else
                list_ghcr_images "^$SERVER-"
            fi
        fi
        ;;

    "deploy")
        if [ -z "$PARAM" ]; then
            echo "Error: Branch/tag required for deploy"
            exit 1
        fi

        # Generate tag
        if [ "$SERVER" == "production" ]; then
            TAG="latest"
        else
            TAG="$SERVER-$PARAM"
        fi

        echo "Deploying with base tag: $TAG"
        generate_env "$TAG"

        # Docker Compose operations
        echo "Stopping current services..."
        docker compose down

        echo "Pulling new images..."
        docker compose pull

        echo "Starting services..."
        docker compose up -d

        echo "Deployment complete!"
        docker compose ps
        ;;

    "deploy-manual")
        echo "Manual deployment mode - select tag for each service"

        cp env.template.generic .env

        for repo in "${REPOS[@]}"; do
            echo ""
            echo "Available tags for $repo:"

            if [ "$SERVER" == "production" ]; then
                filter="^latest$|^main$"
            else
                filter="^$SERVER-"
            fi

            # Show available tags
            tags=$(curl -s -H "Authorization: Bearer $GHCR_TOKEN" \
                "https://api.github.com/orgs/$GHCR_ORG/packages/container/$repo/versions" \
                | jq -r '.[].metadata.container.tags[]' \
                | grep -E "$filter" \
                | sort -V)

            echo "$tags" | nl
            echo "0) Use 'latest' (baseline)"

            read -p "Select tag number for $repo (0 for latest): " selection

            if [ "$selection" -eq 0 ]; then
                selected_tag="latest"
            else
                selected_tag=$(echo "$tags" | sed -n "${selection}p")
            fi

            if [ -z "$selected_tag" ]; then
                echo "Invalid selection, using 'latest'"
                selected_tag="latest"
            fi

            repo_upper=$(echo $repo | tr '[:lower:]' '[:upper:]' | tr '-' '_')
            sed -i "s/{{${repo_upper}_TAG}}/$selected_tag/g" .env
            echo "→ $repo will use: $selected_tag"
        done

        echo ""
        echo "Configuration complete. Starting deployment..."

        # Docker Compose operations
        docker compose down
        docker compose pull
        docker compose up -d

        echo "Manual deployment complete!"
        docker compose ps
        ;;

    *)
        echo "TOTW Deployment Script"
        echo "====================="
        echo ""
        echo "Usage:"
        echo "  ./deploy.sh list [dev-name|branch-pattern]  # List available images"
        echo "  ./deploy.sh deploy <branch>                  # Deploy with auto-tag"
        echo "  ./deploy.sh deploy-manual                    # Deploy with manual selection"
        echo ""
        echo "Environment: SERVER=$SERVER"
        echo ""
        echo "Examples:"
        echo "  export SERVER=amos"
        echo "  ./deploy.sh list amos              # List all images for developer amos"
        echo "  ./deploy.sh deploy feature-secure  # Deploy amos-feature-secure"
        echo "  ./deploy.sh deploy-manual          # Manual selection mode"
        ;;
esac
