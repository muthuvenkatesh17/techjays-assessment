# Django Blog API - Testing Guide

## Authentication Testing

### 1. Register a new user
```bash
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "first_name": "Test",
    "last_name": "User",
    "password": "testpass123",
    "password_confirm": "testpass123"
  }'
```

### 2. Login
```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "testpass123"
  }'
```

Save the `access` token from the response for authenticated requests.

### 3. Get User Profile
```bash
curl -X GET http://localhost:8000/api/auth/profile/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

## Blog Testing

### 4. Create a Category
```bash
curl -X POST http://localhost:8000/api/categories/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "name": "Technology",
    "description": "Tech-related posts"
  }'
```

### 5. Create a Blog Post
```bash
curl -X POST http://localhost:8000/api/posts/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "title": "My First Post",
    "content": "This is the content of my first blog post.",
    "excerpt": "A brief excerpt of the post.",
    "status": "published",
    "category_ids": [1]
  }'
```

### 6. List All Posts
```bash
curl -X GET http://localhost:8000/api/posts/
```

### 7. Get Specific Post
```bash
curl -X GET http://localhost:8000/api/posts/1/
```

### 8. Update a Post (author only)
```bash
curl -X PUT http://localhost:8000/api/posts/1/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "title": "Updated Post Title",
    "content": "Updated content here.",
    "status": "published"
  }'
```

### 9. Add a Comment
```bash
curl -X POST http://localhost:8000/api/posts/1/comments/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "content": "Great post! Thanks for sharing."
  }'
```

### 10. Search Posts
```bash
curl -X GET "http://localhost:8000/api/posts/?search=technology"
```

### 11. Filter Posts by Status
```bash
curl -X GET "http://localhost:8000/api/posts/?status=published"
```

## Using Postman

1. Import the API endpoints into Postman
2. Set up environment variables:
   - `base_url`: http://localhost:8000
   - `access_token`: (set after login)

3. In the Authorization tab for authenticated requests:
   - Type: Bearer Token
   - Token: {{access_token}}

## Admin Interface

Access the Django admin at: http://localhost:8000/admin/
Use the superuser credentials you created during setup.