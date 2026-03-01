-- Table 2: WATER_SOURCES
CREATE TABLE water_sources (
    id NUMBER(10) PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    source_type VARCHAR2(50) NOT NULL,
    location VARCHAR2(100),
    capacity_liters NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE water_sources_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER water_sources_trg
BEFORE INSERT ON water_sources
FOR EACH ROW
BEGIN
  SELECT water_sources_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- Insert sample water sources
INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('Main Borehole', 'borehole', 'Campus Center', 500000, 'active');

INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('East Borehole', 'borehole', 'East Campus', 300000, 'active');

INSERT INTO water_sources (name, source_type, location, capacity_liters, status) 
VALUES ('Rainwater Harvest', 'rainwater', 'Library Roof', 100000, 'active');

COMMIT;
