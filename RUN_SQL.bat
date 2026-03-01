@echo off
echo ========================================
echo UEAB Water Management System
echo Oracle Database Setup Script
echo ========================================
echo.
echo This script will help you run the SQL commands.
echo.
echo Option 1: Using SQL Developer Extension in VS Code
echo 1. Open VS Code
echo 2. Press Ctrl+Shift+P 
echo 3. Type "SQLTools: Connect" and select UEAB_WMS
echo 4. Open CREATE_TABLES.sql
echo 5. Press Ctrl+Enter to run
echo.
echo Option 2: Using SQLPLUS (if available)
echo Run: sqlplus UEAB_WMS/Derrick@2894@localhost:1521/XE @CREATE_TABLES.sql
echo.
echo Option 3: Using SQL Developer
echo 1. Open Oracle SQL Developer
echo 2. Connect using:
echo    - Username: UEAB_WMS
echo    - Password: Derrick@2894
echo    - Host: localhost
echo    - Port: 1521
echo    - Service: XE
echo 3. Open CREATE_TABLES.sql and run it (F5)
echo.
pause
