import json
from config.database import execute_query

def get_products(category=None, subcategory=None, search=None):
    """Fetch products with optional filters."""
    query = 'SELECT * FROM products WHERE in_stock = TRUE'
    params = []

    if category and category in ['men', 'women', 'kids']:
        query += ' AND category = %s'
        params.append(category)

    if subcategory:
        query += ' AND subcategory = %s'
        params.append(subcategory)

    if search:
        query += ' AND (name LIKE %s OR brand LIKE %s OR description LIKE %s)'
        like = f'%{search}%'
        params.extend([like, like, like])

    query += ' ORDER BY created_at DESC'

    products = execute_query(query, tuple(params), fetch=True)

    # Parse JSON sizes field
    for p in products:
        if p.get('sizes') and isinstance(p['sizes'], str):
            p['sizes'] = json.loads(p['sizes'])
        p['price'] = float(p['price'])
        p['original_price'] = float(p['original_price']) if p['original_price'] else None
        p['rating'] = float(p['rating'])

    return {'products': products, 'count': len(products)}, 200


def get_product_by_id(product_id):
    """Fetch a single product by ID."""
    product = execute_query(
        'SELECT * FROM products WHERE id = %s AND in_stock = TRUE',
        (product_id,), fetch_one=True
    )
    if not product:
        return {'error': 'Product not found'}, 404

    if product.get('sizes') and isinstance(product['sizes'], str):
        product['sizes'] = json.loads(product['sizes'])
    product['price'] = float(product['price'])
    product['original_price'] = float(product['original_price']) if product['original_price'] else None
    product['rating'] = float(product['rating'])

    return {'product': product}, 200
