#!/bin/bash

# Google Cloud Deployment Manager - Automated Deployment Script
# This script automates the deployment of the secure web application stack

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment name
DEPLOYMENT_NAME="dm-demo"

# Functions
print_header() {
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check if gcloud is installed
    if ! command -v gcloud &> /dev/null; then
        print_error "gcloud CLI is not installed. Please install it first."
        exit 1
    fi
    print_success "gcloud CLI is installed"
    
    # Check if authenticated
    if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" &> /dev/null; then
        print_error "Not authenticated with gcloud. Run: gcloud auth login"
        exit 1
    fi
    print_success "gcloud is authenticated"
    
    # Get current project
    PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
    if [ -z "$PROJECT_ID" ]; then
        print_error "No GCP project set. Run: gcloud config set project PROJECT_ID"
        exit 1
    fi
    print_success "Using project: $PROJECT_ID"
}

# Enable required APIs
enable_apis() {
    print_header "Enabling Required APIs"
    
    print_info "Enabling Deployment Manager API..."
    gcloud services enable deploymentmanager.googleapis.com --quiet
    
    print_info "Enabling Compute Engine API..."
    gcloud services enable compute.googleapis.com --quiet
    
    print_success "All required APIs are enabled"
}

# Check if deployment exists
deployment_exists() {
    gcloud deployment-manager deployments describe "$DEPLOYMENT_NAME" &>/dev/null
    return $?
}

# Create deployment
create_deployment() {
    print_header "Creating Deployment: $DEPLOYMENT_NAME"
    
    if deployment_exists; then
        print_error "Deployment '$DEPLOYMENT_NAME' already exists!"
        echo ""
        read -p "Do you want to UPDATE it instead? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            update_deployment
            return
        else
            print_info "Deployment cancelled."
            exit 0
        fi
    fi
    
    print_info "Creating deployment with config.yaml..."
    gcloud deployment-manager deployments create "$DEPLOYMENT_NAME" \
        --config=config.yaml \
        --automatic-rollback-on-error
    
    print_success "Deployment created successfully!"
}

# Update deployment
update_deployment() {
    print_header "Updating Deployment: $DEPLOYMENT_NAME"
    
    if ! deployment_exists; then
        print_error "Deployment '$DEPLOYMENT_NAME' does not exist. Creating new deployment..."
        create_deployment
        return
    fi
    
    print_info "Updating deployment with config.yaml..."
    gcloud deployment-manager deployments update "$DEPLOYMENT_NAME" \
        --config=config.yaml \
        --delete-policy=DELETE
    
    print_success "Deployment updated successfully!"
}

# Delete deployment
delete_deployment() {
    print_header "Deleting Deployment: $DEPLOYMENT_NAME"
    
    if ! deployment_exists; then
        print_error "Deployment '$DEPLOYMENT_NAME' does not exist."
        exit 1
    fi
    
    echo -e "${RED}WARNING: This will delete all resources created by this deployment!${NC}"
    read -p "Are you sure you want to delete '$DEPLOYMENT_NAME'? (yes/no): " -r
    echo
    if [[ $REPLY == "yes" ]]; then
        print_info "Deleting deployment..."
        gcloud deployment-manager deployments delete "$DEPLOYMENT_NAME" --quiet
        print_success "Deployment deleted successfully!"
    else
        print_info "Deletion cancelled."
    fi
}

# Show deployment info
show_info() {
    print_header "Deployment Information"
    
    if ! deployment_exists; then
        print_error "Deployment '$DEPLOYMENT_NAME' does not exist."
        exit 1
    fi
    
    # Get VM external IP
    echo ""
    print_info "Fetching VM external IP..."
    EXTERNAL_IP=$(gcloud compute instances describe app-web-1 \
        --zone=us-central1-a \
        --format="get(networkInterfaces[0].accessConfigs[0].natIP)" 2>/dev/null || echo "N/A")
    
    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo -e "${GREEN}  Deployment Details${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo -e "  Deployment Name: ${BLUE}$DEPLOYMENT_NAME${NC}"
    echo -e "  VM Name:         ${BLUE}app-web-1${NC}"
    echo -e "  External IP:     ${BLUE}$EXTERNAL_IP${NC}"
    echo -e "  Web Access:      ${BLUE}http://$EXTERNAL_IP${NC}"
    echo -e "  SSH Command:     ${BLUE}gcloud compute ssh app-web-1 --zone=us-central1-a${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo ""
    
    # Show deployment status
    print_info "Deployment Status:"
    gcloud deployment-manager deployments describe "$DEPLOYMENT_NAME" \
        --format="table(name,deployment.operation.status,deployment.update.manifest)"
    
    echo ""
    print_info "Resources:"
    gcloud deployment-manager resources list --deployment="$DEPLOYMENT_NAME" \
        --format="table(name,type,deployment.operation.status)"
}

# Main menu
show_menu() {
    echo ""
    print_header "Google Cloud Deployment Manager"
    echo ""
    echo "1) Create new deployment"
    echo "2) Update existing deployment"
    echo "3) Show deployment info"
    echo "4) Delete deployment"
    echo "5) Exit"
    echo ""
    read -p "Select an option (1-5): " choice
    
    case $choice in
        1)
            check_prerequisites
            enable_apis
            create_deployment
            show_info
            ;;
        2)
            check_prerequisites
            update_deployment
            show_info
            ;;
        3)
            check_prerequisites
            show_info
            ;;
        4)
            check_prerequisites
            delete_deployment
            ;;
        5)
            print_info "Exiting..."
            exit 0
            ;;
        *)
            print_error "Invalid option"
            show_menu
            ;;
    esac
}

# Parse command line arguments
if [ $# -eq 0 ]; then
    # No arguments, show menu
    show_menu
else
    case "$1" in
        create)
            check_prerequisites
            enable_apis
            create_deployment
            show_info
            ;;
        update)
            check_prerequisites
            update_deployment
            show_info
            ;;
        delete)
            check_prerequisites
            delete_deployment
            ;;
        info)
            check_prerequisites
            show_info
            ;;
        *)
            echo "Usage: $0 {create|update|delete|info}"
            echo ""
            echo "Commands:"
            echo "  create  - Create a new deployment"
            echo "  update  - Update existing deployment"
            echo "  delete  - Delete the deployment"
            echo "  info    - Show deployment information"
            echo ""
            echo "Or run without arguments for interactive menu"
            exit 1
            ;;
    esac
fi

