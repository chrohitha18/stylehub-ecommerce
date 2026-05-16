# Deployment Guide for StyleHub

## Backend (Render or Heroku)

1. Push the repository to GitHub.
2. Create a Render Web Service (or Heroku app).
3. Set the root directory to `backend`.
4. Use these settings:
   - Build command: `pip install -r requirements.txt`
   - Start command: `python app.py`
   - Environment variables:
     - `FLASK_DEBUG=False`
     - `JWT_SECRET_KEY=your-secret-key`
5. The backend will automatically initialize `stylehub.db` on first startup if it does not exist.

## Frontend (Netlify or Vercel)

1. Deploy the `frontend` folder as a static site.
2. If your backend is hosted separately, update `frontend/js/api.js`:
   - Set `window.SH_API_BASE` to your backend URL, for example:
     ```html
     <script>
       window.SH_API_BASE = 'https://your-backend-url.com/api';
     </script>
     <script src="js/api.js"></script>
     ```
3. If the frontend and backend share the same origin, the app will automatically use `window.location.origin + '/api'`.

## Local live site

- Backend: `http://127.0.0.1:5000`
- Frontend: open `frontend/index.html` in your browser or serve `frontend` via Live Server.

## Notes

- This workspace cannot directly publish a public live website on your behalf.
- I have prepared the app so it can run locally and be deployed easily to standard hosting platforms.
