# Week 4: FastAPI Real-time Chat & Fraud Detection API

## Project Overview
Advanced FastAPI application featuring real-time chat with WebSockets and machine learning-powered fraud detection system.

### Key Features

#### Real-time Chat Application
- **WebSocket Communication**: Bidirectional real-time messaging
- **Connection Management**: User presence, connection tracking
- **Chat Rooms**: Multiple room support with join/leave functionality
- **Message Broadcasting**: Real-time message distribution
- **Message History**: Persistent chat history storage
- **Online Users**: Live user presence indicators
- **Private Messaging**: Direct user-to-user communication
- **File Sharing**: Image and document sharing capabilities

#### Fraud Detection System
- **Machine Learning Model**: Transaction fraud detection
- **Feature Engineering**: Advanced feature extraction
- **Real-time Scoring**: Instant fraud probability calculation
- **Risk Assessment**: Multi-level risk categorization
- **Alert System**: Automated fraud alerts
- **Monitoring Dashboard**: Fraud statistics and trends
- **Model Retraining**: Continuous learning capabilities

#### Advanced Features
- **Background Tasks**: Async task processing with Celery
- **WebSocket Authentication**: Secure WebSocket connections
- **Rate Limiting**: Connection and message rate limiting
- **Caching**: Redis-based caching for performance
- **File Upload**: Async file handling
- **Notifications**: Real-time notification system

## Project Structure

```
week4_fastapi_realtime/
├── main.py                          # FastAPI application entry
├── requirements.txt                 # Dependencies
├── database.py                      # Database configuration
├── redis_client.py                  # Redis connection
├── chat/                           # Chat application
│   ├── __init__.py
│   ├── websocket_manager.py        # WebSocket connection management
│   ├── models.py                   # Chat models (Room, Message)
│   ├── schemas.py                  # Pydantic schemas
│   ├── router.py                   # Chat endpoints
│   └── handlers.py                 # Message handlers
├── fraud_detection/                # Fraud detection system
│   ├── __init__.py
│   ├── models.py                   # Transaction models
│   ├── schemas.py                  # Fraud detection schemas
│   ├── ml_model.py                 # Machine learning model
│   ├── feature_engineering.py     # Feature extraction
│   ├── router.py                   # Fraud API endpoints
│   └── training.py                 # Model training pipeline
├── auth/                           # Authentication
│   ├── __init__.py
│   ├── models.py                   # User models
│   ├── schemas.py                  # Auth schemas
│   ├── router.py                   # Auth endpoints
│   └── dependencies.py            # Auth dependencies
├── background_tasks/               # Background processing
│   ├── __init__.py
│   ├── celery_app.py              # Celery configuration
│   ├── email_service.py           # Email notifications
│   ├── notification_service.py    # Push notifications
│   └── fraud_monitoring.py        # Fraud monitoring tasks
├── utils/                          # Utilities
│   ├── __init__.py
│   ├── security.py                # Security utilities
│   ├── file_handler.py            # File upload handling
│   └── rate_limiter.py            # Rate limiting
├── ml/                            # Machine learning
│   ├── __init__.py
│   ├── fraud_model.pkl            # Trained model
│   ├── feature_scaler.pkl         # Feature scaler
│   └── model_metrics.json         # Model performance
├── static/                        # Static files
│   ├── chat.html                  # Chat interface
│   ├── chat.js                    # Chat JavaScript
│   ├── style.css                  # Styles
│   └── fraud_dashboard.html       # Fraud dashboard
└── tests/                         # Test suite
    ├── test_chat.py               # Chat tests
    ├── test_fraud.py              # Fraud detection tests
    └── test_websockets.py         # WebSocket tests
```

## API Endpoints

### Authentication
- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `POST /auth/refresh` - Refresh token
- `GET /auth/me` - Get current user
- `POST /auth/logout` - User logout

### Real-time Chat
- `WebSocket /ws/chat/{room_id}` - Chat room WebSocket
- `WebSocket /ws/private/{user_id}` - Private chat WebSocket
- `GET /chat/rooms` - List chat rooms
- `POST /chat/rooms` - Create chat room
- `GET /chat/rooms/{room_id}/messages` - Get chat history
- `POST /chat/rooms/{room_id}/join` - Join chat room
- `POST /chat/rooms/{room_id}/leave` - Leave chat room
- `GET /chat/online-users` - Get online users
- `POST /chat/upload` - Upload file to chat

### Fraud Detection
- `POST /fraud/detect` - Analyze transaction for fraud
- `POST /fraud/transactions` - Submit transaction data
- `GET /fraud/transactions/{id}` - Get transaction details
- `PUT /fraud/transactions/{id}/review` - Review fraud case
- `GET /fraud/dashboard` - Fraud detection dashboard
- `POST /fraud/retrain` - Retrain ML model
- `GET /fraud/model/metrics` - Model performance metrics
- `GET /fraud/alerts` - Get fraud alerts

### File Management
- `POST /files/upload` - Upload files
- `GET /files/{file_id}` - Download file
- `DELETE /files/{file_id}` - Delete file

## Setup Instructions

### 1. Environment Setup
```bash
# Create virtual environment
python -m venv venv
venv\Scripts\activate  # Windows

# Install dependencies
pip install -r requirements.txt
```

### 2. Redis Setup
```bash
# Windows (using Chocolatey)
choco install redis-64

# Or download from: https://github.com/microsoftarchive/redis/releases
# Start Redis server
redis-server
```

### 3. Database Setup
```bash
# Initialize database
alembic init alembic
alembic revision --autogenerate -m "Initial migration"
alembic upgrade head
```

### 4. Run Application
```bash
# Start main application
uvicorn main:app --reload

# Start Celery worker (in separate terminal)
celery -A background_tasks.celery_app worker --loglevel=info

# Start Celery beat (for scheduled tasks)
celery -A background_tasks.celery_app beat --loglevel=info
```

### 5. Access Applications
- **API Documentation**: http://localhost:8000/docs
- **Chat Interface**: http://localhost:8000/static/chat.html
- **Fraud Dashboard**: http://localhost:8000/static/fraud_dashboard.html

## Testing Examples

### 1. WebSocket Chat Testing
```javascript
// Connect to chat room
const socket = new WebSocket('ws://localhost:8000/ws/chat/room1?token=YOUR_JWT_TOKEN');

// Send message
socket.send(JSON.stringify({
    type: 'message',
    content: 'Hello everyone!',
    room_id: 'room1'
}));

// Receive messages
socket.onmessage = function(event) {
    const data = JSON.parse(event.data);
    console.log('Received:', data);
};
```

### 2. Fraud Detection Testing
```bash
# Test fraud detection
curl -X POST "http://localhost:8000/fraud/detect" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "transaction_id": "tx_12345",
    "amount": 1500.00,
    "merchant": "Online Store",
    "location": "New York",
    "time_of_day": 14,
    "user_id": "user_123",
    "payment_method": "credit_card"
  }'
```

### 3. File Upload Testing
```bash
# Upload file
curl -X POST "http://localhost:8000/chat/upload" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "file=@image.jpg" \
  -F "room_id=room1"
```

## Machine Learning Features

### Fraud Detection Model
- **Algorithm**: Random Forest / XGBoost
- **Features**: Transaction amount, location, time, user behavior
- **Training Data**: Historical transaction data with fraud labels
- **Performance**: 95%+ accuracy, low false positive rate
- **Real-time Scoring**: <100ms response time

### Feature Engineering
- Transaction velocity (transactions per hour)
- Amount deviation from user average
- Geographic risk score
- Time-based risk factors
- Merchant category analysis
- User behavior patterns

### Model Monitoring
- Drift detection
- Performance metrics tracking
- Automated retraining triggers
- A/B testing capabilities

## WebSocket Features

### Connection Management
- User authentication via JWT
- Connection pooling and cleanup
- Heartbeat/ping-pong for connection health
- Graceful connection handling

### Message Types
- Text messages
- File sharing
- Typing indicators
- User join/leave notifications
- System announcements

### Room Features
- Public and private rooms
- Room capacity limits
- Moderation capabilities
- Message history persistence

## Background Tasks

### Celery Tasks
- Email notifications for fraud alerts
- Periodic model retraining
- Data cleanup and archiving
- Report generation
- Batch processing

### Task Monitoring
- Task status tracking
- Error handling and retries
- Task result storage
- Performance monitoring

## Security Features

### WebSocket Security
- JWT token authentication
- Rate limiting per connection
- Message validation
- XSS protection

### API Security
- Request validation
- SQL injection prevention
- Rate limiting
- CORS configuration
- Input sanitization

This project demonstrates advanced FastAPI features including real-time communication, machine learning integration, background task processing, and production-ready architecture patterns.