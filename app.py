"""
UEAB Water Management System
Main Flask Application with Role-Based Login
Using SQLite Database
"""
from flask import Flask, render_template, request, redirect, url_for, flash, jsonify, session
from flask_sqlalchemy import SQLAlchemy
from datetime import datetime, timedelta
from functools import wraps
import os

app = Flask(__name__)
app.config['SECRET_KEY'] = 'ueab-water-management-secret-key-2024'

# SQLite Database Configuration
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///water_management.db'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db = SQLAlchemy(app)

# ==================== HELPER FUNCTIONS ====================

def login_required(f):
    """Decorator to require login"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please log in to access this page.', 'error')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function

def role_required(allowed_roles):
    """Decorator to require specific roles"""
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if 'user_id' not in session:
                flash('Please log in to access this page.', 'error')
                return redirect(url_for('login'))
            if session.get('role') not in allowed_roles:
                flash('You do not have permission to access this page.', 'error')
                return redirect(url_for('index'))
            return f(*args, **kwargs)
        return decorated_function
    return decorator

# ==================== DATABASE MODELS ====================

class WaterSource(db.Model):
    """Water sources: boreholes, rainwater harvesting, etc."""
    __tablename__ = 'water_sources'
    
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    source_type = db.Column(db.String(50), nullable=False)
    location = db.Column(db.String(100))
    capacity_liters = db.Column(db.Float, default=0)
    status = db.Column(db.String(20), default='active')
    created_at = db.Column(db.DateTime, default=datetime.now)
    
    tanks = db.relationship('Tank', backref='source', lazy=True)
    readings = db.relationship('SourceReading', backref='source', lazy=True)

class Tank(db.Model):
    """Water storage tanks/reservoirs"""
    __tablename__ = 'tanks'
    
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    location = db.Column(db.String(100))
    capacity_liters = db.Column(db.Float, nullable=False)
    current_level = db.Column(db.Float, default=0)
    source_id = db.Column(db.Integer, db.ForeignKey('water_sources.id'))
    status = db.Column(db.String(20), default='active')
    created_at = db.Column(db.DateTime, default=datetime.now)
    
    distributions = db.relationship('DistributionZone', backref='tank', lazy=True)
    readings = db.relationship('TankReading', backref='tank', lazy=True)

class DistributionZone(db.Model):
    """Water distribution zones"""
    __tablename__ = 'distribution_zones'
    
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    zone_type = db.Column(db.String(50), nullable=False)
    description = db.Column(db.String(200))
    tank_id = db.Column(db.Integer, db.ForeignKey('tanks.id'))
    status = db.Column(db.String(20), default='active')
    created_at = db.Column(db.DateTime, default=datetime.now)
    
    meters = db.relationship('WaterMeter', backref='zone', lazy=True)

class WaterMeter(db.Model):
    """Water meters for tracking consumption"""
    __tablename__ = 'water_meters'
    
    id = db.Column(db.Integer, primary_key=True)
    meter_number = db.Column(db.String(50), unique=True)
    zone_id = db.Column(db.Integer, db.ForeignKey('distribution_zones.id'))
    current_reading = db.Column(db.Float, default=0)
    last_reading_date = db.Column(db.DateTime)
    status = db.Column(db.String(20), default='active')
    created_at = db.Column(db.DateTime, default=datetime.now)
    
    readings = db.relationship('MeterReading', backref='meter', lazy=True)

class SourceReading(db.Model):
    """Readings from water sources"""
    __tablename__ = 'source_readings'
    
    id = db.Column(db.Integer, primary_key=True)
    source_id = db.Column(db.Integer, db.ForeignKey('water_sources.id'))
    flow_rate = db.Column(db.Float, default=0)
    pressure = db.Column(db.Float, default=0)
    status = db.Column(db.String(20), default='normal')
    reading_time = db.Column(db.DateTime, default=datetime.now)

class TankReading(db.Model):
    """Tank level readings"""
    __tablename__ = 'tank_readings'
    
    id = db.Column(db.Integer, primary_key=True)
    tank_id = db.Column(db.Integer, db.ForeignKey('tanks.id'))
    level_liters = db.Column(db.Float)
    percentage = db.Column(db.Float)
    reading_time = db.Column(db.DateTime, default=datetime.now)

class MeterReading(db.Model):
    """Meter consumption readings"""
    __tablename__ = 'meter_readings'
    
    id = db.Column(db.Integer, primary_key=True)
    meter_id = db.Column(db.Integer, db.ForeignKey('water_meters.id'))
    reading_cubic_meters = db.Column(db.Float)
    consumption_liters = db.Column(db.Float)
    reading_time = db.Column(db.DateTime, default=datetime.now)

class MaintenanceRecord(db.Model):
    """Maintenance and repair records"""
    __tablename__ = 'maintenance_records'
    
    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    record_type = db.Column(db.String(50), nullable=False)
    priority = db.Column(db.String(20), default='normal')
    status = db.Column(db.String(20), default='pending')
    location = db.Column(db.String(100))
    reported_by = db.Column(db.String(100))
    assigned_to = db.Column(db.String(100))
    cost = db.Column(db.Float, default=0)
    created_at = db.Column(db.DateTime, default=datetime.now)
    completed_at = db.Column(db.DateTime)

class User(db.Model):
    """System users"""
    __tablename__ = 'users'
    
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(50), unique=True, nullable=False)
    password = db.Column(db.String(200), nullable=False)
    full_name = db.Column(db.String(100))
    role = db.Column(db.String(20), default='staff')
    email = db.Column(db.String(100))
    status = db.Column(db.String(20), default='active')
    created_at = db.Column(db.DateTime, default=datetime.now)

class AuditLog(db.Model):
    """Audit trail for all system changes"""
    __tablename__ = 'audit_logs'
    
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'))
    action = db.Column(db.String(100), nullable=False)
    details = db.Column(db.Text)
    ip_address = db.Column(db.String(50))
    timestamp = db.Column(db.DateTime, default=datetime.now)
    
    user = db.relationship('User', backref='audit_logs')

# ==================== AUTH ROUTES ====================

@app.route('/login', methods=['GET', 'POST'])
def login():
    """Login page"""
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        
        user = User.query.filter_by(username=username).first()
        
        if user and user.password == password and user.status == 'active':
            session['user_id'] = user.id
            session['username'] = user.username
            session['full_name'] = user.full_name
            session['role'] = user.role
            
            flash(f'Welcome back, {user.full_name}!', 'success')
            return redirect(url_for('index'))
        else:
            flash('Invalid username or password.', 'error')
    
    return render_template('login.html')

@app.route('/register', methods=['GET', 'POST'])
def register():
    """Registration page"""
    if 'user_id' in session:
        return redirect(url_for('index'))
    
    if request.method == 'POST':
        username = request.form['username']
        full_name = request.form['full_name']
        email = request.form['email']
        password = request.form['password']
        confirm_password = request.form['confirm_password']
        role = request.form.get('role', 'staff')
        
        if not username or not full_name or not email or not password:
            flash('All fields are required.', 'error')
            return render_template('register.html')
        
        if password != confirm_password:
            flash('Passwords do not match.', 'error')
            return render_template('register.html')
        
        if len(password) < 6:
            flash('Password must be at least 6 characters.', 'error')
            return render_template('register.html')
        
        existing_user = User.query.filter_by(username=username).first()
        if existing_user:
            flash('Username already exists.', 'error')
            return render_template('register.html')
        
        new_user = User(
            username=username,
            password=password,
            full_name=full_name,
            email=email,
            role=role,
            status='active'
        )
        
        db.session.add(new_user)
        db.session.commit()
        
        flash('Registration successful! Please log in.', 'success')
        return redirect(url_for('login'))
    
    return render_template('register.html')

@app.route('/logout')
def logout():
    """Logout"""
    session.clear()
    flash('You have been logged out successfully.', 'success')
    return redirect(url_for('login'))

@app.route('/settings', methods=['GET', 'POST'])
@login_required
def settings():
    """User settings page"""
    user = User.query.get(session['user_id'])
    
    if request.method == 'POST':
        action = request.form.get('action')
        
        if action == 'update_profile':
            user.full_name = request.form.get('full_name')
            user.email = request.form.get('email')
            db.session.commit()
            session['full_name'] = user.full_name
            flash('Profile updated successfully!', 'success')
            
        elif action == 'change_password':
            current_password = request.form.get('current_password')
            new_password = request.form.get('new_password')
            confirm_password = request.form.get('confirm_password')
            
            if user.password != current_password:
                flash('Current password is incorrect.', 'error')
            elif new_password != confirm_password:
                flash('New passwords do not match.', 'error')
            elif len(new_password) < 6:
                flash('Password must be at least 6 characters.', 'error')
            else:
                user.password = new_password
                db.session.commit()
                flash('Password changed successfully!', 'success')
    
    return render_template('settings.html', user=user)

# ==================== MAIN ROUTES ====================

@app.route('/')
@login_required
def index():
    """Dashboard - Main page"""
    total_sources = WaterSource.query.filter_by(status='active').count()
    total_tanks = Tank.query.filter_by(status='active').count()
    total_zones = DistributionZone.query.filter_by(status='active').count()
    total_meters = WaterMeter.query.filter_by(status='active').count()
    
    tanks = Tank.query.all()
    total_capacity = sum(t.capacity_liters for t in tanks)
    total_current = sum(t.current_level for t in tanks)
    overall_level = (total_current / total_capacity * 100) if total_capacity > 0 else 0
    
    recent_maintenance = MaintenanceRecord.query.order_by(
        MaintenanceRecord.created_at.desc()
    ).limit(5).all()
    
    low_tanks = Tank.query.filter(
        Tank.current_level < (Tank.capacity_liters * 0.2),
        Tank.status == 'active'
    ).all()
    
    pending_maintenance = MaintenanceRecord.query.filter(
        MaintenanceRecord.status.in_(['pending', 'in_progress'])
    ).count()
    
    return render_template('index.html',
                         total_sources=total_sources,
                         total_tanks=total_tanks,
                         total_zones=total_zones,
                         total_meters=total_meters,
                         overall_level=round(overall_level, 1),
                         recent_maintenance=recent_maintenance,
                         low_tanks=low_tanks,
                         pending_maintenance=pending_maintenance,
                         now=datetime.now())

# Source Management Routes
@app.route('/sources')
@login_required
def sources():
    """Water sources list"""
    sources = WaterSource.query.all()
    return render_template('sources.html', sources=sources)

@app.route('/sources/add', methods=['POST'])
@login_required
@role_required(['admin', 'manager', 'management_staff'])
def add_source():
    """Add new water source"""
    source = WaterSource(
        name=request.form['name'],
        source_type=request.form['source_type'],
        location=request.form.get('location'),
        capacity_liters=float(request.form.get('capacity_liters', 0))
    )
    db.session.add(source)
    db.session.commit()
    flash('Water source added successfully!', 'success')
    return redirect(url_for('sources'))

@app.route('/sources/<int:id>/delete')
@login_required
@role_required(['admin'])
def delete_source(id):
    """Delete water source"""
    source = WaterSource.query.get_or_404(id)
    db.session.delete(source)
    db.session.commit()
    flash('Water source deleted!', 'success')
    return redirect(url_for('sources'))

# Tank Management Routes
@app.route('/tanks')
@login_required
def tanks():
    """Tanks list"""
    tanks = Tank.query.all()
    sources = WaterSource.query.filter_by(status='active').all()
    return render_template('tanks.html', tanks=tanks, sources=sources)

@app.route('/tanks/add', methods=['POST'])
@login_required
@role_required(['admin', 'manager', 'management_staff'])
def add_tank():
    """Add new tank"""
    tank = Tank(
        name=request.form['name'],
        location=request.form.get('location'),
        capacity_liters=float(request.form['capacity_liters']),
        current_level=float(request.form.get('current_level', 0)),
        source_id=int(request.form['source_id']) if request.form.get('source_id') else None
    )
    db.session.add(tank)
    db.session.commit()
    flash('Tank added successfully!', 'success')
    return redirect(url_for('tanks'))

@app.route('/tanks/<int:id>/update_level', methods=['POST'])
@login_required
def update_tank_level(id):
    """Update tank level"""
    tank = Tank.query.get_or_404(id)
    tank.current_level = float(request.form['current_level'])
    db.session.commit()
    flash('Tank level updated!', 'success')
    return redirect(url_for('tanks'))

@app.route('/tanks/<int:id>/delete')
@login_required
@role_required(['admin'])
def delete_tank(id):
    """Delete tank"""
    tank = Tank.query.get_or_404(id)
    db.session.delete(tank)
    db.session.commit()
    flash('Tank deleted!', 'success')
    return redirect(url_for('tanks'))

# Distribution Zones Routes
@app.route('/zones')
@login_required
def zones():
    """Distribution zones list"""
    zones = DistributionZone.query.all()
    tanks = Tank.query.filter_by(status='active').all()
    return render_template('zones.html', zones=zones, tanks=tanks)

@app.route('/zones/add', methods=['POST'])
@login_required
@role_required(['admin', 'manager', 'management_staff'])
def add_zone():
    """Add new distribution zone"""
    zone = DistributionZone(
        name=request.form['name'],
        zone_type=request.form['zone_type'],
        description=request.form.get('description'),
        tank_id=int(request.form['tank_id']) if request.form.get('tank_id') else None
    )
    db.session.add(zone)
    db.session.commit()
    flash('Distribution zone added successfully!', 'success')
    return redirect(url_for('zones'))

@app.route('/zones/<int:id>/delete')
@login_required
@role_required(['admin'])
def delete_zone(id):
    """Delete distribution zone"""
    zone = DistributionZone.query.get_or_404(id)
    db.session.delete(zone)
    db.session.commit()
    flash('Distribution zone deleted!', 'success')
    return redirect(url_for('zones'))

# Meters Routes
@app.route('/meters')
@login_required
def meters():
    """Water meters list"""
    meters = WaterMeter.query.all()
    zones = DistributionZone.query.filter_by(status='active').all()
    return render_template('meters.html', meters=meters, zones=zones)

@app.route('/meters/add', methods=['POST'])
@login_required
@role_required(['admin', 'manager', 'management_staff'])
def add_meter():
    """Add new water meter"""
    meter = WaterMeter(
        meter_number=request.form['meter_number'],
        zone_id=int(request.form['zone_id']) if request.form.get('zone_id') else None,
        current_reading=float(request.form.get('current_reading', 0))
    )
    db.session.add(meter)
    db.session.commit()
    flash('Water meter added successfully!', 'success')
    return redirect(url_for('meters'))

@app.route('/meters/<int:id>/reading', methods=['POST'])
@login_required
def add_meter_reading(id):
    """Add meter reading"""
    meter = WaterMeter.query.get_or_404(id)
    new_reading = float(request.form['reading'])
    
    consumption = new_reading - meter.current_reading
    
    reading = MeterReading(
        meter_id=meter.id,
        reading_cubic_meters=new_reading,
        consumption_liters=consumption * 1000
    )
    
    meter.current_reading = new_reading
    meter.last_reading_date = datetime.now()
    
    db.session.add(reading)
    db.session.commit()
    flash('Meter reading added successfully!', 'success')
    return redirect(url_for('meters'))

@app.route('/meters/<int:id>/delete')
@login_required
@role_required(['admin'])
def delete_meter(id):
    """Delete water meter"""
    meter = WaterMeter.query.get_or_404(id)
    db.session.delete(meter)
    db.session.commit()
    flash('Water meter deleted!', 'success')
    return redirect(url_for('meters'))

# Maintenance Routes
@app.route('/maintenance')
@login_required
def maintenance():
    """Maintenance records list"""
    records = MaintenanceRecord.query.order_by(MaintenanceRecord.created_at.desc()).all()
    return render_template('maintenance.html', records=records)

@app.route('/maintenance/add', methods=['POST'])
@login_required
def add_maintenance():
    """Add new maintenance record"""
    record = MaintenanceRecord(
        title=request.form['title'],
        description=request.form.get('description'),
        record_type=request.form['record_type'],
        priority=request.form.get('priority', 'normal'),
        location=request.form.get('location'),
        reported_by=request.form.get('reported_by'),
        assigned_to=request.form.get('assigned_to'),
        cost=float(request.form.get('cost', 0))
    )
    db.session.add(record)
    db.session.commit()
    flash('Maintenance record added successfully!', 'success')
    return redirect(url_for('maintenance'))

@app.route('/maintenance/<int:id>/update', methods=['POST'])
@login_required
@role_required(['admin', 'manager', 'management_staff'])
def update_maintenance(id):
    """Update maintenance record status"""
    record = MaintenanceRecord.query.get_or_404(id)
    record.status = request.form['status']
    if request.form['status'] == 'completed':
        record.completed_at = datetime.now()
    db.session.commit()
    flash('Maintenance record updated!', 'success')
    return redirect(url_for('maintenance'))

@app.route('/maintenance/<int:id>/delete')
@login_required
@role_required(['admin'])
def delete_maintenance(id):
    """Delete maintenance record"""
    record = MaintenanceRecord.query.get_or_404(id)
    db.session.delete(record)
    db.session.commit()
    flash('Maintenance record deleted!', 'success')
    return redirect(url_for('maintenance'))

# Reports Routes
@app.route('/reports')
@login_required
def reports():
    """Reports and analytics"""
    end_date = datetime.now()
    start_date = end_date - timedelta(days=30)
    
    readings = MeterReading.query.filter(
        MeterReading.reading_time >= start_date
    ).all()
    
    total_consumption = sum(r.consumption_liters for r in readings)
    
    zone_consumption = {}
    for reading in readings:
        if reading.meter and reading.meter.zone:
            zone_name = reading.meter.zone.name
            zone_consumption[zone_name] = zone_consumption.get(zone_name, 0) + reading.consumption_liters
    
    total_maintenance = MaintenanceRecord.query.count()
    completed_maintenance = MaintenanceRecord.query.filter_by(status='completed').count()
    pending_maintenance = MaintenanceRecord.query.filter(
        MaintenanceRecord.status.in_(['pending', 'in_progress'])
    ).count()
    
    daily_consumption = {}
    for reading in readings:
        date_key = reading.reading_time.strftime('%Y-%m-%d')
        daily_consumption[date_key] = daily_consumption.get(date_key, 0) + reading.consumption_liters
    
    return render_template('reports.html',
                         total_consumption=total_consumption,
                         zone_consumption=zone_consumption,
                         total_maintenance=total_maintenance,
                         completed_maintenance=completed_maintenance,
                         pending_maintenance=pending_maintenance,
                         daily_consumption=daily_consumption)

# API Routes for real-time data
@app.route('/api/tank_levels')
@login_required
def api_tank_levels():
    """API endpoint for tank levels"""
    tanks = Tank.query.all()
    data = [{
        'name': t.name,
        'capacity': t.capacity_liters,
        'current': t.current_level,
        'percentage': round((t.current_level / t.capacity_liters * 100), 1) if t.capacity_liters > 0 else 0
    } for t in tanks]
    return jsonify(data)

@app.route('/api/consumption')
@login_required
def api_consumption():
    """API endpoint for consumption data"""
    end_date = datetime.now()
    start_date = end_date - timedelta(days=7)
    
    readings = MeterReading.query.filter(
        MeterReading.reading_time >= start_date
    ).all()
    
    daily_data = {}
    for reading in readings:
        date_key = reading.reading_time.strftime('%Y-%m-%d')
        daily_data[date_key] = daily_data.get(date_key, 0) + reading.consumption_liters
    
    return jsonify(daily_data)

# ==================== INITIALIZATION ====================

def init_db():
    """Initialize database with sample data"""
    with app.app_context():
        db.create_all()
        
        # Check if data exists
        if not WaterSource.query.first():
            # Add sample water sources
            borehole1 = WaterSource(name='Main Borehole', source_type='borehole', 
                                   location='Campus Center', capacity_liters=500000)
            borehole2 = WaterSource(name='East Borehole', source_type='borehole',
                                   location='East Campus', capacity_liters=300000)
            rainwater = WaterSource(name='Rainwater Harvest', source_type='rainwater',
                                   location='Library Roof', capacity_liters=100000)
            
            db.session.add_all([borehole1, borehole2, rainwater])
            db.session.commit()
            
            # Add sample tanks
            tank1 = Tank(name='Main Reservoir', location='Water Station',
                        capacity_liters=1000000, current_level=750000, source_id=borehole1.id)
            tank2 = Tank(name='Hospital Tank', location='Hospital',
                        capacity_liters=200000, current_level=180000, source_id=borehole1.id)
            tank3 = Tank(name='Hostel Block A Tank', location='Hostel A',
                        capacity_liters=150000, current_level=30000, source_id=borehole2.id)
            tank4 = Tank(name='Farm Tank', location='Farm',
                        capacity_liters=500000, current_level=400000, source_id=rainwater.id)
            
            db.session.add_all([tank1, tank2, tank3, tank4])
            db.session.commit()
            
            # Add sample zones
            zones = [
                DistributionZone(name='Main Hostel Block', zone_type='hostel',
                               description='Main student hostels', tank_id=tank1.id),
                DistributionZone(name='Lecture Halls Complex', zone_type='lecture_hall',
                               description='All lecture halls', tank_id=tank1.id),
                DistributionZone(name='UEAB Hospital', zone_type='hospital',
                               description='University hospital', tank_id=tank2.id),
                DistributionZone(name='Cafeteria', zone_type='cafeteria',
                               description='Main cafeteria', tank_id=tank1.id),
                DistributionZone(name='Staff Houses', zone_type='staff_house',
                               description='Staff residential area', tank_id=tank3.id),
                DistributionZone(name='Agricultural Farm', zone_type='farm',
                               description='Campus farm', tank_id=tank4.id),
            ]
            
            db.session.add_all(zones)
            db.session.commit()
            
            # Add sample meters
            meters = [
                WaterMeter(meter_number='MTR001', zone_id=1, current_reading=1250.5),
                WaterMeter(meter_number='MTR002', zone_id=2, current_reading=890.2),
                WaterMeter(meter_number='MTR003', zone_id=3, current_reading=456.8),
                WaterMeter(meter_number='MTR004', zone_id=4, current_reading=234.5),
                WaterMeter(meter_number='MTR005', zone_id=5, current_reading=678.9),
                WaterMeter(meter_number='MTR006', zone_id=6, current_reading=156.3),
            ]
            
            db.session.add_all(meters)
            db.session.commit()
            
            # Add sample maintenance records
            maintenance = [
                MaintenanceRecord(title='Fix leaking pipe at Hostel A',
                                description='Pipe burst in the main line',
                                record_type='repair', priority='high',
                                location='Hostel A', reported_by='John Doe',
                                assigned_to='Plumbing Team', cost=500),
                MaintenanceRecord(title='Routine inspection of borehole',
                                description='Monthly inspection',
                                record_type='inspection', priority='normal',
                                location='Main Borehole', reported_by='Jane Smith',
                                assigned_to='Maintenance Team', cost=200),
                MaintenanceRecord(title='Replace faulty meter MTR003',
                                description='Meter not recording accurately',
                                record_type='repair', priority='normal',
                                location='Hospital', reported_by='Mike Johnson',
                                assigned_to='Technical Team', cost=350),
            ]
            
            db.session.add_all(maintenance)
            db.session.commit()
            
            # Add default users with different roles
            users = [
                User(username='admin', password='admin123',
                    full_name='System Administrator', role='admin',
                    email='admin@ueab.edu'),
                User(username='manager', password='manager123',
                    full_name='Water Manager', role='manager',
                    email='manager@ueab.edu'),
                User(username='staff', password='staff123',
                    full_name='Maintenance Staff', role='staff',
                    email='staff@ueab.edu'),
            ]
            
            db.session.add_all(users)
            db.session.commit()
            
            print("Database initialized with sample data!")

if __name__ == '__main__':
    init_db()
    app.run(debug=True, port=5000)
