from fastapi import FastAPI, WebSocket, WebSocketDisconnect, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import HTMLResponse
import json
import asyncio

# Import routers
from chat.router import router as chat_router
from fraud_detection.router import router as fraud_router
from auth.router import router as auth_router

# Import WebSocket manager
from chat.websocket_manager import WebSocketManager

# Import database initialization
from database import create_tables

app = FastAPI(
    title="Real-time Chat & Fraud Detection API",
    description="Advanced FastAPI application with WebSocket chat and ML fraud detection",
    version="2.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount static files
app.mount("/static", StaticFiles(directory="static"), name="static")

# WebSocket Manager
websocket_manager = WebSocketManager()

# Include routers
app.include_router(auth_router, prefix="/auth", tags=["Authentication"])
app.include_router(chat_router, prefix="/chat", tags=["Chat"])
app.include_router(fraud_router, prefix="/fraud", tags=["Fraud Detection"])


@app.on_event("startup")
async def startup_event():
    """Initialize database and services on startup"""
    await create_tables()
    print("🚀 Real-time Chat & Fraud Detection API started!")
    print("📱 Chat Interface: http://localhost:8000/static/chat.html")
    print("📊 Fraud Dashboard: http://localhost:8000/static/fraud_dashboard.html")


@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Real-time Chat & Fraud Detection API",
        "version": "2.0.0",
        "features": [
            "Real-time WebSocket Chat",
            "ML-powered Fraud Detection", 
            "Background Task Processing",
            "File Upload & Sharing",
            "User Authentication",
            "Rate Limiting & Security"
        ],
        "endpoints": {
            "chat_interface": "/static/chat.html",
            "fraud_dashboard": "/static/fraud_dashboard.html",
            "api_docs": "/docs",
            "websocket_chat": "/ws/chat/{room_id}",
            "fraud_detection": "/fraud/detect"
        }
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "chat-fraud-api",
        "websocket_connections": len(websocket_manager.active_connections),
        "version": "2.0.0"
    }


# WebSocket endpoint for chat rooms
@app.websocket("/ws/chat/{room_id}")
async def websocket_chat_endpoint(websocket: WebSocket, room_id: str, token: str = None):
    """WebSocket endpoint for chat room communication"""
    try:
        # Authenticate user (simplified for demo)
        user_id = f"user_{len(websocket_manager.active_connections) + 1}"
        
        await websocket_manager.connect(websocket, room_id, user_id)
        
        # Notify room about new user
        await websocket_manager.broadcast_to_room(
            room_id,
            {
                "type": "user_joined",
                "user_id": user_id,
                "message": f"User {user_id} joined the room",
                "timestamp": asyncio.get_event_loop().time()
            }
        )
        
        while True:
            # Receive message from client
            data = await websocket.receive_text()
            message_data = json.loads(data)
            
            # Process different message types
            if message_data.get("type") == "message":
                # Broadcast chat message
                broadcast_data = {
                    "type": "message",
                    "user_id": user_id,
                    "content": message_data.get("content"),
                    "room_id": room_id,
                    "timestamp": asyncio.get_event_loop().time()
                }
                await websocket_manager.broadcast_to_room(room_id, broadcast_data)
                
            elif message_data.get("type") == "typing":
                # Broadcast typing indicator
                typing_data = {
                    "type": "typing",
                    "user_id": user_id,
                    "room_id": room_id,
                    "is_typing": message_data.get("is_typing", True)
                }
                await websocket_manager.broadcast_to_room(room_id, typing_data, exclude_user=user_id)
                
    except WebSocketDisconnect:
        # Handle user disconnect
        websocket_manager.disconnect(websocket, room_id, user_id)
        await websocket_manager.broadcast_to_room(
            room_id,
            {
                "type": "user_left",
                "user_id": user_id,
                "message": f"User {user_id} left the room",
                "timestamp": asyncio.get_event_loop().time()
            }
        )
    except Exception as e:
        print(f"WebSocket error: {e}")
        await websocket.close()


# WebSocket endpoint for private chat
@app.websocket("/ws/private/{target_user_id}")
async def websocket_private_chat(websocket: WebSocket, target_user_id: str, token: str = None):
    """WebSocket endpoint for private messaging"""
    try:
        # Authenticate user
        user_id = f"user_{len(websocket_manager.active_connections) + 1}"
        
        await websocket_manager.connect_private(websocket, user_id, target_user_id)
        
        while True:
            data = await websocket.receive_text()
            message_data = json.loads(data)
            
            # Send private message
            private_message = {
                "type": "private_message",
                "from_user": user_id,
                "to_user": target_user_id,
                "content": message_data.get("content"),
                "timestamp": asyncio.get_event_loop().time()
            }
            
            await websocket_manager.send_private_message(user_id, target_user_id, private_message)
            
    except WebSocketDisconnect:
        websocket_manager.disconnect_private(websocket, user_id, target_user_id)
    except Exception as e:
        print(f"Private chat error: {e}")
        await websocket.close()


@app.get("/chat-demo", response_class=HTMLResponse)
async def get_chat_demo():
    """Simple chat demo page"""
    return """
    <!DOCTYPE html>
    <html>
    <head>
        <title>Chat Demo</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 20px; }
            #messages { border: 1px solid #ccc; height: 300px; overflow-y: scroll; padding: 10px; margin: 10px 0; }
            #messageInput { width: 70%; padding: 10px; }
            #sendButton { padding: 10px 20px; }
            .message { margin: 5px 0; padding: 5px; background-color: #f0f0f0; border-radius: 5px; }
            .user-joined, .user-left { color: #666; font-style: italic; }
        </style>
    </head>
    <body>
        <h1>Real-time Chat Demo</h1>
        <div>
            <label for="roomInput">Room ID:</label>
            <input type="text" id="roomInput" value="room1" />
            <button onclick="connectToRoom()">Connect</button>
            <button onclick="disconnect()">Disconnect</button>
        </div>
        <div id="messages"></div>
        <div>
            <input type="text" id="messageInput" placeholder="Type your message..." onkeypress="handleKeyPress(event)" />
            <button id="sendButton" onclick="sendMessage()">Send</button>
        </div>
        
        <script>
            let socket = null;
            let currentRoom = null;
            
            function connectToRoom() {
                const roomId = document.getElementById('roomInput').value;
                if (socket) {
                    socket.close();
                }
                
                socket = new WebSocket(`ws://localhost:8000/ws/chat/${roomId}`);
                currentRoom = roomId;
                
                socket.onopen = function(event) {
                    addMessage('Connected to room: ' + roomId, 'system');
                };
                
                socket.onmessage = function(event) {
                    const data = JSON.parse(event.data);
                    if (data.type === 'message') {
                        addMessage(`${data.user_id}: ${data.content}`, 'message');
                    } else if (data.type === 'user_joined') {
                        addMessage(data.message, 'user-joined');
                    } else if (data.type === 'user_left') {
                        addMessage(data.message, 'user-left');
                    }
                };
                
                socket.onclose = function(event) {
                    addMessage('Disconnected from chat', 'system');
                };
                
                socket.onerror = function(error) {
                    addMessage('Connection error: ' + error, 'error');
                };
            }
            
            function disconnect() {
                if (socket) {
                    socket.close();
                    socket = null;
                    currentRoom = null;
                }
            }
            
            function sendMessage() {
                const input = document.getElementById('messageInput');
                const message = input.value.trim();
                
                if (message && socket && socket.readyState === WebSocket.OPEN) {
                    socket.send(JSON.stringify({
                        type: 'message',
                        content: message,
                        room_id: currentRoom
                    }));
                    input.value = '';
                }
            }
            
            function addMessage(content, className = '') {
                const messagesDiv = document.getElementById('messages');
                const messageDiv = document.createElement('div');
                messageDiv.className = `message ${className}`;
                messageDiv.textContent = content;
                messagesDiv.appendChild(messageDiv);
                messagesDiv.scrollTop = messagesDiv.scrollHeight;
            }
            
            function handleKeyPress(event) {
                if (event.key === 'Enter') {
                    sendMessage();
                }
            }
            
            // Auto-connect to room1 on page load
            window.onload = function() {
                connectToRoom();
            };
        </script>
    </body>
    </html>
    """


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)