# UEAB Water Management System - Deployment Guide

## PythonAnywhere Deployment Steps

### Step 1: Create PythonAnywhere Account
1. Go to https://www.pythonanywhere.com/
2. Click "Pricing & Signup" 
3. Choose "Beginner" account (Free tier)
4. Sign up with your email

### Step 2: Upload Files to PythonAnywhere

**Option A: Using PythonAnywhere Web Interface**

1. After login, go to the **Files** tab
2. Click "Upload a file" and upload:
   - app.py
   - requirements.txt
3. Create a folder named "templates" and upload all template files:
   - templates/base.html
   - templates/index.html
   - templates/sources.html
   - templates/tanks.html
   - templates/zones.html
   - templates/meters.html
   - templates/maintenance.html
   - templates/reports.html
   - templates/login.html
   - templates/register.html
   - templates/settings.html

**Option B: Using Git (Recommended)**

1. Upload your project to GitHub/GitLab
2. In PythonAnywhere Bash console:
   
```
   git clone https://github.com/yourusername/ueab-water-management.git
   
```

### Step 3: Set Up Virtual Environment

1. Go to **Virtualenvs** tab
2. Create new virtualenv named "wmsenv"
3. Activate it and install requirements:
   
```
   pip install flask flask-sqlalchemy
   
```

### Step 4: Configure Web App

1. Go to **Web** tab
2. Click "Add a new web app"
3. Select "Flask" and your Python version
4. Edit the WSGI configuration file:
   
   Find and replace with:
   
```
python
   import sys
   path = '/home/yourusername/your_project_folder'
   if path not in sys.path:
       sys.path.append(path)
   
   from app import app as application
   
```

5. Edit the Source code field to point to your app.py

### Step 5: Install Dependencies

1. Go to **Bash** console
2. Run:
   
```
   pip install flask flask-sqlalchemy
   
```

### Step 6: Initialize Database

1. In Bash console, run:
   
```
   python
   >>> from app import app, db, init_db
   >>> with app.app_context():
   ...     db.create_all()
   ...     init_db()
   
```

### Step 7: Reload and Access

1. Go to **Web** tab
2. Click "Reload" button
3. Access your app at: https://yourusername.pythonanywhere.com

---

## Alternative: Quick ngrok Deployment (Temporary)

If you want immediate access without signing up:

1. Install ngrok: https://ngrok.com/download
2. Run in terminal:
   
```
   ngrok http 5000
   
```
3. Share the generated URL

---

## Default Login Credentials

After deployment, use these credentials:
- **Admin**: admin / admin123
- **Manager**: manager / manager123  
- **Staff**: staff / staff123
