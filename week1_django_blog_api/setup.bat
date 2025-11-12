@echo off
REM Week 1: Django REST Framework Blog API Setup Script for Windows

echo Setting up Week 1: Django REST Framework Blog API...

REM Create virtual environment
echo Creating virtual environment...
python -m venv venv

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate

REM Install dependencies
echo Installing dependencies...
pip install -r requirements.txt

REM Run migrations
echo Running migrations...
python manage.py makemigrations
python manage.py migrate

REM Create superuser (you'll be prompted for credentials)
echo Creating superuser...
python manage.py createsuperuser

echo Setup complete! You can now run the server with:
echo python manage.py runserver

pause