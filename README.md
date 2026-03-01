# UEAB Water Management System

A comprehensive web-based system for managing water resources across the University of Eastern Africa, Baraton (UEAB) campus.

## Features

- **Water Source Management** - Manage boreholes, rainwater harvesting, and municipal water sources
- **Storage Management** - Track tank levels and capacity across the campus
- **Distribution Control** - Monitor water flow to hostels, lecture halls, hospital, cafeteria, farms, and staff houses
- **Metering Module** - Track water consumption per zone with digital meters
- **Maintenance Management** - Report faults, schedule repairs, and track maintenance history
- **Reports & Analytics** - Daily/weekly/monthly usage reports with visual charts

## Technology Stack

- **Backend**: Python Flask
- **Database**: SQLite
- **Frontend**: HTML, CSS, JavaScript
- **Charts**: Chart.js for visualizations
- **UI Framework**: Bootstrap 5

## Installation

1. Install Python dependencies:
```
bash
pip install -r requirements.txt
```

2. Run the application:
```
bash
python app.py
```

3. Open your browser and navigate to:
```
http://localhost:5000
```

## Default Login (Role-Based)

### Pre-configured Accounts
- **Admin**: admin / admin123 (Full Access)
- **Manager**: manager / manager123 (Add/Edit permissions)
- **Staff**: staff / staff123 (View/Update permissions)

### New User Registration
New users can register themselves by clicking "Create New Account" on the login page. 
- New users are assigned the "Staff" role by default
- Admin role can only be assigned by an existing admin
- Password must be at least 6 characters

## Role Permissions

| Feature | Admin | Manager | Staff |
|---------|-------|---------|-------|
| View Dashboard | ✓ | ✓ | ✓ |
| View All Pages | ✓ | ✓ | ✓ |
| Add Records | ✓ | ✓ | ✓ |
| Update Records | ✓ | ✓ | ✓ |
| Delete Records | ✓ | ✗ | ✗ |
| User Management | ✓ | ✗ | ✗ |

## Project Structure

```
UEAB Water Management System/
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── README.md             # This file
├── TODO.md               # Development plan
└── templates/
    ├── base.html         # Base template
    ├── index.html        # Dashboard
    ├── sources.html      # Water sources management
    ├── tanks.html        # Tanks & storage management
    ├── zones.html        # Distribution zones
    ├── meters.html       # Water meters
    ├── maintenance.html  # Maintenance records
    └── reports.html      # Reports & analytics
```

## Modules

### Dashboard
- Overview of water storage capacity
- Quick statistics (sources, tanks, zones, meters)
- Active alerts for low tank levels
- Recent maintenance activities

### Water Sources
- Add/delete water sources (boreholes, rainwater, municipal)
- Track source capacity and status
- View source details and location

### Tanks & Storage
- Manage water storage tanks
- Update tank levels
- View individual tank capacity and current level
- Visual water level indicators

### Distribution Zones
- Manage water distribution zones:
  - Hostels
  - Lecture Halls
  - UEAB Hospital
  - Cafeteria
  - Staff Houses
  - Agricultural Farm

### Water Meters
- Add and manage water meters
- Record meter readings
- Track consumption per zone

### Maintenance
- Create maintenance requests
- Track repair status (pending, in progress, completed)
- Assign tasks to personnel
- Track costs

### Reports
- Total consumption analytics
- Consumption by zone breakdown
- Daily consumption charts
- Maintenance statistics

## Future Improvements

- IoT sensors for real-time monitoring
- Mobile app for reporting leaks
- AI-based demand prediction
- Integration with power & billing systems

## License

This project is for educational purposes.
