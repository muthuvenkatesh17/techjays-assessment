# Week 7: Cloud Deployment (AWS/GCP)

## Project Overview
Complete cloud deployment infrastructure setup for Django REST Framework and FastAPI applications using AWS services with Infrastructure as Code (Terraform), container orchestration (ECS), managed databases (RDS), and scalable architecture.

### Key Features

#### AWS Infrastructure
- **Virtual Private Cloud (VPC)**: Secure network isolation with public/private subnets
- **Application Load Balancer (ALB)**: High availability and SSL termination
- **Amazon ECS**: Container orchestration with Fargate serverless compute
- **Amazon RDS**: Managed PostgreSQL database with Multi-AZ deployment
- **Amazon ElastiCache**: Redis cluster for caching and session storage
- **Amazon S3**: Object storage for static files and media uploads
- **Amazon CloudFront**: Global CDN for fast content delivery
- **AWS Certificate Manager**: Free SSL/TLS certificates
- **Route 53**: DNS management and health checks
- **CloudWatch**: Comprehensive monitoring and logging
- **Auto Scaling**: Automatic scaling based on metrics

#### Security & Compliance
- **IAM Roles & Policies**: Fine-grained access control
- **Security Groups**: Network-level security
- **VPC Flow Logs**: Network traffic monitoring
- **AWS WAF**: Web application firewall
- **Secrets Manager**: Secure credential storage
- **CloudTrail**: API call auditing
- **GuardDuty**: Threat detection service

#### High Availability & Disaster Recovery
- **Multi-AZ Deployment**: Availability across multiple zones
- **Auto Scaling Groups**: Automatic instance replacement
- **RDS Backups**: Automated database backups
- **Cross-Region Replication**: Data replication for disaster recovery
- **Health Checks**: Application and infrastructure monitoring

## Project Structure

```
week7_cloud_deployment/
├── README.md                           # This file
├── terraform/                         # Infrastructure as Code
│   ├── main.tf                       # Main Terraform configuration
│   ├── variables.tf                  # Input variables
│   ├── outputs.tf                    # Output values
│   ├── versions.tf                   # Provider versions
│   ├── locals.tf                     # Local values
│   ├── environments/                 # Environment-specific configs
│   │   ├── dev/                     # Development environment
│   │   │   ├── terraform.tfvars    # Dev variables
│   │   │   └── backend.tf          # Dev state backend
│   │   ├── staging/                 # Staging environment
│   │   └── production/              # Production environment
│   └── modules/                     # Reusable Terraform modules
│       ├── vpc/                     # VPC module
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       ├── ecs/                     # ECS module
│       ├── rds/                     # RDS module
│       ├── alb/                     # Load balancer module
│       ├── s3/                      # S3 module
│       ├── cloudfront/              # CloudFront module
│       └── monitoring/              # CloudWatch module
├── aws/                              # AWS-specific configurations
│   ├── ecs/                         # ECS task definitions
│   │   ├── django-blog-task.json   # Django blog task definition
│   │   ├── django-ecommerce-task.json
│   │   ├── fastapi-movie-task.json
│   │   └── fastapi-chat-task.json
│   ├── cloudformation/              # CloudFormation templates
│   │   ├── vpc.yaml                # VPC stack
│   │   ├── ecs.yaml                # ECS stack
│   │   └── monitoring.yaml         # Monitoring stack
│   ├── lambda/                      # Lambda functions
│   │   ├── health-check/           # Health check function
│   │   ├── log-processor/          # Log processing function
│   │   └── auto-scaling/           # Custom scaling function
│   └── policies/                    # IAM policies
│       ├── ecs-task-role.json
│       ├── ecs-execution-role.json
│       └── lambda-execution-role.json
├── kubernetes/                       # Alternative: Kubernetes deployment
│   ├── namespace.yaml               # Namespace definition
│   ├── configmap.yaml              # Configuration maps
│   ├── secrets.yaml                # Secret definitions
│   ├── deployments/                # Application deployments
│   │   ├── django-blog.yaml
│   │   ├── django-ecommerce.yaml
│   │   ├── fastapi-movie.yaml
│   │   └── fastapi-chat.yaml
│   ├── services/                   # Service definitions
│   ├── ingress/                    # Ingress controllers
│   └── monitoring/                 # Monitoring setup
├── scripts/                         # Deployment and management scripts
│   ├── deploy.sh                   # Main deployment script
│   ├── setup-aws.sh               # AWS CLI setup
│   ├── create-ecr-repos.sh         # Create ECR repositories
│   ├── push-images.sh              # Push Docker images to ECR
│   ├── update-services.sh          # Update ECS services
│   ├── rollback.sh                 # Rollback deployment
│   ├── backup.sh                   # Database backup
│   ├── restore.sh                  # Database restore
│   └── monitoring.sh               # Setup monitoring
├── monitoring/                      # Monitoring and observability
│   ├── cloudwatch/                 # CloudWatch configurations
│   │   ├── dashboards/            # Custom dashboards
│   │   ├── alarms/                # CloudWatch alarms
│   │   └── log-groups/            # Log group definitions
│   ├── prometheus/                 # Prometheus setup (optional)
│   │   ├── prometheus.yml
│   │   └── alert-rules.yml
│   └── grafana/                   # Grafana dashboards
├── docs/                           # Documentation
│   ├── architecture.md            # System architecture
│   ├── deployment-guide.md        # Deployment procedures
│   ├── scaling-guide.md           # Scaling recommendations
│   ├── monitoring-guide.md        # Monitoring setup
│   ├── troubleshooting.md         # Common issues
│   └── cost-optimization.md       # Cost optimization tips
└── examples/                       # Example configurations
    ├── load-testing/              # Load testing scripts
    ├── disaster-recovery/         # DR procedures
    └── cost-analysis/             # Cost analysis tools
```

## Architecture Overview

```
Internet
    │
    ▼
┌─────────────────┐
│   CloudFront    │ ◄── Global CDN
│      (CDN)      │
└─────────────────┘
    │
    ▼
┌─────────────────┐
│   Route 53      │ ◄── DNS Management
│     (DNS)       │
└─────────────────┘
    │
    ▼
┌─────────────────┐
│      ALB        │ ◄── Load Balancer
│ (Load Balancer) │
└─────────────────┘
    │
    ▼
┌─────────────────────────────────────────┐
│                VPC                      │
│  ┌─────────────┐    ┌─────────────┐     │
│  │Public Subnet│    │Private Subnet│    │
│  │    (ALB)    │    │    (ECS)     │    │
│  └─────────────┘    └─────────────┘     │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │         Private Subnet          │    │
│  │   ┌─────────┐  ┌─────────────┐  │    │
│  │   │   RDS   │  │ElastiCache  │  │    │
│  │   │(Database)│  │  (Redis)    │  │    │
│  │   └─────────┘  └─────────────┘  │    │
│  └─────────────────────────────────┘    │
└─────────────────────────────────────────┘
```

## AWS Services Configuration

### 1. Virtual Private Cloud (VPC)
```hcl
# VPC with public and private subnets
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  tags = {
    Name = "python-internship-vpc"
    Environment = var.environment
  }
}

# Public subnets for load balancer
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 1}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  
  map_public_ip_on_launch = true
  
  tags = {
    Name = "Public Subnet ${count.index + 1}"
    Type = "public"
  }
}

# Private subnets for applications
resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 10}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  
  tags = {
    Name = "Private Subnet ${count.index + 1}"
    Type = "private"
  }
}
```

### 2. Application Load Balancer
```hcl
resource "aws_lb" "main" {
  name               = "python-internship-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets           = aws_subnet.public[*].id

  enable_deletion_protection = false

  tags = {
    Name = "Main ALB"
    Environment = var.environment
  }
}

# Target groups for each application
resource "aws_lb_target_group" "django_blog" {
  name     = "django-blog-tg"
  port     = 8000
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  
  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/health/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }
}
```

### 3. ECS Cluster and Services
```hcl
resource "aws_ecs_cluster" "main" {
  name = "python-internship-cluster"
  
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_service" "django_blog" {
  name            = "django-blog-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.django_blog.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets         = aws_subnet.private[*].id
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.django_blog.arn
    container_name   = "django-blog"
    container_port   = 8000
  }

  depends_on = [aws_lb_listener.main]
}
```

### 4. RDS PostgreSQL Database
```hcl
resource "aws_db_instance" "main" {
  identifier     = "python-internship-db"
  engine         = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.micro"
  
  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type         = "gp2"
  storage_encrypted    = true
  
  db_name  = "app_db"
  username = var.db_username
  password = var.db_password
  
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  
  backup_retention_period = 7
  backup_window          = "03:00-04:00"
  maintenance_window     = "sun:04:00-sun:05:00"
  
  skip_final_snapshot = false
  final_snapshot_identifier = "python-internship-db-final-snapshot"
  
  tags = {
    Name = "Main Database"
    Environment = var.environment
  }
}
```

### 5. ElastiCache Redis Cluster
```hcl
resource "aws_elasticache_subnet_group" "main" {
  name       = "python-internship-cache-subnet"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_elasticache_cluster" "main" {
  cluster_id           = "python-internship-redis"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  port                 = 6379
  subnet_group_name    = aws_elasticache_subnet_group.main.name
  security_group_ids   = [aws_security_group.redis.id]
  
  tags = {
    Name = "Main Redis Cluster"
    Environment = var.environment
  }
}
```

## Deployment Process

### 1. Prerequisites Setup
```bash
# Install required tools
# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscli.zip"
unzip awscli.zip
sudo ./aws/install

# Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Docker
sudo apt-get update
sudo apt-get install docker.io
sudo usermod -aG docker $USER
```

### 2. AWS Configuration
```bash
# Configure AWS credentials
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter your default region (e.g., us-east-1)
# Enter your default output format (json)

# Create ECR repositories
aws ecr create-repository --repository-name django-blog-api
aws ecr create-repository --repository-name django-ecommerce-api
aws ecr create-repository --repository-name fastapi-movie-app
aws ecr create-repository --repository-name fastapi-chat-app
```

### 3. Infrastructure Deployment
```bash
# Clone the repository
git clone <your-repo-url>
cd week7_cloud_deployment

# Initialize Terraform
cd terraform
terraform init

# Plan the deployment
terraform plan -var-file="environments/production/terraform.tfvars"

# Apply the infrastructure
terraform apply -var-file="environments/production/terraform.tfvars"
```

### 4. Application Deployment
```bash
# Build and push Docker images
./scripts/push-images.sh

# Deploy applications to ECS
./scripts/deploy.sh production

# Verify deployment
./scripts/health-check.sh
```

## Environment Variables

### Terraform Variables (terraform.tfvars)
```hcl
# General
environment = "production"
region      = "us-east-1"
project     = "python-internship"

# Networking
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]

# Database
db_instance_class = "db.t3.small"
db_username       = "postgres"
db_password       = "your-secure-password"

# Redis
redis_node_type = "cache.t3.micro"

# ECS
ecs_task_cpu    = 512
ecs_task_memory = 1024
desired_count   = 2

# Domain
domain_name = "yourdomain.com"
```

### Application Environment Variables
```bash
# Django Applications
DJANGO_SECRET_KEY=your-django-secret-key
DJANGO_DEBUG=False
DJANGO_ALLOWED_HOSTS=yourdomain.com,*.yourdomain.com
DATABASE_URL=postgresql://username:password@rds-endpoint:5432/dbname
REDIS_URL=redis://elasticache-endpoint:6379/0
AWS_STORAGE_BUCKET_NAME=your-s3-bucket
AWS_CLOUDFRONT_DOMAIN=your-cloudfront-domain

# FastAPI Applications
FASTAPI_SECRET_KEY=your-fastapi-secret-key
FASTAPI_DEBUG=False
DATABASE_URL=postgresql+asyncpg://username:password@rds-endpoint:5432/dbname
REDIS_URL=redis://elasticache-endpoint:6379/1
```

## Monitoring and Scaling

### CloudWatch Dashboards
```json
{
  "widgets": [
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["AWS/ECS", "CPUUtilization", "ServiceName", "django-blog-service"],
          [".", "MemoryUtilization", ".", "."]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "ECS Service Metrics"
      }
    },
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", "app/python-internship-alb/1234567890"],
          [".", "RequestCount", ".", "."]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "Load Balancer Metrics"
      }
    }
  ]
}
```

### Auto Scaling Configuration
```hcl
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = 10
  min_capacity       = 2
  resource_id        = "service/python-internship-cluster/django-blog-service"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_policy_up" {
  name               = "scale-up"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}
```

## Security Best Practices

### IAM Roles and Policies
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecr:GetAuthorizationToken",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:*"
    }
  ]
}
```

### Security Groups
```hcl
resource "aws_security_group" "alb" {
  name_prefix = "alb-sg"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

## Cost Optimization

### Resource Right-Sizing
- Use appropriate instance types for workloads
- Implement auto-scaling to handle variable loads
- Use Spot instances for non-critical workloads
- Schedule resources to shut down during off-hours

### Storage Optimization
- Use S3 lifecycle policies for data archiving
- Implement intelligent tiering for S3 objects
- Use EBS gp3 volumes for better price/performance
- Enable S3 compression for large files

### Monitoring and Alerts
```hcl
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "high-cpu-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "120"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ecs cpu utilization"
  
  dimensions = {
    ServiceName = "django-blog-service"
    ClusterName = "python-internship-cluster"
  }
}
```

## Disaster Recovery

### Backup Strategy
- Automated RDS backups with 7-day retention
- Cross-region S3 replication for critical data
- ECS task definition versioning
- Infrastructure state backup (Terraform state)

### Recovery Procedures
1. **Database Recovery**: Restore from RDS backup or point-in-time recovery
2. **Application Recovery**: Deploy previous ECS task definition version
3. **Infrastructure Recovery**: Restore from Terraform state backup
4. **DNS Failover**: Route 53 health checks and failover routing

This comprehensive cloud deployment setup provides a production-ready, scalable, and secure infrastructure for all applications developed in the previous weeks, with monitoring, auto-scaling, and disaster recovery capabilities.