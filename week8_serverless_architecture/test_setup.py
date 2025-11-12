import boto3
import json
import time
import requests
from botocore.config import Config

def create_local_session():
    return boto3.Session(
        aws_access_key_id='test',
        aws_secret_access_key='test',
        region_name='us-east-1'
    )

def get_client(service):
    config = Config(
        retries={'max_attempts': 0},
        connect_timeout=5,
        read_timeout=5
    )
    return boto3.client(
        service,
        endpoint_url='http://localhost:4566',
        aws_access_key_id='test',
        aws_secret_access_key='test',
        region_name='us-east-1',
        config=config
    )

def test_setup():
    print("\n=== Testing LocalStack Setup ===\n")
    
    # Test DynamoDB
    print("Testing DynamoDB...")
    try:
        dynamodb = get_client('dynamodb')
        # Create users table
        dynamodb.create_table(
            TableName='users',
            KeySchema=[{'AttributeName': 'user_id', 'KeyType': 'HASH'}],
            AttributeDefinitions=[{'AttributeName': 'user_id', 'AttributeType': 'S'}],
            BillingMode='PAY_PER_REQUEST'
        )
        print("✓ DynamoDB table 'users' created successfully")
    except Exception as e:
        if 'ResourceInUseException' in str(e):
            print("✓ DynamoDB table 'users' already exists")
        else:
            print(f"✗ DynamoDB Error: {str(e)}")

    # Test Lambda
    print("\nTesting Lambda...")
    try:
        lambda_client = get_client('lambda')
        functions = lambda_client.list_functions()
        print("✓ Lambda service is accessible")
        print(f"  Found {len(functions['Functions'])} Lambda functions")
    except Exception as e:
        print(f"✗ Lambda Error: {str(e)}")

    # Test API Gateway
    print("\nTesting API Gateway...")
    try:
        apigateway = get_client('apigateway')
        apis = apigateway.get_rest_apis()
        print("✓ API Gateway service is accessible")
        print(f"  Found {len(apis['items'])} APIs")
    except Exception as e:
        print(f"✗ API Gateway Error: {str(e)}")

    # Insert test data
    print("\nInserting test data...")
    try:
        dynamodb.put_item(
            TableName='users',
            Item={
                'user_id': {'S': 'test1'},
                'name': {'S': 'Test User'},
                'email': {'S': 'test@example.com'}
            }
        )
        print("✓ Test user inserted successfully")
    except Exception as e:
        print(f"✗ Data Insert Error: {str(e)}")

    # Read test data
    print("\nReading test data...")
    try:
        response = dynamodb.get_item(
            TableName='users',
            Key={'user_id': {'S': 'test1'}}
        )
        if 'Item' in response:
            print("✓ Test user retrieved successfully")
            print("  User data:", json.dumps(response['Item'], indent=2))
        else:
            print("✗ Test user not found")
    except Exception as e:
        print(f"✗ Data Read Error: {str(e)}")

if __name__ == '__main__':
    # Wait for LocalStack to be ready
    print("Waiting for LocalStack to be ready...")
    time.sleep(10)
    test_setup()
