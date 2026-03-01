-- Simple version - run each statement one at a time

-- Step 1: Create USERS table first (no foreign key)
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

-- Step 2: Create WATER_SOURCES table
CREATE TABLE water_sources (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    source_type VARCHAR2(50) NOT NULL,
    location VARCHAR2(100),
    capacity_liters NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 3: Create TANKS table
CREATE TABLE tanks (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    location VARCHAR2(100),
    capacity_liters NUMBER(20, 2) NOT NULL,
    current_level NUMBER(20, 2) DEFAULT 0,
    source_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 4: Create DISTRIBUTION_ZONES table
CREATE TABLE distribution_zones (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    zone_type VARCHAR2(50) NOT NULL,
    description VARCHAR2(200),
    tank_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 5: Create WATER_METERS table
CREATE TABLE water_meters (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_number VARCHAR2(50) UNIQUE NOT NULL,
    zone_id NUMBER(10),
    current_reading NUMBER(20, 4) DEFAULT 0,
    last_reading_date TIMESTAMP,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 6: Create MAINTENANCE_RECORDS table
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

-- Step 7: Create SOURCE_READINGS table
CREATE TABLE source_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id NUMBER(10),
    flow_rate NUMBER(20, 2) DEFAULT 0,
    pressure NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'normal',
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 8: Create TANK_READINGS table
CREATE TABLE tank_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tank_id NUMBER(10),
    level_liters NUMBER(20, 2),
    percentage NUMBER(5, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 9: Create METER_READINGS table
CREATE TABLE meter_readings (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id NUMBER(10),
    reading_cubic_meters NUMBER(20, 4),
    consumption_liters NUMBER(20, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 10: Create AUDIT_LOGS table
CREATE TABLE audit_logs (
    id NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id NUMBER(10),
    action VARCHAR2(100) NOT NULL,
    details CLOB,
    ip_address VARCHAR2(50),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMIT;
