# Output values for the Python Internship Cloud Infrastructure

# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_ids" {
  description = "IDs of the NAT Gateways"
  value       = module.vpc.nat_gateway_ids
}

# Load Balancer Outputs
output "load_balancer_arn" {
  description = "ARN of the load balancer"
  value       = aws_lb.main.arn
}

output "load_balancer_dns_name" {
  description = "DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "load_balancer_zone_id" {
  description = "Zone ID of the load balancer"
  value       = aws_lb.main.zone_id
}

output "load_balancer_url" {
  description = "URL of the load balancer"
  value       = "http://${aws_lb.main.dns_name}"
}

# Application URLs
output "application_urls" {
  description = "URLs for accessing each application"
  value = {
    for app_name, app_config in local.applications :
    app_name => "http://${aws_lb.main.dns_name}/${app_name}/"
  }
}

# Target Group Outputs
output "target_group_arns" {
  description = "ARNs of the target groups"
  value = {
    for app_name, tg in aws_lb_target_group.app :
    app_name => tg.arn
  }
}

# ECS Outputs
output "ecs_cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_arns" {
  description = "ARNs of the ECS services"
  value = {
    for app_name, service in aws_ecs_service.app :
    app_name => service.id
  }
}

output "ecs_task_definition_arns" {
  description = "ARNs of the ECS task definitions"
  value = {
    for app_name, task_def in aws_ecs_task_definition.app :
    app_name => task_def.arn
  }
}

# Database Outputs
output "rds_instance_id" {
  description = "ID of the RDS instance"
  value       = aws_db_instance.main.id
}

output "rds_instance_arn" {
  description = "ARN of the RDS instance"
  value       = aws_db_instance.main.arn
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.main.port
}

output "database_name" {
  description = "Name of the database"
  value       = aws_db_instance.main.db_name
}

output "database_username" {
  description = "Username for the database"
  value       = aws_db_instance.main.username
  sensitive   = true
}

# Redis Outputs
output "redis_cluster_id" {
  description = "ID of the Redis cluster"
  value       = aws_elasticache_cluster.main.cluster_id
}

output "redis_endpoint" {
  description = "Redis cluster endpoint"
  value       = aws_elasticache_cluster.main.cache_nodes[0].address
  sensitive   = true
}

output "redis_port" {
  description = "Redis cluster port"
  value       = aws_elasticache_cluster.main.cache_nodes[0].port
}

# ECR Outputs
output "ecr_repository_urls" {
  description = "URLs of the ECR repositories"
  value = {
    for app_name, repo in aws_ecr_repository.app :
    app_name => repo.repository_url
  }
}

output "ecr_repository_arns" {
  description = "ARNs of the ECR repositories"
  value = {
    for app_name, repo in aws_ecr_repository.app :
    app_name => repo.arn
  }
}

# Security Group Outputs
output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "ID of the ECS tasks security group"
  value       = aws_security_group.ecs_tasks.id
}

output "rds_security_group_id" {
  description = "ID of the RDS security group"
  value       = aws_security_group.rds.id
}

output "redis_security_group_id" {
  description = "ID of the Redis security group"
  value       = aws_security_group.redis.id
}

# IAM Outputs
output "ecs_execution_role_arn" {
  description = "ARN of the ECS execution role"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role"
  value       = aws_iam_role.ecs_task_role.arn
}

# Secrets Manager Outputs
output "database_secret_arn" {
  description = "ARN of the database URL secret"
  value       = aws_secretsmanager_secret.database_url.arn
  sensitive   = true
}

output "redis_secret_arn" {
  description = "ARN of the Redis URL secret"
  value       = aws_secretsmanager_secret.redis_url.arn
  sensitive   = true
}

# CloudWatch Outputs
output "cloudwatch_log_groups" {
  description = "Names of the CloudWatch log groups"
  value = {
    for app_name, log_group in aws_cloudwatch_log_group.app :
    app_name => log_group.name
  }
}

# Auto Scaling Outputs
output "autoscaling_target_arns" {
  description = "ARNs of the auto scaling targets"
  value = {
    for app_name, target in aws_appautoscaling_target.ecs_target :
    app_name => target.arn
  }
}

# S3 Outputs
output "alb_logs_bucket_name" {
  description = "Name of the ALB logs S3 bucket"
  value       = aws_s3_bucket.alb_logs.bucket
}

output "alb_logs_bucket_arn" {
  description = "ARN of the ALB logs S3 bucket"
  value       = aws_s3_bucket.alb_logs.arn
}

# Connection Information
output "database_connection_info" {
  description = "Database connection information"
  value = {
    host     = aws_db_instance.main.address
    port     = aws_db_instance.main.port
    database = aws_db_instance.main.db_name
    username = aws_db_instance.main.username
  }
  sensitive = true
}

output "redis_connection_info" {
  description = "Redis connection information"
  value = {
    host = aws_elasticache_cluster.main.cache_nodes[0].address
    port = aws_elasticache_cluster.main.cache_nodes[0].port
  }
  sensitive = true
}

# Environment Information
output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "aws_region" {
  description = "AWS region"
  value       = var.aws_region
}

output "availability_zones" {
  description = "Availability zones used"
  value       = data.aws_availability_zones.available.names
}

# Cost Information
output "estimated_monthly_cost" {
  description = "Estimated monthly cost breakdown"
  value = {
    note = "Costs are estimates and may vary based on usage"
    components = {
      "ECS Fargate (2 services x 2 tasks)" = "$30-50/month"
      "RDS db.t3.micro"                    = "$15-20/month"
      "ElastiCache cache.t3.micro"         = "$15-20/month"
      "Application Load Balancer"          = "$20-25/month"
      "NAT Gateway (2 AZs)"               = "$90-100/month"
      "CloudWatch Logs"                   = "$5-10/month"
      "Data Transfer"                     = "$5-15/month"
      "Total Estimated"                   = "$180-240/month"
    }
  }
}

# Health Check URLs
output "health_check_urls" {
  description = "Health check URLs for each application"
  value = {
    for app_name, app_config in local.applications :
    app_name => "http://${aws_lb.main.dns_name}/${app_name}${app_config.health_path}"
  }
}

# Monitoring Dashboard URL
output "cloudwatch_dashboard_url" {
  description = "URL to CloudWatch dashboard"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:"
}

# Deployment Information
output "deployment_info" {
  description = "Information for deploying applications"
  value = {
    cluster_name = aws_ecs_cluster.main.name
    service_names = {
      for app_name, service in aws_ecs_service.app :
      app_name => service.name
    }
    ecr_repositories = {
      for app_name, repo in aws_ecr_repository.app :
      app_name => repo.repository_url
    }
    alb_dns_name = aws_lb.main.dns_name
  }
}

# Next Steps
output "next_steps" {
  description = "Next steps for deployment"
  value = [
    "1. Push Docker images to ECR repositories",
    "2. Update ECS task definitions with correct image URIs",
    "3. Deploy services using AWS CLI or Terraform",
    "4. Configure domain name and SSL certificate (optional)",
    "5. Set up monitoring and alerting",
    "6. Configure backup and disaster recovery",
    "7. Implement CI/CD pipeline"
  ]
}