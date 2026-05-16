import json
from config.database import execute_query

def get_cart(user_id):
    """Get all cart items for a user."""
    items = execute_query(
        '''SELECT c.id, c.product_id, c.quantity, c.size, c.added_at,
                  p.name, p.price, p.original_price, p.image_url, p.brand, p.category
           FROM cart c
           JOIN products p ON c.product_id = p.id
           WHERE c.user_id = %s
           ORDER BY c.added_at DESC''',
        (user_id,), fetch=True
    )
    for item in items:
        item['price'] = float(item['price'])
        item['original_price'] = float(item['original_price']) if item['original_price'] else None

    total = sum(item['price'] * item['quantity'] for item in items)
    return {'cart': items, 'total': round(total, 2), 'count': len(items)}, 200


def add_to_cart(user_id, data):
    """Add item to cart or update quantity if exists."""
    product_id = data.get('product_id')
    quantity = data.get('quantity', 1)
    size = data.get('size', 'M')

    if not product_id:
        return {'error': 'Product ID required'}, 400

    if quantity < 1:
        return {'error': 'Quantity must be at least 1'}, 400

    # Check product exists
    product = execute_query('SELECT id, name FROM products WHERE id = %s', (product_id,), fetch_one=True)
    if not product:
        return {'error': 'Product not found'}, 404

    # Check if already in cart
    existing = execute_query(
        'SELECT id, quantity FROM cart WHERE user_id = %s AND product_id = %s AND size = %s',
        (user_id, product_id, size), fetch_one=True
    )

    if existing:
        new_qty = existing['quantity'] + quantity
        execute_query(
            'UPDATE cart SET quantity = %s WHERE id = %s',
            (new_qty, existing['id'])
        )
        return {'message': 'Cart updated', 'quantity': new_qty}, 200
    else:
        execute_query(
            'INSERT INTO cart (user_id, product_id, quantity, size) VALUES (%s, %s, %s, %s)',
            (user_id, product_id, quantity, size)
        )
        return {'message': f'{product["name"]} added to cart!'}, 201


def update_cart_item(user_id, item_id, data):
    """Update quantity of a cart item."""
    quantity = data.get('quantity')
    if quantity is None or quantity < 1:
        return {'error': 'Valid quantity required'}, 400

    item = execute_query(
        'SELECT id FROM cart WHERE id = %s AND user_id = %s',
        (item_id, user_id), fetch_one=True
    )
    if not item:
        return {'error': 'Cart item not found'}, 404

    execute_query('UPDATE cart SET quantity = %s WHERE id = %s', (quantity, item_id))
    return {'message': 'Quantity updated'}, 200


def remove_from_cart(user_id, item_id):
    """Remove an item from the cart."""
    item = execute_query(
        'SELECT id FROM cart WHERE id = %s AND user_id = %s',
        (item_id, user_id), fetch_one=True
    )
    if not item:
        return {'error': 'Cart item not found'}, 404

    execute_query('DELETE FROM cart WHERE id = %s', (item_id,))
    return {'message': 'Item removed from cart'}, 200


def clear_cart(user_id):
    """Clear entire cart for a user."""
    execute_query('DELETE FROM cart WHERE user_id = %s', (user_id,))
    return {'message': 'Cart cleared'}, 200


def save_for_later(user_id, item_id):
    """Move cart item to wishlist."""
    item = execute_query(
        'SELECT product_id FROM cart WHERE id = %s AND user_id = %s',
        (item_id, user_id), fetch_one=True
    )
    if not item:
        return {'error': 'Cart item not found'}, 404

    product_id = item['product_id']

    # Add to wishlist if not already there
    existing_wish = execute_query(
        'SELECT id FROM wishlist WHERE user_id = %s AND product_id = %s',
        (user_id, product_id), fetch_one=True
    )
    if not existing_wish:
        execute_query(
            'INSERT INTO wishlist (user_id, product_id) VALUES (%s, %s)',
            (user_id, product_id)
        )

    # Remove from cart
    execute_query('DELETE FROM cart WHERE id = %s', (item_id,))
    return {'message': 'Saved for later!'}, 200
