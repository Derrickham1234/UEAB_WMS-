-- Table 7-9: READINGS TABLES

-- SOURCE_READINGS
CREATE TABLE source_readings (
    id NUMBER(10) PRIMARY KEY,
    source_id NUMBER(10),
    flow_rate NUMBER(20, 2) DEFAULT 0,
    pressure NUMBER(20, 2) DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'normal',
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE SEQUENCE source_readings_seq START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER source_readings_trg
BEFORE INSERT ON source_readings
FOR EACH ROW
BEGIN
  SELECT source_readings_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- TANK_READINGS
CREATE TABLE tank_readings (
    id NUMBER(10) PRIMARY KEY,
    tank_id NUMBER(10),
    level_liters NUMBER(20, 2),
    percentage NUMBER(5, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE SEQUENCE tank_readings_seq START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER tank_readings_trg
BEFORE INSERT ON tank_readings
FOR EACH ROW
BEGIN
  SELECT tank_readings_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

-- METER_READINGS
CREATE TABLE meter_readings (
    id NUMBER(10) PRIMARY KEY,
    meter_id NUMBER(10),
    reading_cubic_meters NUMBER(20, 4),
    consumption_liters NUMBER(20, 2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE SEQUENCE meter_readings_seq START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER meter_readings_trg
BEFORE INSERT ON meter_readings
FOR EACH ROW
BEGIN
  SELECT meter_readings_seq.NEXTVAL INTO :NEW.id FROM dual;
END;
/

COMMIT;
