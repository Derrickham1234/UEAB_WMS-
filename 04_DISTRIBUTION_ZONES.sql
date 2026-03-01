-- Table 4: DISTRIBUTION_ZONES
CREATE TABLE distribution_zones (
    id NUMBER(10) PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    zone_type VARCHAR2(50) NOT NULL,
    description VARCHAR2(200),
    tank_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE distribution_zones_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER distribution_zones_trg
BEFORE INSERT ON distribution_zones
FOR EACH ROW
BEGIN
  SELECT distribution_zones_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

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

COMMIT;
