from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from controllers.cart_controller import (
    get_cart, add_to_cart, update_cart_item,
    remove_from_cart, clear_cart, save_for_later
)

cart_bp = Blueprint('cart', __name__)

@cart_bp.route('/cart', methods=['GET'])
@jwt_required()
def get_cart_route():
    user_id = int(get_jwt_identity())
    result, status = get_cart(user_id)
    return jsonify(result), status

@cart_bp.route('/cart', methods=['POST'])
@jwt_required()
def add_to_cart_route():
    user_id = int(get_jwt_identity())
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No data provided'}), 400
    result, status = add_to_cart(user_id, data)
    return jsonify(result), status

@cart_bp.route('/cart/<int:item_id>', methods=['PUT'])
@jwt_required()
def update_cart_route(item_id):
    user_id = int(get_jwt_identity())
    data = request.get_json()
    result, status = update_cart_item(user_id, item_id, data)
    return jsonify(result), status

@cart_bp.route('/cart/<int:item_id>', methods=['DELETE'])
@jwt_required()
def remove_cart_route(item_id):
    user_id = int(get_jwt_identity())
    result, status = remove_from_cart(user_id, item_id)
    return jsonify(result), status

@cart_bp.route('/cart', methods=['DELETE'])
@jwt_required()
def clear_cart_route():
    user_id = int(get_jwt_identity())
    result, status = clear_cart(user_id)
    return jsonify(result), status

@cart_bp.route('/cart/<int:item_id>/save-for-later', methods=['POST'])
@jwt_required()
def save_for_later_route(item_id):
    user_id = int(get_jwt_identity())
    result, status = save_for_later(user_id, item_id)
    return jsonify(result), status
