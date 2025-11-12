#!/bin/bash

# Week 1: Django REST Framework Blog API Setup Script

echo "Setting up Week 1: Django REST Framework Blog API..."

# Create virtual environment
echo "Creating virtual environment..."
python -m venv venv

# Activate virtual environment
echo "Activating virtual environment..."
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    source venv/Scripts/activate
else
    source venv/bin/activate
fi

# Install dependencies
echo "Installing dependencies..."
pip install -r requirements.txt

# Run migrations
echo "Running migrations..."
python manage.py makemigrations
python manage.py migrate

# Create superuser (you'll be prompted for credentials)
echo "Creating superuser..."
python manage.py createsuperuser

echo "Setup complete! You can now run the server with:"
echo "python manage.py runserver"