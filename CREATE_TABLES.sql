-- UEAB Water Management System - Oracle SQL Scripts
-- Run these scripts in Oracle SQL Developer to create all required tables

-- 1. WATER_SOURCES table
CREATE TABLE water_sources (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    source_type VARCHAR2(50) NOT NULL,
    Location  VARCHAR2(100),
    capacity_liters NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. TANKS table
CREATE TABLE tanks (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    location VARCHAR2(100),
    capacity_liters NUMBER(20, 2) NOT NULL,
    current_level NUMBER(12, 2) DEFAULT 0,
    source_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_tank_source FOREIGN KEY (source_id) REFERENCES water_sources(id)
);

-- 3. DISTRIBUTION_ZONES table
CREATE TABLE distribution_zones (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    zone_type VARCHAR2(50) NOT NULL,
    description VARCHAR2(200),
    tank_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_zone_tank FOREIGN KEY (tank_id) REFERENCES tanks(id)
);

-- 4. WATER_METERS table
CREATE TABLE water_meters (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_number VARCHAR2(50) UNIQUE NOT NULL,
    zone_id NUMBER(10),
    current_reading NUMBER(20, 4) DEFAULT 0,
    last_reading_date TIMESTAMP,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_meter_zone FOREIGN KEY (zone_id) REFERENCES distribution_zones(id)
);

-- 5. SOURCE_READINGS table
CREATE TABLE source_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id NUMBER(10) NOT NULL,
    flow_rate NUMBER(20, 2) DEFAULT 0,
    pressure NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'normal',
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reading_source FOREIGN KEY (source_id) REFERENCES water_sources(id)
);

-- 6. TANK_READINGS table
CREATE TABLE tank_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tank_id NUMBER(10) NOT NULL,
    level_liters NUMBER(20, 2),
    percentage NUMBER(5, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reading_tank FOREIGN KEY (tank_id) REFERENCES tanks(id)
);

-- 7. METER_READINGS table
CREATE TABLE meter_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id NUMBER(10) NOT NULL,
    reading_cubic_meters NUMBER(20, 4),
    consumption_liters NUMBER(20, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reading_meter FOREIGN KEY (meter_id) REFERENCES water_meters(id)
);

-- 8. MAINTENANCE_RECORDS table
CREATE TABLE maintenance_records (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR2(200) NOT NULL,
    description CLOB,
    record_type VARCHAR2(50) NOT NULL,
    priority VARCHAR2(20) DEFAULT 'normal',
    status VARCHAR2(20) DEFAULT 'pending',
    location VARCHAR2(100),
    reported_by VARCHAR2(100),
    assigned_to VARCHAR2(100),
    cost NUMBER(20, 2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP
);

-- 9. USERS table
CREATE TABLE users (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(200) NOT NULL,
    full_name VARCHAR2(100),
    role VARCHAR2(20) DEFAULT 'staff',
    email VARCHAR2(100),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. AUDIT_LOGS table
CREATE TABLE audit_logs (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id NUMBER(10),
    action VARCHAR2(100) NOT NULL,
    details CLOB,
    ip_address VARCHAR2(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_user FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Insert default users
INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('admin', 'admin123', 'System Administrator', 'admin', 'admin@ueab.edu', 'active');

INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('manager', 'manager123', 'Water Manager', 'manager', 'manager@ueab.edu', 'active');

INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('staff', 'staff123', 'Maintenance Staff', 'staff', 'staff@ueab.edu', 'active');

-- Insert sample water sources
INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('Main Borehole', 'borehole', 'Campus Center', 500000, 'active');

INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('East Borehole', 'borehole', 'East Campus', 300000, 'active');

INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('Rainwater Harvest', 'rainwater', 'Library Roof', 100000, 'active');

-- Insert sample tanks
INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Main Reservoir', 'Water Station', 1000000, 750000, 1, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Hospital Tank', 'Hospital', 200000, 180000, 1, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Hostel Block A Tank', 'Hostel A', 150000, 30000, 2, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Farm Tank', 'Farm', 500000, 400000, 3, 'active');

-- Insert sample distribution zones
INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('Main Hostel Block', 'hostel', 'Main student hostels', 1, 'active');

INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('Lecture Halls Complex', 'lecture_hall', 'All lecture halls', 1, 'active');

INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('UEAB Hospital', 'hospital', 'University hospital', 2, 'active');

INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('Cafeteria', 'cafeteria', 'Main cafeteria', 1, 'active');

INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('Staff Houses', 'staff_house', 'Staff residential area', 3, 'active');

INSERT INTO distribution_zones (name, zone_type, description, tank_id, status) 
VALUES ('Agricultural Farm', 'farm', 'Campus farm', 4, 'active');

-- Insert sample water meters
INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR001', 1, 1250.5, 'active');

INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR002', 2, 890.2, 'active');

INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR003', 3, 456.8, 'active');

INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR004', 4, 234.5, 'active');

INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR005', 5, 678.9, 'active');

INSERT INTO water_meters (meter_number, zone_id, current_reading, status) 
VALUES ('MTR006', 6, 156.3, 'active');

-- Insert sample maintenance records
INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Fix leaking pipe at Hostel A', 'Pipe burst in the main line', 'repair', 'high', 'pending', 'Hostel A', 'John Doe', 'Plumbing Team', 500);

INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Routine inspection of borehole', 'Monthly inspection', 'inspection', 'normal', 'completed', 'Main Borehole', 'Jane Smith', 'Maintenance Team', 200);

INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Replace faulty meter MTR003', 'Meter not recording accurately', 'repair', 'normal', 'in_progress', 'Hospital', 'Mike Johnson', 'Technical Team', 350);

COMMIT;

-- Create indexes for better performance
CREATE INDEX idx_tanks_source ON tanks(source_id);
CREATE INDEX idx_zones_tank ON distribution_zones(tank_id);
CREATE INDEX idx_meters_zone ON water_meters(zone_id);
CREATE INDEX idx_source_readings ON source_readings(source_id);
CREATE INDEX idx_tank_readings ON tank_readings(tank_id);
CREATE INDEX idx_meter_readings ON meter_readings(meter_id);
CREATE INDEX idx_audit_user ON audit_logs(user_id);
