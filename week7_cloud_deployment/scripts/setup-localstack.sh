#!/bin/bash

# Setup LocalStack environment
echo "Setting up LocalStack environment..."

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

# Create VPC
echo "Creating VPC..."
VPC_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-vpc \
    --cidr-block 10.0.0.0/16 \
    --query 'Vpc.VpcId' \
    --output text)

# Create Subnets
echo "Creating Subnets..."
PUBLIC_SUBNET=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-subnet \
    --vpc-id $VPC_ID \
    --cidr-block 10.0.1.0/24 \
    --query 'Subnet.SubnetId' \
    --output text)

PRIVATE_SUBNET=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-subnet \
    --vpc-id $VPC_ID \
    --cidr-block 10.0.2.0/24 \
    --query 'Subnet.SubnetId' \
    --output text)

# Create Internet Gateway
echo "Creating Internet Gateway..."
IGW_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-internet-gateway \
    --query 'InternetGateway.InternetGatewayId' \
    --output text)

aws --endpoint-url=http://localhost:4566 --profile localstack ec2 attach-internet-gateway \
    --vpc-id $VPC_ID \
    --internet-gateway-id $IGW_ID

# Create Route Table
echo "Creating Route Table..."
ROUTE_TABLE_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-route-table \
    --vpc-id $VPC_ID \
    --query 'RouteTable.RouteTableId' \
    --output text)

aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-route \
    --route-table-id $ROUTE_TABLE_ID \
    --destination-cidr-block 0.0.0.0/0 \
    --gateway-id $IGW_ID

aws --endpoint-url=http://localhost:4566 --profile localstack ec2 associate-route-table \
    --subnet-id $PUBLIC_SUBNET \
    --route-table-id $ROUTE_TABLE_ID

# Create Security Groups
echo "Creating Security Groups..."
SG_ID=$(aws --endpoint-url=http://localhost:4566 --profile localstack ec2 create-security-group \
    --group-name MySecurityGroup \
    --description "My security group" \
    --vpc-id $VPC_ID \
    --query 'GroupId' \
    --output text)

# Allow inbound HTTP traffic
aws --endpoint-url=http://localhost:4566 --profile localstack ec2 authorize-security-group-ingress \
    --group-id $SG_ID \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0

# Create S3 Bucket
echo "Creating S3 Bucket..."
aws --endpoint-url=http://localhost:4566 --profile localstack s3 mb s3://my-application-bucket

# Create RDS Instance
echo "Creating RDS Instance..."
aws --endpoint-url=http://localhost:4566 --profile localstack rds create-db-instance \
    --db-instance-identifier my-database \
    --db-instance-class db.t2.micro \
    --engine postgres \
    --master-username postgres \
    --master-user-password postgres

# Create ECS Cluster
echo "Creating ECS Cluster..."
aws --endpoint-url=http://localhost:4566 --profile localstack ecs create-cluster \
    --cluster-name my-application-cluster

echo "LocalStack environment setup complete!"
echo "VPC ID: $VPC_ID"
echo "Public Subnet ID: $PUBLIC_SUBNET"
echo "Private Subnet ID: $PRIVATE_SUBNET"
echo "Security Group ID: $SG_ID"
