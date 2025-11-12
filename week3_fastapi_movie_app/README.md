# Week 3: FastAPI Movie Recommendation Application

## Project Overview
A comprehensive movie recommendation system built with FastAPI featuring:

- **Async Database Operations**: SQLAlchemy with async support
- **Machine Learning**: Collaborative filtering recommendation engine
- **Pydantic Models**: Type validation and serialization
- **User Management**: OAuth2 authentication with JWT
- **Movie Database**: Comprehensive movie information with genres, ratings
- **Recommendation Engine**: ML-based personalized recommendations
- **Relationship Models**: Complex many-to-many relationships
- **Auto Documentation**: Interactive API docs with Swagger UI

## Features

### Authentication & Users
- OAuth2 with JWT tokens
- User registration and login
- User preferences and ratings
- Viewing history tracking

### Movie Management
- Movie CRUD operations
- Genre classification
- Rating and review system
- Search and filtering
- Trending movies

### Recommendation System
- Collaborative filtering algorithm
- Content-based recommendations
- Hybrid recommendation approach
- User preference learning
- Similar movie suggestions

### API Features
- Async request handling
- Pydantic validation
- Auto-generated documentation
- Request/response models
- Error handling
- Rate limiting

## Project Structure

```
week3_fastapi_movie_app/
├── main.py                 # FastAPI application entry point
├── database.py            # Database configuration
├── requirements.txt       # Dependencies
├── alembic.ini           # Database migrations config
├── models/               # SQLAlchemy models
│   ├── __init__.py
│   ├── user.py          # User model
│   ├── movie.py         # Movie and Genre models
│   └── rating.py        # Rating and Review models
├── schemas/              # Pydantic schemas
│   ├── __init__.py
│   ├── user.py          # User schemas
│   ├── movie.py         # Movie schemas
│   ├── rating.py        # Rating schemas
│   └── recommendation.py # Recommendation schemas
├── routers/              # API endpoints
│   ├── __init__.py
│   ├── auth.py          # Authentication endpoints
│   ├── users.py         # User management
│   ├── movies.py        # Movie endpoints
│   ├── ratings.py       # Rating endpoints
│   └── recommendations.py # Recommendation endpoints
├── services/             # Business logic
│   ├── __init__.py
│   ├── auth_service.py  # Authentication logic
│   ├── movie_service.py # Movie operations
│   ├── user_service.py  # User operations
│   └── recommendation_service.py # ML recommendations
├── ml/                   # Machine learning
│   ├── __init__.py
│   ├── collaborative_filtering.py
│   ├── content_based.py
│   └── hybrid_recommender.py
├── utils/                # Utilities
│   ├── __init__.py
│   ├── security.py      # Password hashing, JWT
│   ├── dependencies.py  # FastAPI dependencies
│   └── database_utils.py # DB utilities
└── migrations/           # Alembic migrations
    └── versions/
```

## API Endpoints

### Authentication
- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `POST /auth/refresh` - Refresh token
- `GET /auth/me` - Get current user

### Movies
- `GET /movies/` - List movies with pagination and filtering
- `POST /movies/` - Create movie (admin only)
- `GET /movies/{movie_id}` - Get movie details
- `PUT /movies/{movie_id}` - Update movie (admin only)
- `DELETE /movies/{movie_id}` - Delete movie (admin only)
- `GET /movies/search` - Search movies
- `GET /movies/trending` - Get trending movies

### Ratings & Reviews
- `POST /movies/{movie_id}/rate` - Rate a movie
- `GET /movies/{movie_id}/ratings` - Get movie ratings
- `PUT /ratings/{rating_id}` - Update rating
- `DELETE /ratings/{rating_id}` - Delete rating

### Recommendations
- `GET /recommendations/` - Get personalized recommendations
- `GET /recommendations/similar/{movie_id}` - Get similar movies
- `GET /recommendations/by-genre/{genre}` - Recommendations by genre
- `POST /recommendations/train` - Retrain ML model (admin only)

### Users
- `GET /users/me` - Get user profile
- `PUT /users/me` - Update user profile
- `GET /users/me/ratings` - Get user's ratings
- `GET /users/me/watchlist` - Get user's watchlist
- `POST /users/me/watchlist/{movie_id}` - Add to watchlist

## Setup Instructions

### 1. Create Virtual Environment
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

### 3. Database Setup
```bash
# Initialize Alembic (first time only)
alembic init migrations

# Create migration
alembic revision --autogenerate -m "Initial migration"

# Apply migration
alembic upgrade head
```

### 4. Run Application
```bash
uvicorn main:app --reload
```

### 5. Access API Documentation
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Testing Examples

### 1. Register User
```bash
curl -X POST "http://localhost:8000/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "moviefan",
    "email": "fan@example.com",
    "password": "securepass123",
    "full_name": "Movie Fan"
  }'
```

### 2. Login
```bash
curl -X POST "http://localhost:8000/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "moviefan",
    "password": "securepass123"
  }'
```

### 3. Get Movies
```bash
curl -X GET "http://localhost:8000/movies/?skip=0&limit=10&genre=action"
```

### 4. Rate a Movie
```bash
curl -X POST "http://localhost:8000/movies/1/rate" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "rating": 4.5,
    "review": "Great action movie!"
  }'
```

### 5. Get Recommendations
```bash
curl -X GET "http://localhost:8000/recommendations/" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Machine Learning Features

### Collaborative Filtering
- User-based collaborative filtering
- Item-based collaborative filtering
- Matrix factorization (SVD)
- Handles sparse data efficiently

### Content-Based Filtering
- Genre similarity
- Director and actor matching
- Release year preferences
- User preference profiling

### Hybrid Approach
- Combines collaborative and content-based
- Weighted recommendation scoring
- Cold start problem handling
- Continuous learning from ratings

## Development Features

### Async Operations
- Async database queries
- Concurrent request handling
- Background task processing
- Non-blocking I/O operations

### Data Validation
- Pydantic models for request/response
- Type checking and validation
- Automatic JSON serialization
- Custom validators

### Error Handling
- Custom exception classes
- Standardized error responses
- Logging and monitoring
- Graceful error recovery

This project demonstrates advanced FastAPI features, async programming, machine learning integration, and production-ready architecture patterns.