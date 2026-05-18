# 🛍️ StyleHub – Full-Stack E-Commerce App

A complete fashion e-commerce web app with Flask backend, MySQL database, and pure HTML/CSS/JS frontend.

---

## 📁 Project Structure

```
ecommerce/
├── backend/
│   ├── app.py                  ← Main Flask application
│   ├── requirements.txt        ← Python dependencies
│   ├── schema.sql              ← MySQL database schema + sample data
│   ├── .env.example            ← Environment variables template
│   ├── config/
│   │   └── database.py         ← DB connection utility
│   ├── controllers/
│   │   ├── auth_controller.py  ← Signup / Login logic
│   │   ├── product_controller.py
│   │   ├── cart_controller.py
│   │   └── wishlist_controller.py
│   └── routes/
│       ├── auth_routes.py
│       ├── product_routes.py
│       ├── cart_routes.py
│       └── wishlist_routes.py
└── frontend/
    ├── index.html              ← Home / Product listing
    ├── css/style.css           ← All styles
    ├── js/api.js               ← API utility functions
    └── pages/
        ├── login.html
        ├── signup.html
        ├── cart.html
        └── wishlist.html
```

---

## 🚀 How to Run Locally in VS Code

### Step 1 – Install Required Software

1. **Python 3.9+** → https://python.org/downloads
2. **VS Code** → https://code.visualstudio.com

**VS Code Extensions to install:**
- Python (Microsoft)
- SQLite (optional, for viewing DB)

---

### Step 2 – Set Up SQLite Database

Just run the included Python migration script or start the website directly:

```bash
# In VS Code terminal, go to the backend folder:
cd ecommerce/backend

# Run the migration script to generate the SQLite database:
python migrate_to_sqlite.py
```

This creates the `stylehub.db` file with all tables and 38+ sample products.

---

### Step 3 – Configure the Backend

```bash
# In VS Code terminal, go to the backend folder:
cd ecommerce/backend

# Copy the environment template:
cp .env.example .env
```

Open `.env` and fill in any required variables. For SQLite, no database credentials are required!
```env
JWT_SECRET_KEY=stylehub-super-secret-key-2025
```

---

### Step 4 – Install Python Dependencies

```bash
# In the backend folder, create a virtual environment:
python -m venv .venv

# Activate it:
# On Windows:
.venv\Scripts\activate
# On Mac/Linux:
source .venv/bin/activate

# Install packages:
pip install -r requirements.txt
```

---

### Step 5 – Start the Backend Server

```bash
# Make sure you're in the backend folder with venv activated:
python app.py
```

You should see:
```
🚀 StyleHub API running on http://localhost:5000
```

Test it: Open http://localhost:5000 in your browser — you should see `{"message": "StyleHub API is running!"}`

---

### Step 6 – Open the Frontend

**Easiest way:** Just run the included `start_website.bat` file from the main folder, which starts both backend and frontend automatically.

**Alternative:**
Install the **Live Server** extension in VS Code, then:
1. Right-click `frontend/index.html`
2. Click "Open with Live Server"
3. Browser opens at `http://127.0.0.1:5500/frontend/index.html`

> ⚠️ The backend must be running on port 5000 for the frontend to work.

---

## 🔌 API Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /api/signup | No | Register new user |
| POST | /api/login | No | Login |
| GET | /api/products | No | Get all products |
| GET | /api/products?category=men | No | Filter by category |
| GET | /api/products?search=shirt | No | Search products |
| GET | /api/products/:id | No | Get single product |
| GET | /api/cart | ✅ | Get user's cart |
| POST | /api/cart | ✅ | Add to cart |
| PUT | /api/cart/:id | ✅ | Update quantity |
| DELETE | /api/cart/:id | ✅ | Remove from cart |
| POST | /api/cart/:id/save-for-later | ✅ | Move to wishlist |
| GET | /api/wishlist | ✅ | Get user's wishlist |
| POST | /api/wishlist | ✅ | Add to wishlist |
| DELETE | /api/wishlist/:id | ✅ | Remove from wishlist |
| POST | /api/wishlist/:id/move-to-cart | ✅ | Move to cart |

---

## 🌐 Deployment Guide

### Frontend → Vercel or Netlify (Free)

1. Go to https://vercel.com or https://netlify.com and sign up
2. Drag and drop the `frontend/` folder or link your GitHub repo
3. Done! You get a live URL.

**Important:** Update `API_BASE` in `frontend/js/api.js`:
```javascript
const API_BASE = 'https://your-backend-url.onrender.com/api';
```

---

### Backend → Render (Free)

1. Push your code to GitHub
2. Go to https://render.com and sign up
3. New → Web Service → Connect GitHub repo
4. Settings:
   - **Root Directory:** `ecommerce/backend`
   - **Build Command:** `pip install -r requirements.txt`
   - **Start Command:** `python app.py` (or `gunicorn app:app`)
5. Deploy! SQLite runs natively.

---

## 🐛 Troubleshooting

**"CORS error" in browser console:**
- Make sure Flask backend is running
- Check that `flask-cors` is installed

**"Database Error":**
- Ensure `migrate_to_sqlite.py` ran correctly.

**"ModuleNotFoundError":**
- Make sure venv is activated
- Run `pip install -r requirements.txt` again

**Products not loading:**
- Open browser DevTools → Network tab
- Check if `/api/products` returns data
- Make sure SQLite database is initialized

**Login not working:**
- Check database has the `users` table
- Verify `.env` DB credentials are correct

---

## ✨ Features

- ✅ User signup/login with bcrypt password hashing
- ✅ JWT authentication
- ✅ 38+ products across Men, Women, Kids
- ✅ Category filtering and search
- ✅ Product modal with size selection
- ✅ Add to cart / update quantity / remove
- ✅ Wishlist (add/remove)
- ✅ Save for Later (cart → wishlist)
- ✅ Move to Cart (wishlist → cart)
- ✅ Cart badge with live count
- ✅ Responsive mobile + desktop design
- ✅ CSS animations and transitions
- ✅ Toast notifications
