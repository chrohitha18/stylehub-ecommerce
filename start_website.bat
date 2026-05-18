@echo off
echo Starting StyleHub Backend on port 5000...
start cmd /k "cd /d %~dp0 && call .venv\Scripts\activate.bat && cd ecommerce\backend && python app.py"

echo Starting StyleHub Frontend on port 3000...
start cmd /k "cd ecommerce\frontend && python -m http.server 3000"

echo.
echo ========================================================
echo STYLEHUB E-COMMERCE IS STARTING
echo ========================================================
echo.
echo Backend API will be running at:   http://localhost:5000
echo Frontend will be available at:    http://localhost:3000
echo.
echo Please keep both command prompt windows open while using the website.
echo ========================================================
echo.
pause
