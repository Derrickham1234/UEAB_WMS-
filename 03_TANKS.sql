-- Table 3: TANKS
CREATE TABLE tanks (
    id NUMBER(10) PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    location VARCHAR2(100),
    capacity_liters NUMBER(20, 2) NOT NULL,
    current_level NUMBER(20, 2) DEFAULT 0,
    source_id NUMBER(10),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE tanks_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER tanks_trg
BEFORE INSERT ON tanks
FOR EACH ROW
BEGIN
  SELECT tanks_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- Insert sample tanks
INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Main Reservoir', 'Water Station', 1000000, 750000, 1, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Hospital Tank', 'Hospital', 200000, 180000, 1, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Hostel Block A Tank', 'Hostel A', 150000, 30000, 2, 'active');

INSERT INTO tanks (name, location, capacity_liters, current_level, source_id, status) 
VALUES ('Farm Tank', 'Farm', 500000, 400000, 3, 'active');

COMMIT;
