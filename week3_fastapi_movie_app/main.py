from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from routers import auth, movies, users, ratings, recommendations
from database import engine, create_tables
import asyncio

app = FastAPI(
    title="Movie Recommendation API",
    description="A comprehensive movie recommendation system with ML-powered suggestions",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://localhost:8080"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth.router, prefix="/auth", tags=["Authentication"])
app.include_router(users.router, prefix="/users", tags=["Users"])
app.include_router(movies.router, prefix="/movies", tags=["Movies"])
app.include_router(ratings.router, prefix="/ratings", tags=["Ratings"])
app.include_router(recommendations.router, prefix="/recommendations", tags=["Recommendations"])


@app.on_event("startup")
async def startup_event():
    """Initialize database and ML models on startup"""
    await create_tables()
    print("🎬 Movie Recommendation API started successfully!")


@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Welcome to Movie Recommendation API",
        "version": "1.0.0",
        "docs": "/docs",
        "redoc": "/redoc",
        "features": [
            "User Authentication with JWT",
            "Movie Management",
            "Rating and Review System",
            "ML-powered Recommendations",
            "Async Database Operations",
            "Auto-generated Documentation"
        ]
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "service": "movie-recommendation-api"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)