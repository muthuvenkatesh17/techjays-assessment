# Week 8: Serverless Architecture and Full-Stack Integration

## Project Overview
Complete serverless architecture implementation using AWS Lambda, API Gateway, DynamoDB, and S3, integrating all previous weeks' applications into a unified serverless ecosystem with advanced monitoring, logging, and cost optimization.

### Key Technologies
- **AWS Lambda**: Serverless compute functions
- **API Gateway**: RESTful API management
- **DynamoDB**: NoSQL database with auto-scaling
- **S3**: Object storage and static website hosting
- **CloudFront**: Global CDN
- **Cognito**: User authentication and authorization
- **SQS/SNS**: Message queuing and notifications
- **Step Functions**: Workflow orchestration
- **EventBridge**: Event-driven architecture
- **CloudWatch**: Comprehensive monitoring
- **X-Ray**: Distributed tracing

### Learning Objectives
- Implement serverless architecture patterns
- Build event-driven microservices
- Integrate multiple AWS services
- Implement authentication with AWS Cognito
- Create automated CI/CD pipelines for Lambda
- Monitor and optimize serverless applications
- Handle serverless security and compliance
- Implement cost optimization strategies

## Project Structure

```
week8_serverless_architecture/
├── README.md                          # This file
├── serverless.yml                     # Serverless Framework configuration
├── template.yaml                      # AWS SAM template
├── src/                              # Lambda function source code
│   ├── functions/                    # Individual Lambda functions
│   │   ├── blog-api/                # Blog API functions
│   │   │   ├── create-post.py       # Create blog post
│   │   │   ├── get-posts.py         # Get blog posts
│   │   │   ├── update-post.py       # Update blog post
│   │   │   └── delete-post.py       # Delete blog post
│   │   ├── ecommerce-api/           # E-commerce API functions
│   │   │   ├── create-product.py    # Create product
│   │   │   ├── get-products.py      # Get products
│   │   │   ├── process-order.py     # Process order
│   │   │   └── payment-webhook.py   # Payment webhook
│   │   ├── movie-api/               # Movie API functions
│   │   │   ├── get-recommendations.py # Get movie recommendations
│   │   │   ├── search-movies.py     # Search movies
│   │   │   └── rate-movie.py        # Rate movie
│   │   ├── chat-api/                # Chat API functions
│   │   │   ├── send-message.py      # Send message
│   │   │   ├── get-messages.py      # Get messages
│   │   │   └── websocket-handler.py # WebSocket handler
│   │   ├── auth/                    # Authentication functions
│   │   │   ├── register.py          # User registration
│   │   │   ├── login.py             # User login
│   │   │   ├── refresh-token.py     # Refresh JWT token
│   │   │   └── verify-token.py      # Verify JWT token
│   │   ├── file-processing/         # File processing functions
│   │   │   ├── image-resize.py      # Image resizing
│   │   │   ├── video-transcode.py   # Video transcoding
│   │   │   └── document-parser.py   # Document parsing
│   │   └── analytics/               # Analytics functions
│   │       ├── track-event.py       # Track user events
│   │       ├── generate-report.py   # Generate analytics reports
│   │       └── ml-prediction.py     # ML predictions
│   ├── layers/                      # Lambda layers
│   │   ├── common/                  # Common utilities layer
│   │   │   ├── python/
│   │   │   │   └── lib/
│   │   │   │       ├── auth.py      # Authentication utilities
│   │   │   │       ├── database.py  # Database utilities
│   │   │   │       ├── logger.py    # Logging utilities
│   │   │   │       └── responses.py # Response utilities
│   │   └── ml/                      # Machine learning layer
│   │       └── python/
│   │           └── lib/
│   │               ├── models.py    # ML models
│   │               └── preprocessing.py # Data preprocessing
│   ├── utils/                       # Utility modules
│   │   ├── decorators.py           # Function decorators
│   │   ├── validators.py           # Input validators
│   │   ├── exceptions.py           # Custom exceptions
│   │   └── constants.py            # Application constants
│   └── requirements.txt            # Python dependencies
├── infrastructure/                  # Infrastructure as Code
│   ├── cloudformation/             # CloudFormation templates
│   │   ├── cognito.yaml           # Cognito user pools
│   │   ├── dynamodb.yaml          # DynamoDB tables
│   │   ├── s3.yaml                # S3 buckets
│   │   ├── api-gateway.yaml       # API Gateway
│   │   └── monitoring.yaml        # CloudWatch resources
│   ├── terraform/                 # Terraform configurations
│   │   ├── main.tf               # Main configuration
│   │   ├── variables.tf          # Input variables
│   │   ├── outputs.tf            # Output values
│   │   └── modules/              # Terraform modules
│   └── cdk/                      # AWS CDK (optional)
├── frontend/                      # Frontend applications
│   ├── react-app/                # React.js frontend
│   │   ├── public/
│   │   ├── src/
│   │   │   ├── components/       # React components
│   │   │   ├── pages/           # Page components
│   │   │   ├── services/        # API services
│   │   │   ├── hooks/           # Custom React hooks
│   │   │   ├── context/         # React context
│   │   │   └── utils/           # Utility functions
│   │   ├── package.json
│   │   └── build/               # Built static files
│   └── mobile-app/              # React Native mobile app
├── tests/                        # Test suites
│   ├── unit/                    # Unit tests
│   │   ├── test_blog_api.py     # Blog API tests
│   │   ├── test_ecommerce_api.py # E-commerce API tests
│   │   ├── test_movie_api.py    # Movie API tests
│   │   └── test_chat_api.py     # Chat API tests
│   ├── integration/             # Integration tests
│   │   ├── test_api_gateway.py  # API Gateway tests
│   │   ├── test_cognito.py      # Cognito tests
│   │   └── test_workflows.py    # Step Functions tests
│   ├── e2e/                     # End-to-end tests
│   │   ├── test_user_journey.py # User journey tests
│   │   └── test_performance.py  # Performance tests
│   └── load/                    # Load testing
│       ├── artillery/           # Artillery load tests
│       └── locust/              # Locust load tests
├── docs/                         # Documentation
│   ├── api/                     # API documentation
│   │   ├── blog-api.md          # Blog API docs
│   │   ├── ecommerce-api.md     # E-commerce API docs
│   │   ├── movie-api.md         # Movie API docs
│   │   └── chat-api.md          # Chat API docs
│   ├── architecture.md          # System architecture
│   ├── deployment.md            # Deployment guide
│   ├── monitoring.md            # Monitoring guide
│   └── troubleshooting.md       # Troubleshooting guide
├── scripts/                      # Deployment and utility scripts
│   ├── deploy.sh                # Main deployment script
│   ├── build.sh                 # Build script
│   ├── test.sh                  # Test execution script
│   ├── package.sh               # Package Lambda functions
│   └── cleanup.sh               # Cleanup resources
├── monitoring/                   # Monitoring and observability
│   ├── dashboards/              # CloudWatch dashboards
│   ├── alarms/                  # CloudWatch alarms
│   ├── logs/                    # Log processing
│   └── metrics/                 # Custom metrics
├── events/                       # Event schemas and handlers
│   ├── schemas/                 # Event schemas
│   ├── handlers/                # Event handlers
│   └── triggers/                # Event triggers
└── config/                      # Configuration files
    ├── dev.json                 # Development config
    ├── staging.json             # Staging config
    ├── production.json          # Production config
    └── local.json               # Local development config
```

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   CloudFront    │    │   Route 53      │    │   AWS WAF       │
│     (CDN)       │    │    (DNS)        │    │ (Firewall)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                    API Gateway                                  │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │ Blog API    │ │E-commerce   │ │ Movie API   │ │ Chat API    ││
│  │ /blog/*     │ │ /shop/*     │ │ /movies/*   │ │ /chat/*     ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
└─────────────────────────────────────────────────────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                     AWS Lambda                                 │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │Blog         │ │E-commerce   │ │Movie        │ │Chat         ││
│  │Functions    │ │Functions    │ │Functions    │ │Functions    ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
└─────────────────────────────────────────────────────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                        Data Layer                              │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │ DynamoDB    │ │     S3      │ │ElastiCache  │ │   Cognito   ││
│  │(NoSQL DB)   │ │ (Storage)   │ │  (Cache)    │ │   (Auth)    ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
└─────────────────────────────────────────────────────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                   Event Processing                             │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐│
│  │ EventBridge │ │     SQS     │ │     SNS     │ │Step Functions│
│  │  (Events)   │ │  (Queue)    │ │(Notifications)│ │(Workflows)  ││
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

## Serverless Functions Implementation

### 1. Blog API Functions

#### Create Blog Post
```python
# src/functions/blog-api/create-post.py
import json
import boto3
import uuid
from datetime import datetime
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('BlogPosts')

def lambda_handler(event, context):
    """Create a new blog post"""
    try:
        # Parse request body
        body = json.loads(event['body'])
        
        # Validate required fields
        required_fields = ['title', 'content', 'author']
        for field in required_fields:
            if field not in body:
                return {
                    'statusCode': 400,
                    'headers': {'Content-Type': 'application/json'},
                    'body': json.dumps({'error': f'Missing required field: {field}'})
                }
        
        # Create blog post
        post_id = str(uuid.uuid4())
        timestamp = datetime.utcnow().isoformat()
        
        post = {
            'id': post_id,
            'title': body['title'],
            'content': body['content'],
            'author': body['author'],
            'created_at': timestamp,
            'updated_at': timestamp,
            'status': body.get('status', 'draft'),
            'tags': body.get('tags', []),
            'category': body.get('category', 'general')
        }
        
        # Save to DynamoDB
        table.put_item(Item=post)
        
        return {
            'statusCode': 201,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({
                'message': 'Blog post created successfully',
                'post': post
            })
        }
        
    except ClientError as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': str(e)})
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': 'Internal server error'})
        }
```

#### Get Blog Posts
```python
# src/functions/blog-api/get-posts.py
import json
import boto3
from boto3.dynamodb.conditions import Key
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('BlogPosts')

def lambda_handler(event, context):
    """Get blog posts with pagination and filtering"""
    try:
        # Parse query parameters
        query_params = event.get('queryStringParameters') or {}
        limit = int(query_params.get('limit', 10))
        status = query_params.get('status', 'published')
        category = query_params.get('category')
        author = query_params.get('author')
        
        # Build scan parameters
        scan_kwargs = {
            'Limit': limit,
            'FilterExpression': Key('status').eq(status)
        }
        
        # Add additional filters
        if category:
            scan_kwargs['FilterExpression'] &= Key('category').eq(category)
        if author:
            scan_kwargs['FilterExpression'] &= Key('author').eq(author)
        
        # Scan DynamoDB
        response = table.scan(**scan_kwargs)
        posts = response['Items']
        
        # Sort by created_at (newest first)
        posts.sort(key=lambda x: x['created_at'], reverse=True)
        
        return {
            'statusCode': 200,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({
                'posts': posts,
                'count': len(posts),
                'total': response.get('Count', 0)
            })
        }
        
    except ClientError as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': str(e)})
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': 'Internal server error'})
        }
```

### 2. E-commerce API Functions

#### Process Order
```python
# src/functions/ecommerce-api/process-order.py
import json
import boto3
import uuid
from datetime import datetime
from decimal import Decimal
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')
orders_table = dynamodb.Table('Orders')
products_table = dynamodb.Table('Products')
sqs = boto3.client('sqs')
sns = boto3.client('sns')

def lambda_handler(event, context):
    """Process a new order"""
    try:
        # Parse request body
        body = json.loads(event['body'])
        
        # Validate required fields
        required_fields = ['user_id', 'items', 'payment_info']
        for field in required_fields:
            if field not in body:
                return {
                    'statusCode': 400,
                    'headers': {'Content-Type': 'application/json'},
                    'body': json.dumps({'error': f'Missing required field: {field}'})
                }
        
        # Calculate order total and validate inventory
        total_amount = Decimal('0')
        order_items = []
        
        for item in body['items']:
            # Get product details
            product_response = products_table.get_item(
                Key={'id': item['product_id']}
            )
            
            if 'Item' not in product_response:
                return {
                    'statusCode': 404,
                    'headers': {'Content-Type': 'application/json'},
                    'body': json.dumps({'error': f'Product not found: {item["product_id"]}'})
                }
            
            product = product_response['Item']
            
            # Check inventory
            if product['stock'] < item['quantity']:
                return {
                    'statusCode': 400,
                    'headers': {'Content-Type': 'application/json'},
                    'body': json.dumps({'error': f'Insufficient stock for product: {product["name"]}'})
                }
            
            # Calculate item total
            item_total = Decimal(str(product['price'])) * item['quantity']
            total_amount += item_total
            
            order_items.append({
                'product_id': item['product_id'],
                'product_name': product['name'],
                'quantity': item['quantity'],
                'unit_price': product['price'],
                'total_price': float(item_total)
            })
        
        # Create order
        order_id = str(uuid.uuid4())
        timestamp = datetime.utcnow().isoformat()
        
        order = {
            'id': order_id,
            'user_id': body['user_id'],
            'items': order_items,
            'total_amount': float(total_amount),
            'status': 'processing',
            'payment_status': 'pending',
            'created_at': timestamp,
            'updated_at': timestamp,
            'shipping_address': body.get('shipping_address', {}),
            'billing_address': body.get('billing_address', {})
        }
        
        # Save order to DynamoDB
        orders_table.put_item(Item=order)
        
        # Send payment processing message to SQS
        payment_message = {
            'order_id': order_id,
            'amount': float(total_amount),
            'payment_info': body['payment_info']
        }
        
        sqs.send_message(
            QueueUrl=os.environ['PAYMENT_QUEUE_URL'],
            MessageBody=json.dumps(payment_message)
        )
        
        # Send order confirmation notification
        sns.publish(
            TopicArn=os.environ['ORDER_NOTIFICATIONS_TOPIC'],
            Message=json.dumps({
                'order_id': order_id,
                'user_id': body['user_id'],
                'total_amount': float(total_amount)
            }),
            Subject='New Order Received'
        )
        
        return {
            'statusCode': 201,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({
                'message': 'Order created successfully',
                'order_id': order_id,
                'total_amount': float(total_amount)
            })
        }
        
    except ClientError as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': str(e)})
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': 'Internal server error'})
        }
```

### 3. Authentication Functions

#### User Registration with Cognito
```python
# src/functions/auth/register.py
import json
import boto3
import os
from botocore.exceptions import ClientError

cognito = boto3.client('cognito-idp')

def lambda_handler(event, context):
    """Register a new user with AWS Cognito"""
    try:
        # Parse request body
        body = json.loads(event['body'])
        
        # Validate required fields
        required_fields = ['email', 'password', 'name']
        for field in required_fields:
            if field not in body:
                return {
                    'statusCode': 400,
                    'headers': {'Content-Type': 'application/json'},
                    'body': json.dumps({'error': f'Missing required field: {field}'})
                }
        
        # Register user with Cognito
        response = cognito.admin_create_user(
            UserPoolId=os.environ['COGNITO_USER_POOL_ID'],
            Username=body['email'],
            UserAttributes=[
                {'Name': 'email', 'Value': body['email']},
                {'Name': 'name', 'Value': body['name']},
                {'Name': 'email_verified', 'Value': 'true'}
            ],
            TemporaryPassword=body['password'],
            MessageAction='SUPPRESS'
        )
        
        # Set permanent password
        cognito.admin_set_user_password(
            UserPoolId=os.environ['COGNITO_USER_POOL_ID'],
            Username=body['email'],
            Password=body['password'],
            Permanent=True
        )
        
        return {
            'statusCode': 201,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({
                'message': 'User registered successfully',
                'user_id': response['User']['Username']
            })
        }
        
    except ClientError as e:
        error_code = e.response['Error']['Code']
        if error_code == 'UsernameExistsException':
            return {
                'statusCode': 409,
                'headers': {'Content-Type': 'application/json'},
                'body': json.dumps({'error': 'User already exists'})
            }
        else:
            return {
                'statusCode': 500,
                'headers': {'Content-Type': 'application/json'},
                'body': json.dumps({'error': str(e)})
            }
    except Exception as e:
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': 'Internal server error'})
        }
```

## Serverless Framework Configuration

```yaml
# serverless.yml
service: python-internship-serverless

frameworkVersion: '3'

provider:
  name: aws
  runtime: python3.11
  region: ${opt:region, 'us-east-1'}
  stage: ${opt:stage, 'dev'}
  memorySize: 512
  timeout: 30
  
  environment:
    STAGE: ${self:provider.stage}
    REGION: ${self:provider.region}
    COGNITO_USER_POOL_ID: ${self:custom.cognitoUserPoolId}
    BLOG_POSTS_TABLE: ${self:custom.blogPostsTable}
    PRODUCTS_TABLE: ${self:custom.productsTable}
    ORDERS_TABLE: ${self:custom.ordersTable}
    PAYMENT_QUEUE_URL: ${self:custom.paymentQueueUrl}
    ORDER_NOTIFICATIONS_TOPIC: ${self:custom.orderNotificationsTopic}
  
  iam:
    role:
      statements:
        - Effect: Allow
          Action:
            - dynamodb:Query
            - dynamodb:Scan
            - dynamodb:GetItem
            - dynamodb:PutItem
            - dynamodb:UpdateItem
            - dynamodb:DeleteItem
          Resource:
            - "arn:aws:dynamodb:${self:provider.region}:*:table/${self:custom.blogPostsTable}"
            - "arn:aws:dynamodb:${self:provider.region}:*:table/${self:custom.productsTable}"
            - "arn:aws:dynamodb:${self:provider.region}:*:table/${self:custom.ordersTable}"
        - Effect: Allow
          Action:
            - cognito-idp:AdminCreateUser
            - cognito-idp:AdminSetUserPassword
            - cognito-idp:AdminInitiateAuth
          Resource:
            - "arn:aws:cognito-idp:${self:provider.region}:*:userpool/*"
        - Effect: Allow
          Action:
            - sqs:SendMessage
            - sqs:ReceiveMessage
            - sqs:DeleteMessage
          Resource:
            - "arn:aws:sqs:${self:provider.region}:*:*"
        - Effect: Allow
          Action:
            - sns:Publish
          Resource:
            - "arn:aws:sns:${self:provider.region}:*:*"

custom:
  blogPostsTable: ${self:service}-${self:provider.stage}-blog-posts
  productsTable: ${self:service}-${self:provider.stage}-products
  ordersTable: ${self:service}-${self:provider.stage}-orders
  cognitoUserPoolId:
    Ref: CognitoUserPool
  paymentQueueUrl:
    Ref: PaymentQueue
  orderNotificationsTopic:
    Ref: OrderNotificationsTopic

functions:
  # Blog API Functions
  createBlogPost:
    handler: src/functions/blog-api/create-post.lambda_handler
    events:
      - http:
          path: blog/posts
          method: post
          cors: true
          authorizer: aws_iam
  
  getBlogPosts:
    handler: src/functions/blog-api/get-posts.lambda_handler
    events:
      - http:
          path: blog/posts
          method: get
          cors: true
  
  # E-commerce API Functions
  processOrder:
    handler: src/functions/ecommerce-api/process-order.lambda_handler
    events:
      - http:
          path: shop/orders
          method: post
          cors: true
          authorizer: aws_iam
  
  # Authentication Functions
  register:
    handler: src/functions/auth/register.lambda_handler
    events:
      - http:
          path: auth/register
          method: post
          cors: true
  
  login:
    handler: src/functions/auth/login.lambda_handler
    events:
      - http:
          path: auth/login
          method: post
          cors: true

resources:
  Resources:
    # DynamoDB Tables
    BlogPostsTable:
      Type: AWS::DynamoDB::Table
      Properties:
        TableName: ${self:custom.blogPostsTable}
        AttributeDefinitions:
          - AttributeName: id
            AttributeType: S
        KeySchema:
          - AttributeName: id
            KeyType: HASH
        BillingMode: PAY_PER_REQUEST
        StreamSpecification:
          StreamViewType: NEW_AND_OLD_IMAGES
    
    # Cognito User Pool
    CognitoUserPool:
      Type: AWS::Cognito::UserPool
      Properties:
        UserPoolName: ${self:service}-${self:provider.stage}-user-pool
        UsernameAttributes:
          - email
        AutoVerifiedAttributes:
          - email
        Policies:
          PasswordPolicy:
            MinimumLength: 8
            RequireUppercase: true
            RequireLowercase: true
            RequireNumbers: true
            RequireSymbols: false
    
    # SQS Queue
    PaymentQueue:
      Type: AWS::SQS::Queue
      Properties:
        QueueName: ${self:service}-${self:provider.stage}-payment-queue
        VisibilityTimeoutSeconds: 120
        MessageRetentionPeriod: 1209600
    
    # SNS Topic
    OrderNotificationsTopic:
      Type: AWS::SNS::Topic
      Properties:
        TopicName: ${self:service}-${self:provider.stage}-order-notifications

plugins:
  - serverless-python-requirements
  - serverless-offline
```

## Deployment Instructions

### Prerequisites
1. **AWS CLI**: Configure with appropriate credentials
2. **Serverless Framework**: Install globally (`npm install -g serverless`)
3. **Python 3.11**: Required runtime
4. **Node.js**: For Serverless Framework

### Local Development
```bash
# Install dependencies
npm install
pip install -r src/requirements.txt

# Start local development server
serverless offline start

# Run tests
python -m pytest tests/

# Deploy to development
serverless deploy --stage dev

# Deploy to production
serverless deploy --stage production
```

### Environment Configuration
```bash
# Development
export AWS_PROFILE=development
export STAGE=dev

# Production
export AWS_PROFILE=production
export STAGE=production
```

## Testing Strategy

### Unit Tests
```python
# tests/unit/test_blog_api.py
import pytest
import json
from moto import mock_dynamodb
from src.functions.blog_api.create_post import lambda_handler

@mock_dynamodb
def test_create_blog_post():
    # Test blog post creation
    event = {
        'body': json.dumps({
            'title': 'Test Post',
            'content': 'Test content',
            'author': 'test@example.com'
        })
    }
    
    response = lambda_handler(event, {})
    
    assert response['statusCode'] == 201
    body = json.loads(response['body'])
    assert 'post' in body
    assert body['post']['title'] == 'Test Post'
```

### Integration Tests
```python
# tests/integration/test_api_gateway.py
import requests
import pytest

class TestAPIGateway:
    def test_blog_post_creation_flow(self):
        # Test complete blog post creation flow
        base_url = "https://your-api-gateway-url.amazonaws.com"
        
        # Create post
        response = requests.post(
            f"{base_url}/blog/posts",
            json={
                'title': 'Integration Test Post',
                'content': 'Test content',
                'author': 'test@example.com'
            }
        )
        
        assert response.status_code == 201
        post_data = response.json()
        post_id = post_data['post']['id']
        
        # Retrieve post
        response = requests.get(f"{base_url}/blog/posts")
        assert response.status_code == 200
        
        posts = response.json()['posts']
        assert any(post['id'] == post_id for post in posts)
```

## Monitoring and Observability

### CloudWatch Dashboards
```json
{
  "widgets": [
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["AWS/Lambda", "Duration", "FunctionName", "createBlogPost"],
          [".", "Errors", ".", "."],
          [".", "Invocations", ".", "."]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "Blog API Lambda Metrics"
      }
    },
    {
      "type": "log",
      "properties": {
        "query": "SOURCE '/aws/lambda/createBlogPost'\n| fields @timestamp, @message\n| sort @timestamp desc\n| limit 100",
        "region": "us-east-1",
        "title": "Recent Lambda Logs"
      }
    }
  ]
}
```

### X-Ray Tracing
```python
# src/utils/decorators.py
from aws_xray_sdk.core import xray_recorder
from functools import wraps

def xray_trace(name):
    """Decorator for X-Ray tracing"""
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            with xray_recorder.in_subsegment(name):
                return func(*args, **kwargs)
        return wrapper
    return decorator

# Usage in Lambda functions
@xray_trace('blog_post_creation')
def create_blog_post(post_data):
    # Function implementation
    pass
```

## Cost Optimization

### Lambda Function Optimization
- Use appropriate memory allocation
- Implement connection pooling
- Cache frequently accessed data
- Optimize cold start times

### DynamoDB Optimization
- Use on-demand billing for variable workloads
- Implement proper indexing strategies
- Use DynamoDB Accelerator (DAX) for hot data
- Archive old data to S3

### API Gateway Optimization
- Enable caching for GET requests
- Use request/response transformations efficiently
- Implement proper throttling

This comprehensive Week 8 serverless architecture completes the entire 8-week Python internship program, providing a complete progression from basic Django APIs to advanced serverless, cloud-native applications with full monitoring, security, and scalability features.