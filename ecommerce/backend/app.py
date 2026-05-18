from flask import Flask, jsonify
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from dotenv import load_dotenv
import os
from pathlib import Path

load_dotenv()

# Import routes
from routes.auth_routes import auth_bp
from routes.product_routes import products_bp
from routes.cart_routes import cart_bp
from routes.wishlist_routes import wishlist_bp

# Optional automatic database initialization
from migrate_to_sqlite import migrate

app = Flask(__name__)

# Initialize database on startup/import if it doesn't exist
db_path = Path(__file__).resolve().parent / 'stylehub.db'
if not db_path.exists():
    print('\nInitializing SQLite database...')
    try:
        migrate()
    except Exception as e:
        print(f"Error during automatic migration: {e}")

# Configuration
app.config['JWT_SECRET_KEY'] = os.getenv('JWT_SECRET_KEY', 'stylehub-secret-key-change-in-prod')
app.config['JWT_ACCESS_TOKEN_EXPIRES'] = False  # No expiry for simplicity

# Extensions
CORS(app)
jwt = JWTManager(app)

# Register blueprints
app.register_blueprint(auth_bp, url_prefix='/api')
app.register_blueprint(products_bp, url_prefix='/api')
app.register_blueprint(cart_bp, url_prefix='/api')
app.register_blueprint(wishlist_bp, url_prefix='/api')

# Health check
@app.route('/')
def index():
    return jsonify({'message': 'StyleHub API is running!', 'version': '1.0.0'})

@app.route('/api/health')
def health():
    return jsonify({'status': 'ok', 'message': 'StyleHub API healthy'})

# JWT Error handlers
@jwt.unauthorized_loader
def unauthorized_callback(error):
    return jsonify({'error': 'Authentication required. Please login.'}), 401

@jwt.invalid_token_loader
def invalid_token_callback(error):
    return jsonify({'error': 'Invalid token. Please login again.'}), 422

@jwt.expired_token_loader
def expired_token_callback(jwt_header, jwt_payload):
    return jsonify({'error': 'Token expired. Please login again.'}), 401

# Global error handler
@app.errorhandler(404)
def not_found(e):
    return jsonify({'error': 'Endpoint not found'}), 404

@app.errorhandler(500)
def server_error(e):
    return jsonify({'error': 'Internal server error'}), 500

if __name__ == '__main__':
    port = int(os.getenv('PORT', 5000))
    debug = os.getenv('FLASK_DEBUG', 'True') == 'True'
    print(f"\nStyleHub API running on http://localhost:{port}")
    print(f"Debug mode: {debug}\n")
    app.run(host='0.0.0.0', port=port, debug=debug)
