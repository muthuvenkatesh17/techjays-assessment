#!/bin/bash

# Setup LocalStack for serverless development
echo "Setting up LocalStack for serverless development..."

# Install LocalStack if not already installed
if ! command -v localstack &> /dev/null; then
    echo "Installing LocalStack..."
    pip install localstack
fi

# Start LocalStack
echo "Starting LocalStack..."
localstack start &

# Wait for LocalStack to be ready
echo "Waiting for LocalStack to be ready..."
sleep 10

# Configure AWS CLI for LocalStack
echo "Configuring AWS CLI for LocalStack..."
aws configure set aws_access_key_id "test" --profile localstack
aws configure set aws_secret_access_key "test" --profile localstack
aws configure set region "us-east-1" --profile localstack
aws configure set output "json" --profile localstack

# Create DynamoDB Tables
echo "Creating DynamoDB tables..."
aws --endpoint-url=http://localhost:4566 --profile localstack dynamodb create-table \
    --table-name serverless-ecommerce-users \
    --attribute-definitions AttributeName=user_id,AttributeType=S \
    --key-schema AttributeName=user_id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

aws --endpoint-url=http://localhost:4566 --profile localstack dynamodb create-table \
    --table-name serverless-ecommerce-products \
    --attribute-definitions AttributeName=product_id,AttributeType=S \
    --key-schema AttributeName=product_id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

aws --endpoint-url=http://localhost:4566 --profile localstack dynamodb create-table \
    --table-name serverless-ecommerce-orders \
    --attribute-definitions AttributeName=order_id,AttributeType=S \
    --key-schema AttributeName=order_id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

# Create S3 Bucket for Frontend
echo "Creating S3 bucket for frontend..."
aws --endpoint-url=http://localhost:4566 --profile localstack s3 mb s3://serverless-ecommerce-frontend

# Create Lambda Functions
echo "Creating Lambda functions..."
cd lambda_functions

# Create ZIP files for Lambda functions
zip -r user_service.zip user_service.py
zip -r product_service.zip product_service.py
zip -r order_service.zip order_service.py

# Create Lambda functions
aws --endpoint-url=http://localhost:4566 --profile localstack lambda create-function \
    --function-name user-service \
    --runtime python3.9 \
    --handler user_service.handler \
    --zip-file fileb://user_service.zip \
    --role arn:aws:iam::000000000000:role/lambda-role

aws --endpoint-url=http://localhost:4566 --profile localstack lambda create-function \
    --function-name product-service \
    --runtime python3.9 \
    --handler product_service.handler \
    --zip-file fileb://product_service.zip \
    --role arn:aws:iam::000000000000:role/lambda-role

aws --endpoint-url=http://localhost:4566 --profile localstack lambda create-function \
    --function-name order-service \
    --runtime python3.9 \
    --handler order_service.handler \
    --zip-file fileb://order_service.zip \
    --role arn:aws:iam::000000000000:role/lambda-role

cd ..

# Create API Gateway
echo "Creating API Gateway..."
API_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack apigateway create-rest-api \
    --name serverless-ecommerce \
    --query 'id' \
    --output text)

# Get root resource ID
ROOT_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack apigateway get-resources \
    --rest-api-id $API_ID \
    --query 'items[0].id' \
    --output text)

# Create resources and methods for users
USERS_RESOURCE=$(aws --endpoint-url=http://localhost:4566 --profile localstack apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $ROOT_ID \
    --path-part "users" \
    --query 'id' \
    --output text)

# Create methods for users
aws --endpoint-url=http://localhost:4566 --profile localstack apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $USERS_RESOURCE \
    --http-method POST \
    --authorization-type NONE

aws --endpoint-url=http://localhost:4566 --profile localstack apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $USERS_RESOURCE \
    --http-method GET \
    --authorization-type NONE

# Deploy API
aws --endpoint-url=http://localhost:4566 --profile localstack apigateway create-deployment \
    --rest-api-id $API_ID \
    --stage-name dev

echo "LocalStack serverless environment setup complete!"
echo "API Gateway endpoint: http://localhost:4566/restapis/$API_ID/dev/_user_request_"
