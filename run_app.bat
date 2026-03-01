@echo off
echo ========================================
echo UEAB Water Management System
echo ========================================
echo.

REM Use Python from specific path
set PYTHON=C:\Users\pc\AppData\Local\Programs\Python\Python314\python.exe

"%PYTHON%" --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python not found
    pause
    exit /b 1
)

echo Python found. Installing required packages...
"%PYTHON%" -m pip install -r requirements.txt

if %errorlevel% neq 0 (
    echo.
    echo ERROR: Failed to install packages.
    pause
    exit /b 1
)

echo.
echo ========================================
echo Starting UEAB Water Management System
echo ========================================
echo.
echo Open your browser and go to: http://localhost:5000
echo.
echo Default Login: admin / admin123
echo.
echo Press Ctrl+C to stop the server
echo.

"%PYTHON%" app.py

pause
