# Week 2: Advanced Django REST Framework E-commerce API

## Project Overview
Advanced e-commerce API with custom permissions, complex relationships, filtering, and sorting capabilities:

- **Products & Categories**: Hierarchical category system with product variants
- **User Management**: Customer profiles, addresses, and permissions
- **Shopping Cart**: Session-based and user-based cart management
- **Orders**: Complete order lifecycle with payment tracking
- **Inventory**: Stock management and tracking
- **Reviews**: Product reviews and ratings
- **Custom Permissions**: Role-based access control
- **Advanced Filtering**: Price ranges, categories, ratings, etc.
- **Search & Sorting**: Full-text search with multiple sorting options

## Features

### Authentication & Authorization
- JWT token authentication
- Custom user roles (Customer, Staff, Admin)
- Permission-based access control

### Product Management
- Hierarchical categories
- Product variants (size, color, etc.)
- Image management
- Stock tracking
- Price management with discounts

### Shopping & Orders
- Shopping cart management
- Order creation and tracking
- Payment integration ready
- Order status management

### Advanced API Features
- Complex filtering and searching
- Pagination
- Sorting by multiple fields
- Custom permissions
- Throttling
- Caching ready

## API Endpoints

### Authentication
- POST `/api/auth/register/` - Customer registration
- POST `/api/auth/login/` - User login
- POST `/api/auth/token/refresh/` - Token refresh

### Products
- GET `/api/products/` - List products (with filtering/search)
- POST `/api/products/` - Create product (staff only)
- GET `/api/products/{id}/` - Product details
- PUT `/api/products/{id}/` - Update product (staff only)
- DELETE `/api/products/{id}/` - Delete product (admin only)

### Categories
- GET `/api/categories/` - List categories
- POST `/api/categories/` - Create category (staff only)
- GET `/api/categories/{id}/` - Category details with products

### Cart
- GET `/api/cart/` - Get user's cart
- POST `/api/cart/add/` - Add item to cart
- PUT `/api/cart/items/{id}/` - Update cart item
- DELETE `/api/cart/items/{id}/` - Remove from cart

### Orders
- GET `/api/orders/` - List user's orders
- POST `/api/orders/` - Create order from cart
- GET `/api/orders/{id}/` - Order details
- PUT `/api/orders/{id}/status/` - Update order status (staff only)

### Reviews
- GET `/api/products/{id}/reviews/` - Product reviews
- POST `/api/products/{id}/reviews/` - Add review
- PUT `/api/reviews/{id}/` - Update review (author only)
- DELETE `/api/reviews/{id}/` - Delete review (author/admin)

## Setup Instructions

1. **Create Virtual Environment**:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. **Install Dependencies**:
```bash
pip install -r requirements.txt
```

3. **Setup Project**:
```bash
django-admin startproject ecommerce_project .
cd ecommerce_project
python manage.py startapp products
python manage.py startapp orders
python manage.py startapp cart
python manage.py startapp accounts
python manage.py startapp reviews
```

4. **Database Setup**:
```bash
python manage.py makemigrations
python manage.py migrate
python manage.py createsuperuser
```

5. **Run Server**:
```bash
python manage.py runserver
```

## Testing Examples

### Product Filtering
```bash
# Filter by category
GET /api/products/?category=electronics

# Filter by price range
GET /api/products/?min_price=100&max_price=500

# Search products
GET /api/products/?search=smartphone

# Sort by price
GET /api/products/?ordering=price

# Multiple filters
GET /api/products/?category=electronics&min_price=200&ordering=-created_at
```

### Complex Queries
```bash
# Products with rating above 4
GET /api/products/?min_rating=4

# In-stock products only
GET /api/products/?in_stock=true

# Products by multiple categories
GET /api/products/?category__in=electronics,books
```