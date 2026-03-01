# Oracle SQL Developer Extension - Connection Setup

## For Oracle SQL Developer Extension (VS Code):

### Option 1: Connect Using SQL Developer Web

1. Open VS Code
2. Look for the Oracle SQL Developer icon in the Activity Bar (left sidebar)
3. Click on "Connections" 
4. Click the "+" button to add a new connection
5. Enter your connection details:

```
Connection Name: UEAB_WMS
Host: localhost
Port: 1521
Service Name: XE
Username: UEAB_WMS
Password: Derrick@2894
```

6. Click "Connect"

### Option 2: Run SQL Directly

Once connected, open `CREATE_TABLES.sql` in VS Code:
- Right-click on the file
- Select "Run Active Statement" or press `Ctrl+Enter`

### Connection Details (Your Settings):
- **Host:** localhost
- **Port:** 1521
- **Service Name:** XE
- **Username:** UEAB_WMS
- **Password:** Derrick@2894

### Alternative: Using SQLTools Extension

You also have `mtxr.sqltools` installed which supports Oracle:

1. Press `Ctrl+Shift+P` to open Command Palette
2. Type "SQLTools: Connect"
3. Select your Oracle connection or create new one
4. Use the same connection details above
