-- Table 5: WATER_METERS
CREATE TABLE water_meters (
    id NUMBER(10) PRIMARY KEY,
    meter_number VARCHAR2(50) UNIQUE NOT NULL,
    zone_id NUMBER(10),
    current_reading NUMBER(20, 4) DEFAULT 0,
    last_reading_date TIMESTAMP,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE water_meters_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER water_meters_trg
BEFORE INSERT ON water_meters
FOR EACH ROW
BEGIN
  SELECT water_meters_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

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

COMMIT;
