#!/bin/bash

# Main deployment script for Python Internship Cloud Infrastructure
# This script orchestrates the complete deployment process

set -e  # Exit on any error

# Configuration
PROJECT_NAME="python-internship"
ENVIRONMENT="${1:-production}"
AWS_REGION="${AWS_REGION:-us-east-1}"
TERRAFORM_DIR="./terraform"
DOCKER_COMPOSE_DIR="../"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}" >&2
}

warning() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

info() {
    echo -e "${BLUE}[INFO] $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        error "Terraform is not installed. Please install it first."
        exit 1
    fi
    
    # Check if Docker is installed
    if ! command -v docker &> /dev/null; then
        error "Docker is not installed. Please install it first."
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        error "AWS credentials not configured or invalid."
        exit 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &> /dev/null; then
        warning "jq is not installed. Some features may not work properly."
    fi
    
    log "Prerequisites check completed successfully"
}

# Setup AWS resources
setup_aws_resources() {
    log "Setting up AWS resources..."
    
    # Create S3 bucket for Terraform state (if it doesn't exist)
    BUCKET_NAME="${PROJECT_NAME}-${ENVIRONMENT}-terraform-state"
    if ! aws s3 ls "s3://${BUCKET_NAME}" 2>/dev/null; then
        info "Creating S3 bucket for Terraform state: ${BUCKET_NAME}"
        aws s3 mb "s3://${BUCKET_NAME}" --region "${AWS_REGION}"
        
        # Enable versioning
        aws s3api put-bucket-versioning \
            --bucket "${BUCKET_NAME}" \
            --versioning-configuration Status=Enabled
        
        # Enable encryption
        aws s3api put-bucket-encryption \
            --bucket "${BUCKET_NAME}" \
            --server-side-encryption-configuration '{
                "Rules": [
                    {
                        "ApplyServerSideEncryptionByDefault": {
                            "SSEAlgorithm": "AES256"
                        }
                    }
                ]
            }'
    fi
    
    # Create DynamoDB table for Terraform locks (if it doesn't exist)
    TABLE_NAME="${PROJECT_NAME}-${ENVIRONMENT}-terraform-locks"
    if ! aws dynamodb describe-table --table-name "${TABLE_NAME}" --region "${AWS_REGION}" 2>/dev/null; then
        info "Creating DynamoDB table for Terraform locks: ${TABLE_NAME}"
        aws dynamodb create-table \
            --table-name "${TABLE_NAME}" \
            --attribute-definitions \
                AttributeName=LockID,AttributeType=S \
            --key-schema \
                AttributeName=LockID,KeyType=HASH \
            --provisioned-throughput \
                ReadCapacityUnits=5,WriteCapacityUnits=5 \
            --region "${AWS_REGION}"
        
        # Wait for table to be active
        aws dynamodb wait table-exists --table-name "${TABLE_NAME}" --region "${AWS_REGION}"
    fi
    
    log "AWS resources setup completed"
}

# Create ECR repositories
create_ecr_repositories() {
    log "Creating ECR repositories..."
    
    APPLICATIONS=("django-blog" "django-ecommerce" "fastapi-movie" "fastapi-chat")
    
    for app in "${APPLICATIONS[@]}"; do
        info "Creating ECR repository for ${app}..."
        
        # Check if repository exists
        if ! aws ecr describe-repositories --repository-names "${app}" --region "${AWS_REGION}" 2>/dev/null; then
            aws ecr create-repository \
                --repository-name "${app}" \
                --region "${AWS_REGION}" \
                --image-scanning-configuration scanOnPush=true
            
            info "Created ECR repository: ${app}"
        else
            info "ECR repository ${app} already exists"
        fi
    done
    
    log "ECR repositories creation completed"
}

# Build and push Docker images
build_and_push_images() {
    log "Building and pushing Docker images..."
    
    # Get ECR login token
    aws ecr get-login-password --region "${AWS_REGION}" | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    
    APPLICATIONS=("django-blog" "django-ecommerce" "fastapi-movie" "fastapi-chat")
    
    for app in "${APPLICATIONS[@]}"; do
        info "Building and pushing ${app}..."
        
        # Navigate to application directory
        APP_DIR="../week${APP_WEEK[$app]}_${app//-/_}"
        if [ -d "${APP_DIR}" ]; then
            cd "${APP_DIR}"
            
            # Build Docker image
            docker build -t "${app}:latest" .
            
            # Tag for ECR
            docker tag "${app}:latest" "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${app}:latest"
            
            # Push to ECR
            docker push "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${app}:latest"
            
            cd - > /dev/null
            info "Successfully pushed ${app}"
        else
            warning "Application directory not found: ${APP_DIR}"
        fi
    done
    
    log "Docker images build and push completed"
}

# Deploy infrastructure with Terraform
deploy_infrastructure() {
    log "Deploying infrastructure with Terraform..."
    
    cd "${TERRAFORM_DIR}"
    
    # Initialize Terraform
    info "Initializing Terraform..."
    terraform init
    
    # Create workspace if it doesn't exist
    terraform workspace select "${ENVIRONMENT}" 2>/dev/null || terraform workspace new "${ENVIRONMENT}"
    
    # Plan deployment
    info "Planning Terraform deployment..."
    terraform plan -var-file="environments/${ENVIRONMENT}/terraform.tfvars" -out=tfplan
    
    # Apply deployment
    info "Applying Terraform deployment..."
    terraform apply tfplan
    
    # Save outputs
    terraform output -json > "../outputs/${ENVIRONMENT}_outputs.json"
    
    cd - > /dev/null
    
    log "Infrastructure deployment completed"
}

# Update ECS services
update_ecs_services() {
    log "Updating ECS services..."
    
    CLUSTER_NAME="${PROJECT_NAME}-${ENVIRONMENT}"
    APPLICATIONS=("django-blog" "django-ecommerce" "fastapi-movie" "fastapi-chat")
    
    for app in "${APPLICATIONS[@]}"; do
        SERVICE_NAME="${PROJECT_NAME}-${ENVIRONMENT}-${app}-service"
        TASK_DEFINITION="${PROJECT_NAME}-${ENVIRONMENT}-${app}"
        
        info "Updating ECS service: ${SERVICE_NAME}"
        
        # Force new deployment
        aws ecs update-service \
            --cluster "${CLUSTER_NAME}" \
            --service "${SERVICE_NAME}" \
            --force-new-deployment \
            --region "${AWS_REGION}"
        
        info "ECS service ${SERVICE_NAME} update initiated"
    done
    
    log "ECS services update completed"
}

# Health check
health_check() {
    log "Performing health checks..."
    
    # Get ALB DNS name from Terraform outputs
    if [ -f "outputs/${ENVIRONMENT}_outputs.json" ]; then
        ALB_DNS=$(jq -r '.load_balancer_dns_name.value' "outputs/${ENVIRONMENT}_outputs.json")
        
        if [ "${ALB_DNS}" != "null" ] && [ -n "${ALB_DNS}" ]; then
            info "Load balancer DNS: ${ALB_DNS}"
            
            # Wait for load balancer to be ready
            sleep 30
            
            # Check health endpoints
            APPLICATIONS=("django-blog" "django-ecommerce" "fastapi-movie" "fastapi-chat")
            HEALTH_PATHS=("/health/" "/health/" "/health" "/health")
            
            for i in "${!APPLICATIONS[@]}"; do
                app="${APPLICATIONS[$i]}"
                health_path="${HEALTH_PATHS[$i]}"
                url="http://${ALB_DNS}/${app}${health_path}"
                
                info "Checking health endpoint: ${url}"
                
                # Retry health check up to 10 times
                for attempt in {1..10}; do
                    if curl -f -s "${url}" > /dev/null; then
                        info "✓ ${app} is healthy"
                        break
                    else
                        if [ ${attempt} -eq 10 ]; then
                            warning "✗ ${app} health check failed after 10 attempts"
                        else
                            info "Health check attempt ${attempt}/10 for ${app}..."
                            sleep 10
                        fi
                    fi
                done
            done
        else
            warning "Could not retrieve load balancer DNS name"
        fi
    else
        warning "Terraform outputs file not found"
    fi
    
    log "Health checks completed"
}

# Cleanup function
cleanup() {
    log "Cleaning up temporary files..."
    rm -f "${TERRAFORM_DIR}/tfplan"
    log "Cleanup completed"
}

# Main deployment function
main() {
    log "Starting deployment for environment: ${ENVIRONMENT}"
    
    # Get AWS account ID
    AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    export AWS_ACCOUNT_ID
    
    # Application to week mapping
    declare -A APP_WEEK
    APP_WEEK["django-blog"]="1"
    APP_WEEK["django-ecommerce"]="2"
    APP_WEEK["fastapi-movie"]="3"
    APP_WEEK["fastapi-chat"]="4"
    
    # Create outputs directory
    mkdir -p outputs
    
    # Trap cleanup function
    trap cleanup EXIT
    
    # Execute deployment steps
    check_prerequisites
    setup_aws_resources
    create_ecr_repositories
    
    # Only build and push if Docker images need to be updated
    if [ "${BUILD_IMAGES:-true}" = "true" ]; then
        build_and_push_images
    fi
    
    deploy_infrastructure
    update_ecs_services
    health_check
    
    log "Deployment completed successfully!"
    
    # Display important information
    echo ""
    echo "======================================"
    echo "DEPLOYMENT SUMMARY"
    echo "======================================"
    echo "Environment: ${ENVIRONMENT}"
    echo "AWS Region: ${AWS_REGION}"
    echo "AWS Account: ${AWS_ACCOUNT_ID}"
    
    if [ -f "outputs/${ENVIRONMENT}_outputs.json" ]; then
        ALB_DNS=$(jq -r '.load_balancer_dns_name.value' "outputs/${ENVIRONMENT}_outputs.json")
        echo "Load Balancer: ${ALB_DNS}"
        echo ""
        echo "Application URLs:"
        echo "- Django Blog: http://${ALB_DNS}/django-blog/"
        echo "- Django E-commerce: http://${ALB_DNS}/django-ecommerce/"
        echo "- FastAPI Movie: http://${ALB_DNS}/fastapi-movie/"
        echo "- FastAPI Chat: http://${ALB_DNS}/fastapi-chat/"
    fi
    
    echo "======================================"
}

# Show usage
usage() {
    echo "Usage: $0 [ENVIRONMENT]"
    echo ""
    echo "ENVIRONMENT: dev, staging, or production (default: production)"
    echo ""
    echo "Environment Variables:"
    echo "  AWS_REGION: AWS region (default: us-east-1)"
    echo "  BUILD_IMAGES: Build and push Docker images (default: true)"
    echo ""
    echo "Examples:"
    echo "  $0                    # Deploy to production"
    echo "  $0 staging           # Deploy to staging"
    echo "  BUILD_IMAGES=false $0 # Deploy without rebuilding images"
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