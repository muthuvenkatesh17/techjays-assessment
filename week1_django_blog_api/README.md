# Week 1: Django REST Framework CRUD Blog API

## Project Overview
This is a complete CRUD blog API built with Django REST Framework featuring:
- User registration and authentication
- JWT token-based authentication
- Blog post CRUD operations
- User profile management
- Proper serializers and permissions

## Setup Instructions

### Prerequisites
- Python 3.8+ installed
- pip package manager

### Installation Steps

1. Create a new directory for the project:
```bash
mkdir week1_django_blog_api
cd week1_django_blog_api
```

2. Create a virtual environment:
```bash
python -m venv venv
```

3. Activate the virtual environment:
- Windows: `venv\Scripts\activate`
- macOS/Linux: `source venv/bin/activate`

4. Install dependencies:
```bash
pip install -r requirements.txt
```

5. Create Django project:
```bash
django-admin startproject blog_project .
cd blog_project
python manage.py startapp blog
python manage.py startapp accounts
```

6. Run migrations:
```bash
python manage.py makemigrations
python manage.py migrate
```

7. Create superuser:
```bash
python manage.py createsuperuser
```

8. Run the server:
```bash
python manage.py runserver
```

## API Endpoints

### Authentication
- POST `/api/auth/register/` - User registration
- POST `/api/auth/login/` - User login
- POST `/api/auth/token/refresh/` - Refresh JWT token

### Blog Posts
- GET `/api/posts/` - List all posts
- POST `/api/posts/` - Create new post (authenticated)
- GET `/api/posts/{id}/` - Get specific post
- PUT `/api/posts/{id}/` - Update post (author only)
- DELETE `/api/posts/{id}/` - Delete post (author only)

### User Profile
- GET `/api/profile/` - Get user profile (authenticated)
- PUT `/api/profile/` - Update user profile (authenticated)

## Testing the API

Use tools like Postman, curl, or any HTTP client to test the endpoints.

Example login request:
```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "your_username", "password": "your_password"}'
```

Example creating a post:
```bash
curl -X POST http://localhost:8000/api/posts/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{"title": "My First Post", "content": "This is the content of my first post."}'
```