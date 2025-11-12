# Production Environment Configuration

# General Settings
project_name = "python-internship"
environment  = "production"
aws_region   = "us-east-1"

# Networking
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

# Database Configuration
db_instance_class           = "db.t3.small"
db_name                    = "app_database"
db_username                = "postgres"
db_allocated_storage       = 50
db_max_allocated_storage   = 200
db_backup_retention_period = 14

# Redis Configuration
redis_node_type        = "cache.t3.small"
redis_num_cache_nodes  = 1

# ECS Configuration
ecs_task_cpu       = 1024
ecs_task_memory    = 2048
ecs_desired_count  = 3

# Load Balancer
enable_deletion_protection = true
alb_idle_timeout          = 60

# Auto Scaling
autoscaling_max_capacity = 20
autoscaling_min_capacity = 2
cpu_target_value        = 70.0
memory_target_value     = 80.0

# Monitoring
cloudwatch_log_retention_days = 30
enable_container_insights     = true

# Security
enable_waf        = true
enable_guardduty  = true
enable_cloudtrail = true

# High Availability
enable_multi_az     = true
enable_read_replica = false

# Performance
enable_x_ray_tracing      = true
enable_enhanced_monitoring = true

# Compliance
enable_config      = true
enable_security_hub = true

# Backup
enable_rds_snapshot = true
backup_schedule    = "cron(0 2 * * ? *)"

# Cost Optimization
enable_spot_instances           = false
enable_s3_intelligent_tiering   = true

# Application Settings
django_debug = false
fastapi_debug = false
allowed_hosts = ["*"]
cors_allowed_origins = ["*"]

# Tags
additional_tags = {
  CostCenter  = "engineering"
  Project     = "python-internship"
  Environment = "production"
  Owner       = "devops-team"
  Backup      = "required"
  Monitoring  = "enabled"
}