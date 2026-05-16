from flask import Blueprint, request, jsonify
from controllers.product_controller import get_products, get_product_by_id

products_bp = Blueprint('products', __name__)

@products_bp.route('/products', methods=['GET'])
def products_route():
    category = request.args.get('category')
    subcategory = request.args.get('subcategory')
    search = request.args.get('search')
    result, status = get_products(category, subcategory, search)
    return jsonify(result), status

@products_bp.route('/products/<int:product_id>', methods=['GET'])
def product_detail_route(product_id):
    result, status = get_product_by_id(product_id)
    return jsonify(result), status
