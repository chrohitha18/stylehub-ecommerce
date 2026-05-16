from config.database import execute_query
import json

def get_wishlist(user_id):
    """Get all wishlist items for a user."""
    items = execute_query(
        '''SELECT w.id, w.product_id, w.added_at,
                  p.name, p.price, p.original_price, p.image_url,
                  p.brand, p.category, p.rating, p.sizes
           FROM wishlist w
           JOIN products p ON w.product_id = p.id
           WHERE w.user_id = %s
           ORDER BY w.added_at DESC''',
        (user_id,), fetch=True
    )
    for item in items:
        item['price'] = float(item['price'])
        item['original_price'] = float(item['original_price']) if item['original_price'] else None
        item['rating'] = float(item['rating'])
        if item.get('sizes') and isinstance(item['sizes'], str):
            item['sizes'] = json.loads(item['sizes'])

    return {'wishlist': items, 'count': len(items)}, 200


def add_to_wishlist(user_id, data):
    """Add product to wishlist."""
    product_id = data.get('product_id')
    if not product_id:
        return {'error': 'Product ID required'}, 400

    product = execute_query('SELECT id, name FROM products WHERE id = %s', (product_id,), fetch_one=True)
    if not product:
        return {'error': 'Product not found'}, 404

    existing = execute_query(
        'SELECT id FROM wishlist WHERE user_id = %s AND product_id = %s',
        (user_id, product_id), fetch_one=True
    )
    if existing:
        return {'message': 'Already in wishlist'}, 200

    execute_query(
        'INSERT INTO wishlist (user_id, product_id) VALUES (%s, %s)',
        (user_id, product_id)
    )
    return {'message': f'{product["name"]} added to wishlist!'}, 201


def remove_from_wishlist(user_id, item_id):
    """Remove item from wishlist."""
    item = execute_query(
        'SELECT id FROM wishlist WHERE id = %s AND user_id = %s',
        (item_id, user_id), fetch_one=True
    )
    if not item:
        return {'error': 'Wishlist item not found'}, 404

    execute_query('DELETE FROM wishlist WHERE id = %s', (item_id,))
    return {'message': 'Removed from wishlist'}, 200


def move_to_cart(user_id, item_id, size='M'):
    """Move wishlist item to cart."""
    item = execute_query(
        'SELECT product_id FROM wishlist WHERE id = %s AND user_id = %s',
        (item_id, user_id), fetch_one=True
    )
    if not item:
        return {'error': 'Wishlist item not found'}, 404

    product_id = item['product_id']

    # Add to cart
    existing_cart = execute_query(
        'SELECT id, quantity FROM cart WHERE user_id = %s AND product_id = %s AND size = %s',
        (user_id, product_id, size), fetch_one=True
    )
    if existing_cart:
        execute_query(
            'UPDATE cart SET quantity = %s WHERE id = %s',
            (existing_cart['quantity'] + 1, existing_cart['id'])
        )
    else:
        execute_query(
            'INSERT INTO cart (user_id, product_id, quantity, size) VALUES (%s, %s, %s, %s)',
            (user_id, product_id, 1, size)
        )

    # Remove from wishlist
    execute_query('DELETE FROM wishlist WHERE id = %s', (item_id,))
    return {'message': 'Moved to cart!'}, 200
