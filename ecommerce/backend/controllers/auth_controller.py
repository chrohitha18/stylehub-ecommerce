import bcrypt
from config.database import execute_query
from flask_jwt_extended import create_access_token
import re

def validate_email(email):
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    return re.match(pattern, email) is not None

def signup(data):
    """Register a new user."""
    name = data.get('name', '').strip()
    email = data.get('email', '').strip().lower()
    password = data.get('password', '')

    # Validation
    if not name or not email or not password:
        return {'error': 'Name, email and password are required'}, 400

    if len(name) < 2:
        return {'error': 'Name must be at least 2 characters'}, 400

    if not validate_email(email):
        return {'error': 'Invalid email format'}, 400

    if len(password) < 6:
        return {'error': 'Password must be at least 6 characters'}, 400

    # Check if email already exists
    existing = execute_query(
        'SELECT id FROM users WHERE email = %s',
        (email,), fetch_one=True
    )
    if existing:
        return {'error': 'Email already registered. Please login.'}, 409

    # Hash password
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())

    # Insert user
    user_id = execute_query(
        'INSERT INTO users (name, email, password) VALUES (%s, %s, %s)',
        (name, email, hashed.decode('utf-8'))
    )

    # Create JWT token
    token = create_access_token(identity=str(user_id))

    return {
        'message': 'Account created successfully!',
        'token': token,
        'user': {'id': user_id, 'name': name, 'email': email}
    }, 201


def login(data):
    """Login an existing user."""
    email = data.get('email', '').strip().lower()
    password = data.get('password', '')

    if not email or not password:
        return {'error': 'Email and password are required'}, 400

    # Find user
    user = execute_query(
        'SELECT id, name, email, password FROM users WHERE email = %s',
        (email,), fetch_one=True
    )

    if not user:
        return {'error': 'No account found with this email'}, 404

    # Verify password
    if not bcrypt.checkpw(password.encode('utf-8'), user['password'].encode('utf-8')):
        return {'error': 'Incorrect password'}, 401

    # Create JWT token
    token = create_access_token(identity=str(user['id']))

    return {
        'message': 'Login successful!',
        'token': token,
        'user': {'id': user['id'], 'name': user['name'], 'email': user['email']}
    }, 200
