# Week 6: CI/CD with GitHub Actions

## Project Overview
Complete CI/CD pipeline implementation using GitHub Actions for automated testing, building, and deployment of Django REST Framework and FastAPI applications.

### Key Features

#### Continuous Integration (CI)
- **Automated Testing**: Run test suites on every push and pull request
- **Code Quality Checks**: Linting, formatting, and security scanning
- **Multi-environment Testing**: Test across Python versions and databases
- **Dependency Vulnerability Scanning**: Automated security checks
- **Code Coverage Reporting**: Track test coverage metrics
- **Performance Testing**: Automated performance benchmarks

#### Continuous Deployment (CD)
- **Multi-stage Deployments**: Development → Staging → Production
- **Docker Image Building**: Automated container builds and registry pushes
- **Infrastructure as Code**: Terraform and Helm chart deployments
- **Blue-Green Deployments**: Zero-downtime deployment strategy
- **Rollback Capabilities**: Automated rollback on deployment failures
- **Environment Promotion**: Automated promotion between environments

#### Monitoring and Notifications
- **Deployment Status**: Real-time deployment notifications
- **Health Checks**: Post-deployment verification
- **Slack Integration**: Team notifications for builds and deployments
- **Email Alerts**: Critical failure notifications
- **Dashboard Integration**: Grafana and monitoring updates

## Project Structure

```
week6_cicd/
├── README.md                               # This file
├── .github/                               # GitHub Actions workflows
│   └── workflows/                         # Workflow definitions
│       ├── ci-django-blog.yml            # Django Blog CI pipeline
│       ├── ci-django-ecommerce.yml       # Django E-commerce CI pipeline
│       ├── ci-fastapi-movie.yml          # FastAPI Movie CI pipeline
│       ├── ci-fastapi-chat.yml           # FastAPI Chat CI pipeline
│       ├── cd-staging.yml                # Staging deployment pipeline
│       ├── cd-production.yml             # Production deployment pipeline
│       ├── docker-build-push.yml         # Docker build and push
│       ├── security-scan.yml             # Security scanning
│       ├── performance-test.yml          # Performance testing
│       └── cleanup.yml                   # Cleanup old artifacts
├── scripts/                              # CI/CD scripts
│   ├── setup-env.sh                     # Environment setup
│   ├── run-tests.sh                     # Test execution
│   ├── build-docker.sh                  # Docker build script
│   ├── deploy.sh                        # Deployment script
│   ├── health-check.sh                  # Health check script
│   ├── rollback.sh                      # Rollback script
│   └── notify.sh                        # Notification script
├── tests/                               # Test configurations
│   ├── django/                         # Django test configs
│   │   ├── test_settings.py            # Test database settings
│   │   ├── pytest.ini                  # Pytest configuration
│   │   └── coverage.ini                # Coverage configuration
│   ├── fastapi/                        # FastAPI test configs
│   │   ├── conftest.py                 # Pytest fixtures
│   │   ├── pytest.ini                 # Pytest configuration
│   │   └── test_config.py              # Test configuration
│   └── integration/                    # Integration test suite
│       ├── test_api_endpoints.py       # API integration tests
│       ├── test_database.py            # Database tests
│       └── test_auth_flow.py           # Authentication tests
├── docker/                             # Docker configurations
│   ├── Dockerfile.ci                  # CI-specific Dockerfile
│   ├── Dockerfile.test                # Testing Dockerfile
│   ├── docker-compose.ci.yml          # CI Docker Compose
│   └── docker-compose.test.yml        # Testing environment
├── terraform/                          # Infrastructure as Code
│   ├── environments/                   # Environment-specific configs
│   │   ├── dev/                       # Development environment
│   │   ├── staging/                   # Staging environment
│   │   └── production/                # Production environment
│   ├── modules/                       # Terraform modules
│   │   ├── ecs/                      # ECS module
│   │   ├── rds/                      # RDS module
│   │   ├── vpc/                      # VPC module
│   │   └── alb/                      # Application Load Balancer
│   └── scripts/                      # Terraform scripts
├── k8s/                               # Kubernetes manifests
│   ├── namespace.yaml                # Namespace definition
│   ├── configmap.yaml               # Configuration maps
│   ├── secrets.yaml                 # Secret definitions
│   ├── deployment.yaml              # Application deployments
│   ├── service.yaml                 # Service definitions
│   ├── ingress.yaml                 # Ingress configuration
│   └── hpa.yaml                     # Horizontal Pod Autoscaler
├── monitoring/                       # Monitoring configurations
│   ├── prometheus/                   # Prometheus configs
│   │   ├── prometheus.yml           # Main configuration
│   │   ├── alerts.yml               # Alert rules
│   │   └── targets.json             # Scrape targets
│   ├── grafana/                     # Grafana dashboards
│   │   ├── dashboard.json           # Application dashboard
│   │   └── datasources.yml         # Data source configuration
│   └── elk/                         # ELK Stack configuration
│       ├── elasticsearch.yml       # Elasticsearch config
│       ├── logstash.conf           # Logstash pipeline
│       └── kibana.yml              # Kibana configuration
└── docs/                            # Documentation
    ├── deployment-guide.md          # Deployment procedures
    ├── troubleshooting.md           # Common issues and solutions
    ├── runbook.md                   # Operations runbook
    └── api-docs/                    # API documentation
```

## GitHub Actions Workflows

### 1. Django Blog API CI Pipeline (ci-django-blog.yml)

**Triggers**: Push to main, pull requests
**Steps**:
- Checkout code
- Set up Python environment
- Install dependencies
- Run linting (flake8, black)
- Run security scan (bandit)
- Run tests with coverage
- Upload coverage reports
- Build Docker image
- Push to registry (on main branch)

### 2. FastAPI Applications CI Pipeline

**Triggers**: Push, pull requests
**Features**:
- Matrix testing across Python versions
- Async test execution
- API endpoint testing
- WebSocket testing
- ML model validation
- Performance benchmarking

### 3. Staging Deployment (cd-staging.yml)

**Triggers**: Successful CI on main branch
**Steps**:
- Download artifacts
- Deploy to staging environment
- Run integration tests
- Health check validation
- Notify team of deployment

### 4. Production Deployment (cd-production.yml)

**Triggers**: Manual approval or staging success
**Features**:
- Blue-green deployment
- Database migrations
- Canary releases
- Automatic rollback on failure
- Post-deployment monitoring

### 5. Security Scanning (security-scan.yml)

**Triggers**: Daily schedule, pull requests
**Scans**:
- Dependency vulnerabilities (Safety)
- Code security issues (Bandit)
- Docker image scanning (Trivy)
- License compliance
- Secret detection

## CI/CD Pipeline Flow

```mermaid
graph TD
    A[Code Push] --> B[CI Pipeline]
    B --> C{Tests Pass?}
    C -->|Yes| D[Build Docker Images]
    C -->|No| E[Notify Failure]
    D --> F[Push to Registry]
    F --> G[Deploy to Staging]
    G --> H[Integration Tests]
    H --> I{Tests Pass?}
    I -->|Yes| J[Manual Approval]
    I -->|No| K[Rollback Staging]
    J --> L[Deploy to Production]
    L --> M[Health Checks]
    M --> N{Health OK?}
    N -->|Yes| O[Success Notification]
    N -->|No| P[Auto Rollback]
```

## Setup Instructions

### 1. Repository Setup
```bash
# Create new repository or use existing
git clone https://github.com/yourusername/python-internship-cicd.git
cd python-internship-cicd

# Copy workflow files
mkdir -p .github/workflows
cp week6_cicd/.github/workflows/* .github/workflows/

# Copy scripts and configurations
cp -r week6_cicd/scripts .
cp -r week6_cicd/tests .
cp -r week6_cicd/docker .
```

### 2. GitHub Secrets Configuration
Navigate to your repository → Settings → Secrets and Variables → Actions

**Required Secrets**:
```bash
# Docker Registry
DOCKER_USERNAME=your_docker_username
DOCKER_PASSWORD=your_docker_password
DOCKERHUB_TOKEN=your_dockerhub_token

# AWS Credentials (for deployment)
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_REGION=us-east-1

# Database Credentials
POSTGRES_PASSWORD=your_secure_password
REDIS_PASSWORD=your_redis_password

# Application Secrets
DJANGO_SECRET_KEY=your_django_secret
FASTAPI_SECRET_KEY=your_fastapi_secret
JWT_SECRET_KEY=your_jwt_secret

# Notification Webhooks
SLACK_WEBHOOK_URL=your_slack_webhook
DISCORD_WEBHOOK_URL=your_discord_webhook

# Monitoring
GRAFANA_API_KEY=your_grafana_key
NEWRELIC_API_KEY=your_newrelic_key
```

### 3. Environment Variables
```bash
# Application Configuration
APP_VERSION=1.0.0
ENVIRONMENT=production
DEBUG=False

# Database Configuration
DB_HOST=your_db_host
DB_PORT=5432
DB_NAME=your_db_name

# Deployment Configuration
DEPLOYMENT_TIMEOUT=600
HEALTH_CHECK_RETRIES=5
ROLLBACK_ENABLED=true
```

### 4. First Pipeline Run
```bash
# Create feature branch
git checkout -b feature/setup-cicd

# Commit workflow files
git add .github/workflows/
git commit -m "Add CI/CD pipelines"

# Push and create pull request
git push origin feature/setup-cicd
# Create PR through GitHub interface

# Merge to main to trigger full pipeline
```

## Testing Strategy

### Unit Tests
- **Django**: Django TestCase and pytest
- **FastAPI**: pytest with async support
- **Coverage**: Minimum 80% coverage requirement
- **Mocking**: External service mocking

### Integration Tests
- **API Endpoints**: Full request/response testing
- **Database**: Transaction and migration testing
- **Authentication**: JWT and OAuth flow testing
- **WebSocket**: Real-time communication testing

### End-to-End Tests
- **User Workflows**: Complete user journey testing
- **Cross-service**: Multi-application integration
- **Performance**: Load and stress testing
- **Security**: Penetration testing

### Test Environments
```yaml
# Test Matrix
python-versions: [3.8, 3.9, 3.10, 3.11]
databases: [postgresql, mysql]
redis-versions: [6, 7]
environments: [dev, staging, production]
```

## Deployment Strategies

### Blue-Green Deployment
1. **Blue Environment**: Current production
2. **Green Environment**: New version deployment
3. **Traffic Switch**: Route traffic to green
4. **Validation**: Monitor green environment
5. **Cleanup**: Destroy blue environment

### Canary Deployment
1. **Canary Release**: Deploy to subset of servers
2. **Traffic Split**: Route small percentage to canary
3. **Monitoring**: Watch metrics and errors
4. **Gradual Rollout**: Increase traffic percentage
5. **Full Deployment**: Complete rollout

### Rolling Deployment
1. **Sequential Updates**: Update servers one by one
2. **Health Checks**: Verify each server health
3. **Load Balancer**: Remove/add servers from rotation
4. **Rollback Ready**: Quick rollback capability

## Monitoring and Alerting

### Metrics Collection
- **Application Metrics**: Response times, error rates
- **Infrastructure Metrics**: CPU, memory, disk usage
- **Business Metrics**: User activity, transaction volume
- **Security Metrics**: Failed login attempts, suspicious activity

### Alert Rules
```yaml
# Critical Alerts
- name: High Error Rate
  condition: error_rate > 5%
  duration: 5m
  severity: critical

- name: Response Time
  condition: avg_response_time > 2s
  duration: 2m
  severity: warning

- name: Database Connection
  condition: db_connections > 80%
  duration: 1m
  severity: warning
```

### Dashboard Creation
- **Application Health**: Service status and metrics
- **Deployment History**: Release timeline and success rates
- **Performance Trends**: Response time and throughput trends
- **Error Analysis**: Error frequency and categorization

## Security Best Practices

### Code Security
- **Static Analysis**: Automated security scanning
- **Dependency Scanning**: Vulnerability detection
- **Secret Management**: Encrypted secret storage
- **Code Reviews**: Mandatory security reviews

### Infrastructure Security
- **Network Isolation**: VPC and security groups
- **Access Control**: IAM roles and policies
- **Encryption**: Data at rest and in transit
- **Audit Logging**: Comprehensive activity logging

### Deployment Security
- **Image Scanning**: Container vulnerability scanning
- **Runtime Security**: Runtime threat detection
- **Compliance**: SOC2, GDPR compliance checks
- **Incident Response**: Automated incident handling

## Performance Optimization

### Build Optimization
- **Caching**: Dependency and build caching
- **Parallel Execution**: Concurrent job execution
- **Artifact Management**: Efficient artifact storage
- **Pipeline Optimization**: Workflow performance tuning

### Deployment Optimization
- **Resource Allocation**: Optimal resource sizing
- **Database Optimization**: Query and index optimization
- **CDN Integration**: Content delivery optimization
- **Load Balancing**: Traffic distribution optimization

This comprehensive CI/CD setup provides automated testing, building, and deployment capabilities for all applications developed in the previous weeks, ensuring reliable and secure software delivery.