// =============================================
// API UTILITY - handles all backend calls
// =============================================

const defaultApiBase = 'http://localhost:5000/api';
const API_BASE = window.SH_API_BASE || (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1'
    ? defaultApiBase
    : `${window.location.protocol}//${window.location.host}/api`);

// Get stored auth token
function getToken() {
    return localStorage.getItem('sh_token');
}

// Get current user
function getUser() {
    const u = localStorage.getItem('sh_user');
    return u ? JSON.parse(u) : null;
}

// Save auth data
function saveAuth(token, user) {
    localStorage.setItem('sh_token', token);
    localStorage.setItem('sh_user', JSON.stringify(user));
}

// Clear auth data
function clearAuth() {
    localStorage.removeItem('sh_token');
    localStorage.removeItem('sh_user');
}

// Generic API call
async function apiCall(endpoint, method = 'GET', body = null) {
    const headers = { 'Content-Type': 'application/json' };
    const token = getToken();
    if (token) headers['Authorization'] = `Bearer ${token}`;

    const options = { method, headers };
    if (body) options.body = JSON.stringify(body);

    try {
        const res = await fetch(`${API_BASE}${endpoint}`, options);
        const data = await res.json();
        return { ok: res.ok, status: res.status, data };
    } catch (err) {
        console.error('API Error:', err);
        return { ok: false, status: 0, data: { error: 'Network error. Is the server running?' } };
    }
}

// ---- AUTH ----
async function apiSignup(name, email, password) {
    return apiCall('/signup', 'POST', { name, email, password });
}
async function apiLogin(email, password) {
    return apiCall('/login', 'POST', { email, password });
}

// ---- PRODUCTS ----
async function apiGetProducts(category = '', search = '') {
    let url = '/products?';
    if (category) url += `category=${category}&`;
    if (search) url += `search=${encodeURIComponent(search)}`;
    return apiCall(url);
}
async function apiGetProduct(id) {
    return apiCall(`/products/${id}`);
}

// ---- CART ----
async function apiGetCart() {
    return apiCall('/cart');
}
async function apiAddToCart(product_id, quantity, size) {
    return apiCall('/cart', 'POST', { product_id, quantity, size });
}
async function apiUpdateCart(item_id, quantity) {
    return apiCall(`/cart/${item_id}`, 'PUT', { quantity });
}
async function apiRemoveFromCart(item_id) {
    return apiCall(`/cart/${item_id}`, 'DELETE');
}
async function apiSaveForLater(item_id) {
    return apiCall(`/cart/${item_id}/save-for-later`, 'POST');
}

// ---- WISHLIST ----
async function apiGetWishlist() {
    return apiCall('/wishlist');
}
async function apiAddToWishlist(product_id) {
    return apiCall('/wishlist', 'POST', { product_id });
}
async function apiRemoveFromWishlist(item_id) {
    return apiCall(`/wishlist/${item_id}`, 'DELETE');
}
async function apiMoveToCart(item_id, size) {
    return apiCall(`/wishlist/${item_id}/move-to-cart`, 'POST', { size });
}

// ---- TOAST NOTIFICATIONS ----
function showToast(message, type = 'success') {
    let container = document.getElementById('toast-container');
    if (!container) {
        container = document.createElement('div');
        container.id = 'toast-container';
        document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    toast.className = `toast toast-${type}`;
    toast.innerHTML = `
        <span class="toast-icon">${type === 'success' ? '✓' : type === 'error' ? '✕' : 'ℹ'}</span>
        <span>${message}</span>
    `;
    container.appendChild(toast);
    setTimeout(() => toast.classList.add('show'), 10);
    setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

// ---- CART COUNT BADGE ----
async function updateCartBadge() {
    if (!getToken()) {
        document.querySelectorAll('.cart-badge').forEach(el => el.textContent = '');
        return;
    }
    const { ok, data } = await apiGetCart();
    if (ok) {
        const count = data.count || 0;
        document.querySelectorAll('.cart-badge').forEach(el => {
            el.textContent = count > 0 ? count : '';
            el.style.display = count > 0 ? 'flex' : 'none';
        });
    }
}

async function updateWishlistBadge() {
    if (!getToken()) {
        document.querySelectorAll('.wish-badge').forEach(el => el.textContent = '');
        return;
    }
    const { ok, data } = await apiGetWishlist();
    if (ok) {
        const count = data.count || 0;
        document.querySelectorAll('.wish-badge').forEach(el => {
            el.textContent = count > 0 ? count : '';
            el.style.display = count > 0 ? 'flex' : 'none';
        });
    }
}
