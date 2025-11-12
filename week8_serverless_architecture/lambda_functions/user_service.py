import json
import boto3
import os
import logging
from typing import Dict, Any

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Initialize DynamoDB client
dynamodb = boto3.resource('dynamodb',
    endpoint_url='http://localhost:4566' if os.environ.get('AWS_SAM_LOCAL') else None
)
users_table = dynamodb.Table('users')

def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Handle user-related operations through API Gateway
    """
    logger.info(f'Event: {json.dumps(event)}')
    
    http_method = event.get('httpMethod', '')
    path = event.get('path', '')
    
    try:
        if http_method == 'POST' and path == '/users':
            return create_user(event)
        elif http_method == 'GET' and path == '/users':
            return get_users()
        elif http_method == 'GET' and path.startswith('/users/'):
            user_id = path.split('/')[-1]
            return get_user(user_id)
        elif http_method == 'PUT' and path.startswith('/users/'):
            user_id = path.split('/')[-1]
            return update_user(user_id, event)
        elif http_method == 'DELETE' and path.startswith('/users/'):
            user_id = path.split('/')[-1]
            return delete_user(user_id)
        else:
            return {
                'statusCode': 400,
                'body': json.dumps({'error': 'Invalid request method or path'})
            }
    except Exception as e:
        logger.error(f'Error: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Internal server error'})
        }

def create_user(event: Dict[str, Any]) -> Dict[str, Any]:
    """Create a new user"""
    try:
        body = json.loads(event['body'])
        user_id = body.get('user_id')
        
        if not user_id:
            return {
                'statusCode': 400,
                'body': json.dumps({'error': 'user_id is required'})
            }
        
        users_table.put_item(Item=body)
        
        return {
            'statusCode': 201,
            'body': json.dumps({'message': 'User created successfully', 'user': body})
        }
    except Exception as e:
        logger.error(f'Error creating user: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Could not create user'})
        }

def get_users() -> Dict[str, Any]:
    """Get all users"""
    try:
        response = users_table.scan()
        users = response.get('Items', [])
        
        return {
            'statusCode': 200,
            'body': json.dumps({'users': users})
        }
    except Exception as e:
        logger.error(f'Error getting users: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Could not retrieve users'})
        }

def get_user(user_id: str) -> Dict[str, Any]:
    """Get a specific user"""
    try:
        response = users_table.get_item(Key={'user_id': user_id})
        user = response.get('Item')
        
        if not user:
            return {
                'statusCode': 404,
                'body': json.dumps({'error': 'User not found'})
            }
        
        return {
            'statusCode': 200,
            'body': json.dumps({'user': user})
        }
    except Exception as e:
        logger.error(f'Error getting user: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Could not retrieve user'})
        }

def update_user(user_id: str, event: Dict[str, Any]) -> Dict[str, Any]:
    """Update a user"""
    try:
        body = json.loads(event['body'])
        body['user_id'] = user_id
        
        users_table.put_item(Item=body)
        
        return {
            'statusCode': 200,
            'body': json.dumps({'message': 'User updated successfully', 'user': body})
        }
    except Exception as e:
        logger.error(f'Error updating user: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Could not update user'})
        }

def delete_user(user_id: str) -> Dict[str, Any]:
    """Delete a user"""
    try:
        users_table.delete_item(Key={'user_id': user_id})
        
        return {
            'statusCode': 204,
            'body': ''
        }
    except Exception as e:
        logger.error(f'Error deleting user: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Could not delete user'})
        }
