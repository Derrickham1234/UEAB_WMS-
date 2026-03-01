-- Table 10: AUDIT_LOGS
CREATE TABLE audit_logs (
    id NUMBER(10) PRIMARY KEY,
    user_id NUMBER(10),
    action VARCHAR2(100) NOT NULL,
    details VARCHAR2(2000),
    ip_address VARCHAR2(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create sequence
CREATE SEQUENCE audit_logs_seq START WITH 1 INCREMENT BY 1;

-- Create trigger
CREATE OR REPLACE TRIGGER audit_logs_trg
BEFORE INSERT ON audit_logs
FOR EACH ROW
BEGIN
  SELECT audit_logs_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

COMMIT;
