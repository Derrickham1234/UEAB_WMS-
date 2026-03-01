-- Table 6: MAINTENANCE_RECORDS
CREATE TABLE maintenance_records (
    id NUMBER(10) PRIMARY KEY,
    title VARCHAR2(200) NOT NULL,
    description VARCHAR2(2000),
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

-- Create sequence
CREATE SEQUENCE maintenance_records_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER maintenance_records_trg
BEFORE INSERT ON maintenance_records
FOR EACH ROW
BEGIN
  SELECT maintenance_records_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- Insert sample maintenance records
INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Fix leaking pipe at Hostel A', 'Pipe burst in the main line', 'repair', 'high', 'pending', 'Hostel A', 'John Doe', 'Plumbing Team', 500);

INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Routine inspection of borehole', 'Monthly inspection', 'inspection', 'normal', 'completed', 'Main Borehole', 'Jane Smith', 'Maintenance Team', 200);

INSERT INTO maintenance_records (title, description, record_type, priority, status, location, reported_by, assigned_to, cost) 
VALUES ('Replace faulty meter MTR003', 'Meter not recording accurately', 'repair', 'normal', 'in_progress', 'Hospital', 'Mike Johnson', 'Technical Team', 350);

COMMIT;
