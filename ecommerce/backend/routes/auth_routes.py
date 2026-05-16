from flask import Blueprint, request, jsonify
from controllers.auth_controller import signup, login

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/signup', methods=['POST'])
def signup_route():
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No data provided'}), 400
    result, status = signup(data)
    return jsonify(result), status

@auth_bp.route('/login', methods=['POST'])
def login_route():
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No data provided'}), 400
    result, status = login(data)
    return jsonify(result), status
