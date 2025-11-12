#!/bin/bash

# Script to build and push Docker images to Amazon ECR
# Usage: ./push-images.sh [environment]

set -e

# Configuration
ENVIRONMENT="${1:-production}"
AWS_REGION="${AWS_REGION:-us-east-1}"
PROJECT_NAME="python-internship"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}" >&2
}

info() {
    echo -e "${BLUE}[INFO] $1${NC}"
}

warning() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

# Get AWS account ID
get_aws_account_id() {
    aws sts get-caller-identity --query Account --output text
}

# Login to ECR
ecr_login() {
    log "Logging into Amazon ECR..."
    aws ecr get-login-password --region "${AWS_REGION}" | \
        docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
}

# Build and push single application
build_and_push_app() {
    local app_name="$1"
    local app_dir="$2"
    local image_tag="${3:-latest}"
    
    info "Building and pushing ${app_name}..."
    
    if [ ! -d "${app_dir}" ]; then
        error "Application directory not found: ${app_dir}"
        return 1
    fi
    
    if [ ! -f "${app_dir}/Dockerfile" ]; then
        error "Dockerfile not found in ${app_dir}"
        return 1
    fi
    
    # Build Docker image
    info "Building Docker image for ${app_name}..."
    docker build -t "${app_name}:${image_tag}" "${app_dir}"
    
    # Tag for ECR
    local ecr_uri="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${app_name}"
    docker tag "${app_name}:${image_tag}" "${ecr_uri}:${image_tag}"
    docker tag "${app_name}:${image_tag}" "${ecr_uri}:latest"
    
    # Push to ECR
    info "Pushing ${app_name} to ECR..."
    docker push "${ecr_uri}:${image_tag}"
    docker push "${ecr_uri}:latest"
    
    # Get image digest
    local digest=$(docker inspect "${ecr_uri}:${image_tag}" --format='{{index .RepoDigests 0}}' 2>/dev/null || echo "")
    if [ -n "${digest}" ]; then
        info "Image pushed successfully: ${digest}"
    fi
    
    log "✓ Successfully built and pushed ${app_name}"
}

# Create Dockerfiles if they don't exist
create_dockerfiles() {
    log "Checking and creating Dockerfiles if needed..."
    
    # Django Blog Dockerfile
    local django_blog_dir="../week1_django_blog_api"
    if [ -d "${django_blog_dir}" ] && [ ! -f "${django_blog_dir}/Dockerfile" ]; then
        info "Creating Dockerfile for Django Blog API..."
        cat > "${django_blog_dir}/Dockerfile" << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project
COPY . .

# Collect static files
RUN python manage.py collectstatic --noinput

# Create non-root user
RUN useradd --create-home --shell /bin/bash app && chown -R app:app /app
USER app

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD python manage.py check || exit 1

EXPOSE 8000

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "blog_project.wsgi:application"]
EOF
    fi
    
    # Django E-commerce Dockerfile
    local django_ecommerce_dir="../week2_django_ecommerce_api"
    if [ -d "${django_ecommerce_dir}" ] && [ ! -f "${django_ecommerce_dir}/Dockerfile" ]; then
        info "Creating Dockerfile for Django E-commerce API..."
        cat > "${django_ecommerce_dir}/Dockerfile" << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project
COPY . .

# Collect static files
RUN python manage.py collectstatic --noinput

# Create non-root user
RUN useradd --create-home --shell /bin/bash app && chown -R app:app /app
USER app

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD python manage.py check || exit 1

EXPOSE 8000

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "ecommerce_project.wsgi:application"]
EOF
    fi
    
    # FastAPI Movie Dockerfile
    local fastapi_movie_dir="../week3_fastapi_movie_app"
    if [ -d "${fastapi_movie_dir}" ] && [ ! -f "${fastapi_movie_dir}/Dockerfile" ]; then
        info "Creating Dockerfile for FastAPI Movie App..."
        cat > "${fastapi_movie_dir}/Dockerfile" << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project
COPY . .

# Create non-root user
RUN useradd --create-home --shell /bin/bash app && chown -R app:app /app
USER app

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "2"]
EOF
    fi
    
    # FastAPI Chat Dockerfile
    local fastapi_chat_dir="../week4_fastapi_realtime_chat"
    if [ -d "${fastapi_chat_dir}" ] && [ ! -f "${fastapi_chat_dir}/Dockerfile" ]; then
        info "Creating Dockerfile for FastAPI Chat App..."
        cat > "${fastapi_chat_dir}/Dockerfile" << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project
COPY . .

# Create non-root user
RUN useradd --create-home --shell /bin/bash app && chown -R app:app /app
USER app

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "2"]
EOF
    fi
}

# Main function
main() {
    log "Starting Docker image build and push process..."
    
    # Get AWS account ID
    AWS_ACCOUNT_ID=$(get_aws_account_id)
    if [ -z "${AWS_ACCOUNT_ID}" ]; then
        error "Could not retrieve AWS account ID. Check your AWS credentials."
        exit 1
    fi
    
    info "AWS Account ID: ${AWS_ACCOUNT_ID}"
    info "AWS Region: ${AWS_REGION}"
    info "Environment: ${ENVIRONMENT}"
    
    # Check prerequisites
    if ! command -v docker &> /dev/null; then
        error "Docker is not installed or not in PATH"
        exit 1
    fi
    
    if ! command -v aws &> /dev/null; then
        error "AWS CLI is not installed or not in PATH"
        exit 1
    fi
    
    # Create Dockerfiles if needed
    create_dockerfiles
    
    # Login to ECR
    ecr_login
    
    # Application configurations
    declare -A APPLICATIONS
    APPLICATIONS["django-blog"]="../week1_django_blog_api"
    APPLICATIONS["django-ecommerce"]="../week2_django_ecommerce_api"
    APPLICATIONS["fastapi-movie"]="../week3_fastapi_movie_app"
    APPLICATIONS["fastapi-chat"]="../week4_fastapi_realtime_chat"
    
    # Build and push all applications
    local failed_apps=()
    for app_name in "${!APPLICATIONS[@]}"; do
        app_dir="${APPLICATIONS[$app_name]}"
        
        if build_and_push_app "${app_name}" "${app_dir}" "latest"; then
            info "✓ ${app_name} completed successfully"
        else
            error "✗ ${app_name} failed"
            failed_apps+=("${app_name}")
        fi
        echo ""
    done
    
    # Summary
    log "Build and push process completed"
    
    if [ ${#failed_apps[@]} -eq 0 ]; then
        log "✓ All applications built and pushed successfully!"
    else
        error "✗ Failed applications: ${failed_apps[*]}"
        exit 1
    fi
    
    # Display ECR URIs
    echo ""
    echo "======================================"
    echo "ECR REPOSITORY URIS"
    echo "======================================"
    for app_name in "${!APPLICATIONS[@]}"; do
        echo "${app_name}: ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${app_name}:latest"
    done
    echo "======================================"
}

# Show usage
usage() {
    echo "Usage: $0 [ENVIRONMENT]"
    echo ""
    echo "Build and push Docker images to Amazon ECR"
    echo ""
    echo "ENVIRONMENT: dev, staging, or production (default: production)"
    echo ""
    echo "Environment Variables:"
    echo "  AWS_REGION: AWS region (default: us-east-1)"
    echo ""
    echo "Examples:"
    echo "  $0                    # Push to production"
    echo "  $0 staging           # Push to staging"
    echo "  AWS_REGION=us-west-2 $0  # Push to different region"
}

# Check for help flag
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
    exit 0
fi

# Validate environment
if [ -n "$1" ] && [[ ! "$1" =~ ^(dev|staging|production)$ ]]; then
    error "Invalid environment: $1"
    usage
    exit 1
fi

# Run main function
main "$@"