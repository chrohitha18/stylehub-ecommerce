from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from controllers.wishlist_controller import (
    get_wishlist, add_to_wishlist, remove_from_wishlist, move_to_cart
)

wishlist_bp = Blueprint('wishlist', __name__)

@wishlist_bp.route('/wishlist', methods=['GET'])
@jwt_required()
def get_wishlist_route():
    user_id = int(get_jwt_identity())
    result, status = get_wishlist(user_id)
    return jsonify(result), status

@wishlist_bp.route('/wishlist', methods=['POST'])
@jwt_required()
def add_wishlist_route():
    user_id = int(get_jwt_identity())
    data = request.get_json()
    if not data:
        return jsonify({'error': 'No data provided'}), 400
    result, status = add_to_wishlist(user_id, data)
    return jsonify(result), status

@wishlist_bp.route('/wishlist/<int:item_id>', methods=['DELETE'])
@jwt_required()
def remove_wishlist_route(item_id):
    user_id = int(get_jwt_identity())
    result, status = remove_from_wishlist(user_id, item_id)
    return jsonify(result), status

@wishlist_bp.route('/wishlist/<int:item_id>/move-to-cart', methods=['POST'])
@jwt_required()
def move_to_cart_route(item_id):
    user_id = int(get_jwt_identity())
    data = request.get_json() or {}
    size = data.get('size', 'M')
    result, status = move_to_cart(user_id, item_id, size)
    return jsonify(result), status
