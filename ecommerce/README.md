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
2. **MySQL** → https://dev.mysql.com/downloads/mysql/ (Community Server)
3. **VS Code** → https://code.visualstudio.com
4. **Node.js** → NOT required (we use Python)

**VS Code Extensions to install:**
- Python (Microsoft)
- MySQL (by cweijan) — optional, for viewing DB

---

### Step 2 – Set Up MySQL Database

1. Open MySQL command line or MySQL Workbench
2. Run the schema file:

```sql
-- In MySQL shell:
source /path/to/ecommerce/backend/schema.sql;
-- OR copy-paste the contents of schema.sql into MySQL Workbench and run
```

Or use MySQL CLI:
```bash
mysql -u root -p < backend/schema.sql
```

This creates the `stylehub` database with all tables and 38+ sample products.

---

### Step 3 – Configure the Backend

```bash
# In VS Code terminal, go to the backend folder:
cd ecommerce/backend

# Copy the environment template:
cp .env.example .env
```

Open `.env` and fill in your MySQL password:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=YOUR_MYSQL_PASSWORD_HERE
DB_NAME=stylehub
JWT_SECRET_KEY=stylehub-super-secret-key-2025
```

---

### Step 4 – Install Python Dependencies

```bash
# In the backend folder, create a virtual environment:
python -m venv venv

# Activate it:
# On Windows:
venv\Scripts\activate
# On Mac/Linux:
source venv/bin/activate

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

**Easiest way:** Install the **Live Server** extension in VS Code, then:
1. Right-click `frontend/index.html`
2. Click "Open with Live Server"
3. Browser opens at `http://127.0.0.1:5500/frontend/index.html`

**Alternative:** Just open `frontend/index.html` directly in your browser (double-click the file).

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

### Frontend → Netlify (Free)

1. Go to https://netlify.com and sign up
2. Drag and drop the `frontend/` folder onto the Netlify dashboard
3. Done! You get a URL like `https://stylehub-abc123.netlify.app`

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
   - **Root Directory:** `backend`
   - **Build Command:** `pip install -r requirements.txt`
   - **Start Command:** `python app.py`
5. Add Environment Variables (same as your `.env`)
6. Deploy!

---

### MySQL Database → PlanetScale or Clever Cloud

**Option A: PlanetScale (Free tier)**
1. Go to https://planetscale.com
2. Create a database named `stylehub`
3. Run the schema.sql (without the `CREATE DATABASE` line)
4. Get connection string and update your Render env vars

**Option B: Clever Cloud (Free MySQL)**
1. Go to https://clever-cloud.com
2. Create a MySQL addon
3. Get credentials and update env vars

---

## 🐛 Troubleshooting

**"CORS error" in browser console:**
- Make sure Flask backend is running
- Check that `flask-cors` is installed

**"Can't connect to MySQL":**
- Make sure MySQL service is running
- Check username/password in `.env`
- Try: `mysql -u root -p` to test connection

**"ModuleNotFoundError":**
- Make sure venv is activated
- Run `pip install -r requirements.txt` again

**Products not loading:**
- Open browser DevTools → Network tab
- Check if `/api/products` returns data
- Make sure `schema.sql` was run successfully

**Login not working:**
- Check MySQL has the `users` table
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
