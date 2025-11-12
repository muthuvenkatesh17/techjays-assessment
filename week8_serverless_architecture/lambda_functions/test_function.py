import json

def handler(event, context):
    try:
        # If event is a string, try to parse it as JSON
        if isinstance(event, str):
            event = json.loads(event)
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Hello from Lambda!',
                'event': event
            })
        }
    except Exception as e:
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Hello from Lambda!',
                'error': str(e),
                'event_type': str(type(event)),
                'event': str(event)
            })
        }
