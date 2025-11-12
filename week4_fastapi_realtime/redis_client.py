import redis.asyncio as redis
import os
import json
from typing import Any, Optional

class RedisClient:
    def __init__(self):
        self.redis_url = os.getenv("REDIS_URL", "redis://localhost:6379")
        self.redis = None
    
    async def connect(self):
        """Connect to Redis"""
        self.redis = redis.from_url(self.redis_url, decode_responses=True)
        
    async def disconnect(self):
        """Disconnect from Redis"""
        if self.redis:
            await self.redis.close()
    
    async def set(self, key: str, value: Any, expire: int = None):
        """Set a value in Redis"""
        if not self.redis:
            await self.connect()
        
        if isinstance(value, (dict, list)):
            value = json.dumps(value)
        
        if expire:
            await self.redis.setex(key, expire, value)
        else:
            await self.redis.set(key, value)
    
    async def get(self, key: str) -> Optional[Any]:
        """Get a value from Redis"""
        if not self.redis:
            await self.connect()
        
        value = await self.redis.get(key)
        if value:
            try:
                return json.loads(value)
            except (json.JSONDecodeError, TypeError):
                return value
        return None
    
    async def delete(self, key: str):
        """Delete a key from Redis"""
        if not self.redis:
            await self.connect()
        await self.redis.delete(key)
    
    async def exists(self, key: str) -> bool:
        """Check if key exists in Redis"""
        if not self.redis:
            await self.connect()
        return await self.redis.exists(key)
    
    async def sadd(self, key: str, *values):
        """Add values to a set"""
        if not self.redis:
            await self.connect()
        return await self.redis.sadd(key, *values)
    
    async def srem(self, key: str, *values):
        """Remove values from a set"""
        if not self.redis:
            await self.connect()
        return await self.redis.srem(key, *values)
    
    async def smembers(self, key: str):
        """Get all members of a set"""
        if not self.redis:
            await self.connect()
        return await self.redis.smembers(key)

# Global Redis client instance
redis_client = RedisClient()