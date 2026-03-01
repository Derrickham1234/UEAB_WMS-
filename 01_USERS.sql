-- Table 1: USERS (Oracle 12c and older compatible)
CREATE TABLE users (
    id NUMBER(10) PRIMARY KEY,
    username VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(200) NOT NULL,
    full_name VARCHAR2(100),
    role VARCHAR2(20) DEFAULT 'staff',
    email VARCHAR2(100),
    status VARCHAR2(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE users_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER users_trg
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
  SELECT users_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- Insert default users
INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('admin', 'admin123', 'System Administrator', 'admin', 'admin@ueab.edu', 'active');

INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('manager', 'manager123', 'Water Manager', 'manager', 'manager@ueab.edu', 'active');

INSERT INTO users (username, password, full_name, role, email, status) 
VALUES ('staff', 'staff123', 'Maintenance Staff', 'staff', 'staff@ueab.edu', 'active');

COMMIT;
