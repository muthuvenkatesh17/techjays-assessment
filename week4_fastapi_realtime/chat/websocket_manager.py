from fastapi import WebSocket
from typing import Dict, List, Set
import json
import asyncio
from datetime import datetime


class WebSocketManager:
    def __init__(self):
        # Store active connections by room
        self.active_connections: Dict[str, List[WebSocket]] = {}
        # Store user connections for private messaging
        self.user_connections: Dict[str, WebSocket] = {}
        # Store room memberships
        self.room_members: Dict[str, Set[str]] = {}
        # Store private chat connections
        self.private_connections: Dict[str, Dict[str, WebSocket]] = {}
    
    async def connect(self, websocket: WebSocket, room_id: str, user_id: str):
        """Connect user to a chat room"""
        await websocket.accept()
        
        # Add to room connections
        if room_id not in self.active_connections:
            self.active_connections[room_id] = []
        self.active_connections[room_id].append(websocket)
        
        # Track user connection
        self.user_connections[user_id] = websocket
        
        # Add user to room members
        if room_id not in self.room_members:
            self.room_members[room_id] = set()
        self.room_members[room_id].add(user_id)
        
        print(f"User {user_id} connected to room {room_id}")
    
    def disconnect(self, websocket: WebSocket, room_id: str, user_id: str):
        """Disconnect user from chat room"""
        # Remove from room connections
        if room_id in self.active_connections:
            if websocket in self.active_connections[room_id]:
                self.active_connections[room_id].remove(websocket)
            
            # Clean up empty room
            if not self.active_connections[room_id]:
                del self.active_connections[room_id]
        
        # Remove user connection
        if user_id in self.user_connections:
            del self.user_connections[user_id]
        
        # Remove from room members
        if room_id in self.room_members:
            self.room_members[room_id].discard(user_id)
            if not self.room_members[room_id]:
                del self.room_members[room_id]
        
        print(f"User {user_id} disconnected from room {room_id}")
    
    async def send_personal_message(self, message: str, websocket: WebSocket):
        """Send message to specific websocket"""
        try:
            await websocket.send_text(message)
        except Exception as e:
            print(f"Error sending personal message: {e}")
    
    async def broadcast_to_room(self, room_id: str, data: dict, exclude_user: str = None):
        """Broadcast message to all users in a room"""
        if room_id in self.active_connections:
            message = json.dumps(data)
            disconnected_connections = []
            
            for connection in self.active_connections[room_id]:
                try:
                    # Skip excluded user if specified
                    if exclude_user and connection == self.user_connections.get(exclude_user):
                        continue
                    await connection.send_text(message)
                except Exception as e:
                    print(f"Error broadcasting to connection: {e}")
                    disconnected_connections.append(connection)
            
            # Clean up disconnected connections
            for connection in disconnected_connections:
                if connection in self.active_connections[room_id]:
                    self.active_connections[room_id].remove(connection)
    
    async def connect_private(self, websocket: WebSocket, user_id: str, target_user_id: str):
        """Connect users for private messaging"""
        await websocket.accept()
        
        # Create private connection mapping
        if user_id not in self.private_connections:
            self.private_connections[user_id] = {}
        self.private_connections[user_id][target_user_id] = websocket
        
        # Store user connection for lookup
        self.user_connections[user_id] = websocket
        
        print(f"Private connection established: {user_id} -> {target_user_id}")
    
    def disconnect_private(self, websocket: WebSocket, user_id: str, target_user_id: str):
        """Disconnect private chat"""
        if user_id in self.private_connections:
            if target_user_id in self.private_connections[user_id]:
                del self.private_connections[user_id][target_user_id]
            
            if not self.private_connections[user_id]:
                del self.private_connections[user_id]
        
        if user_id in self.user_connections:
            del self.user_connections[user_id]
        
        print(f"Private connection closed: {user_id} -> {target_user_id}")
    
    async def send_private_message(self, from_user: str, to_user: str, data: dict):
        """Send private message between users"""
        message = json.dumps(data)
        
        # Send to recipient
        if to_user in self.user_connections:
            try:
                await self.user_connections[to_user].send_text(message)
            except Exception as e:
                print(f"Error sending private message to {to_user}: {e}")
        
        # Send confirmation to sender
        if from_user in self.user_connections:
            try:
                confirmation = {**data, "status": "sent"}
                await self.user_connections[from_user].send_text(json.dumps(confirmation))
            except Exception as e:
                print(f"Error sending confirmation to {from_user}: {e}")
    
    def get_room_users(self, room_id: str) -> List[str]:
        """Get list of users in a room"""
        return list(self.room_members.get(room_id, set()))
    
    def get_online_users(self) -> List[str]:
        """Get list of all online users"""
        return list(self.user_connections.keys())
    
    def is_user_online(self, user_id: str) -> bool:
        """Check if user is online"""
        return user_id in self.user_connections
    
    async def send_notification(self, user_id: str, notification: dict):
        """Send notification to specific user"""
        if user_id in self.user_connections:
            try:
                notification_data = {
                    "type": "notification",
                    "timestamp": datetime.utcnow().isoformat(),
                    **notification
                }
                await self.user_connections[user_id].send_text(json.dumps(notification_data))
            except Exception as e:
                print(f"Error sending notification to {user_id}: {e}")
    
    async def broadcast_system_message(self, room_id: str, message: str):
        """Broadcast system message to room"""
        system_message = {
            "type": "system_message",
            "content": message,
            "timestamp": datetime.utcnow().isoformat()
        }
        await self.broadcast_to_room(room_id, system_message)
    
    def get_connection_stats(self) -> dict:
        """Get connection statistics"""
        total_connections = sum(len(connections) for connections in self.active_connections.values())
        return {
            "total_connections": total_connections,
            "active_rooms": len(self.active_connections),
            "online_users": len(self.user_connections),
            "private_connections": len(self.private_connections),
            "rooms": {room: len(users) for room, users in self.room_members.items()}
        }