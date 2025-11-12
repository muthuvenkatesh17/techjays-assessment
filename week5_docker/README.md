# Week 5: Docker Containerization

## Project Overview
Complete containerization setup for Django REST Framework and FastAPI applications with Docker and Docker Compose, featuring development and production configurations.

### Key Features

#### Containerization Strategy
- **Multi-stage Docker builds** for optimized production images
- **Development and production** environment configurations
- **Database containers** with PostgreSQL and Redis
- **Nginx reverse proxy** for load balancing and SSL termination
- **Volume management** for persistent data storage
- **Environment-based configurations** with Docker Compose override files
- **Health checks** for container monitoring
- **Container networking** with custom networks

#### Applications Containerized
- **Django REST Framework Blog API** (Week 1)
- **Django E-commerce API** (Week 2)
- **FastAPI Movie Recommendation** (Week 3)
- **FastAPI Real-time Chat & Fraud Detection** (Week 4)

#### Infrastructure Components
- **PostgreSQL Database** with persistent volumes
- **Redis Cache** for session storage and caching
- **Nginx Load Balancer** with SSL support
- **Celery Workers** for background tasks
- **pgAdmin** for database management

## Project Structure

```
week5_docker/
├── README.md                        # This file
├── docker-compose.yml              # Development configuration
├── docker-compose.prod.yml         # Production configuration
├── docker-compose.override.yml     # Local development overrides
├── .env.example                     # Environment variables template
├── .dockerignore                    # Docker ignore file
├── nginx/                          # Nginx configuration
│   ├── nginx.conf                  # Main nginx config
│   ├── default.conf                # Default site config
│   ├── ssl/                        # SSL certificates (for production)
│   └── logs/                       # Nginx logs
├── postgres/                       # PostgreSQL configuration
│   ├── init.sql                    # Database initialization
│   └── postgresql.conf             # PostgreSQL config
├── redis/                          # Redis configuration
│   └── redis.conf                  # Redis config
├── django_blog/                    # Django Blog API container
│   ├── Dockerfile                  # Multi-stage Dockerfile
│   ├── Dockerfile.dev              # Development Dockerfile
│   ├── requirements.txt            # Python dependencies
│   ├── entrypoint.sh              # Container entry script
│   ├── wait-for-it.sh             # Wait for database script
│   └── [Django app files]         # From Week 1
├── django_ecommerce/               # Django E-commerce container
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── entrypoint.sh
│   └── [Django app files]         # From Week 2
├── fastapi_movie/                  # FastAPI Movie App container
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── entrypoint.sh
│   └── [FastAPI app files]        # From Week 3
├── fastapi_chat/                   # FastAPI Chat App container
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── entrypoint.sh
│   └── [FastAPI app files]        # From Week 4
├── celery/                         # Celery worker configuration
│   ├── Dockerfile
│   └── celery.conf
├── scripts/                        # Utility scripts
│   ├── setup.sh                   # Initial setup script
│   ├── backup.sh                  # Database backup script
│   ├── restore.sh                 # Database restore script
│   ├── deploy.sh                  # Deployment script
│   └── monitor.sh                 # Container monitoring
└── monitoring/                     # Monitoring configuration
    ├── prometheus.yml             # Prometheus config
    ├── grafana/                   # Grafana dashboards
    └── alerts/                    # Alert rules
```

## Docker Services

### Core Services
- **postgres**: PostgreSQL 15 database
- **redis**: Redis 7 cache and message broker
- **nginx**: Nginx reverse proxy and load balancer

### Application Services
- **django-blog**: Django REST Framework Blog API
- **django-ecommerce**: Django E-commerce API
- **fastapi-movie**: FastAPI Movie Recommendation App
- **fastapi-chat**: FastAPI Real-time Chat App

### Background Services
- **celery-worker**: Celery background task worker
- **celery-beat**: Celery periodic task scheduler
- **flower**: Celery monitoring dashboard

### Development Services
- **pgadmin**: PostgreSQL administration interface
- **redis-commander**: Redis management interface

## Quick Start

### Prerequisites
- Docker Desktop installed
- Docker Compose V2
- Git (for cloning repositories)

### 1. Environment Setup
```bash
# Clone or create project directory
mkdir week5_docker
cd week5_docker

# Copy environment template
cp .env.example .env

# Edit environment variables
# Set your passwords, API keys, etc.
```

### 2. Development Setup
```bash
# Start all services for development
docker-compose up -d

# View logs
docker-compose logs -f

# Check service status
docker-compose ps
```

### 3. Production Setup
```bash
# Start production services
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Scale services
docker-compose -f docker-compose.prod.yml up -d --scale django-blog=3 --scale fastapi-movie=2
```

## Service URLs

### Development
- **Django Blog API**: http://localhost:8001
- **Django E-commerce API**: http://localhost:8002
- **FastAPI Movie App**: http://localhost:8003
- **FastAPI Chat App**: http://localhost:8004
- **Nginx Load Balancer**: http://localhost:80
- **pgAdmin**: http://localhost:5050
- **Redis Commander**: http://localhost:8081
- **Flower (Celery)**: http://localhost:5555

### Production
- **Main Application**: https://yourdomain.com
- **API Documentation**: https://yourdomain.com/docs
- **Admin Interfaces**: https://yourdomain.com/admin

## Docker Commands Reference

### Basic Operations
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart specific service
docker-compose restart django-blog

# View logs
docker-compose logs -f django-blog

# Execute command in container
docker-compose exec django-blog python manage.py shell

# Build images
docker-compose build

# Pull latest images
docker-compose pull
```

### Database Operations
```bash
# Run Django migrations
docker-compose exec django-blog python manage.py migrate
docker-compose exec django-ecommerce python manage.py migrate

# Create Django superuser
docker-compose exec django-blog python manage.py createsuperuser

# Database backup
docker-compose exec postgres pg_dump -U postgres blog_db > backup.sql

# Database restore
docker-compose exec -T postgres psql -U postgres blog_db < backup.sql
```

### Scaling and Performance
```bash
# Scale services
docker-compose up -d --scale django-blog=3

# Monitor resource usage
docker stats

# View container processes
docker-compose top

# Check container health
docker-compose ps
```

## Environment Variables

### Database Configuration
```env
# PostgreSQL
POSTGRES_DB=app_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_secure_password
POSTGRES_HOST=postgres
POSTGRES_PORT=5432

# Redis
REDIS_URL=redis://redis:6379/0
REDIS_PASSWORD=your_redis_password
```

### Application Configuration
```env
# Django
DJANGO_SECRET_KEY=your_super_secret_key
DJANGO_DEBUG=False
DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,yourdomain.com

# FastAPI
FASTAPI_SECRET_KEY=your_fastapi_secret
FASTAPI_DEBUG=False

# Celery
CELERY_BROKER_URL=redis://redis:6379/1
CELERY_RESULT_BACKEND=redis://redis:6379/2
```

### Security Configuration
```env
# SSL/TLS
SSL_CERT_PATH=/etc/ssl/certs/cert.pem
SSL_KEY_PATH=/etc/ssl/private/key.pem

# JWT
JWT_SECRET_KEY=your_jwt_secret
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=60
```

## Production Optimizations

### Multi-stage Builds
- **Build stage**: Install dependencies and build application
- **Runtime stage**: Copy only necessary files for smaller images
- **Security**: Run as non-root user
- **Performance**: Use Alpine Linux for smaller images

### Health Checks
- **Application health**: Custom health check endpoints
- **Database health**: Connection verification
- **Service dependencies**: Wait for dependent services

### Security Features
- **Non-root containers**: All containers run as non-root users
- **Read-only filesystems**: Where possible
- **Security scanning**: Built-in vulnerability scanning
- **Secrets management**: Use Docker secrets for sensitive data

### Performance Tuning
- **Resource limits**: Set memory and CPU limits
- **Connection pooling**: Database connection optimization
- **Caching layers**: Multi-level caching strategy
- **Load balancing**: Nginx upstream configuration

## Monitoring and Logging

### Container Monitoring
- **Health checks**: Built-in container health monitoring
- **Resource usage**: CPU, memory, disk, network monitoring
- **Log aggregation**: Centralized logging with ELK stack
- **Alerting**: Prometheus + Grafana monitoring stack

### Application Monitoring
- **Performance metrics**: Application-specific metrics
- **Error tracking**: Sentry integration
- **User analytics**: Custom analytics tracking
- **Uptime monitoring**: External uptime monitoring

## Development Workflow

### Local Development
1. **Start services**: `docker-compose up -d`
2. **Run migrations**: Setup databases
3. **Load test data**: Import sample data
4. **Develop**: Code changes auto-reload
5. **Test**: Run test suites in containers
6. **Debug**: Use container debugging tools

### Testing
```bash
# Run tests in containers
docker-compose exec django-blog python manage.py test
docker-compose exec fastapi-movie pytest

# Test with fresh database
docker-compose down -v
docker-compose up -d
```

### Deployment
```bash
# Build production images
docker-compose -f docker-compose.prod.yml build

# Deploy to production
docker-compose -f docker-compose.prod.yml up -d

# Health check
curl -f http://localhost/health || exit 1
```

## Troubleshooting

### Common Issues
1. **Port conflicts**: Change ports in docker-compose.yml
2. **Permission errors**: Check file permissions and user IDs
3. **Database connection**: Verify database is running and accessible
4. **Memory issues**: Increase Docker Desktop memory allocation

### Debugging Tools
```bash
# Container shell access
docker-compose exec django-blog bash

# View container logs
docker-compose logs --tail=50 -f django-blog

# Inspect container
docker inspect week5_docker_django-blog_1

# Network debugging
docker network ls
docker network inspect week5_docker_default
```

### Performance Issues
- Monitor resource usage with `docker stats`
- Check container health with `docker-compose ps`
- Review nginx access logs for bottlenecks
- Use profiling tools within applications

This Docker setup provides a complete containerization solution for all previous weeks' applications, with development and production configurations, monitoring, and scaling capabilities.