-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

-- Trigger for DRIVERS
CREATE OR REPLACE TRIGGER trg_block_drivers
BEFORE INSERT OR UPDATE OR DELETE ON drivers
FOR EACH ROW
DECLARE
    v_allowed BOOLEAN;
BEGIN
    v_allowed := fn_is_weekday();
    IF NOT v_allowed THEN
        INSERT INTO audit_log (user_name, table_name, operation, result)
        VALUES (USER, 'DRIVERS', 'BLOCKED', 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    END IF;
END;
/

-- Trigger for VEHICLES
CREATE OR REPLACE TRIGGER trg_block_vehicles
BEFORE INSERT OR UPDATE OR DELETE ON vehicles
FOR EACH ROW
DECLARE
    v_allowed BOOLEAN;
BEGIN
    v_allowed := fn_is_weekday();
    IF NOT v_allowed THEN
        INSERT INTO audit_log (user_name, table_name, operation, result)
        VALUES (USER, 'VEHICLES', 'BLOCKED', 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    END IF;
END;
/

-- Trigger for TRIPS
CREATE OR REPLACE TRIGGER trg_block_trips
BEFORE INSERT OR UPDATE OR DELETE ON trips
FOR EACH ROW
DECLARE
    v_allowed BOOLEAN;
BEGIN
    v_allowed := fn_is_weekday();
    IF NOT v_allowed THEN
        INSERT INTO audit_log (user_name, table_name, operation, result)
        VALUES (USER, 'TRIPS', 'BLOCKED', 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    END IF;
END;
/

-- Trigger for FUEL_PURCHASES
CREATE OR REPLACE TRIGGER trg_block_fuel
BEFORE INSERT OR UPDATE OR DELETE ON fuel_purchases
FOR EACH ROW
DECLARE
    v_allowed BOOLEAN;
BEGIN
    v_allowed := fn_is_weekday();
    IF NOT v_allowed THEN
        INSERT INTO audit_log (user_name, table_name, operation, result)
        VALUES (USER, 'FUEL_PURCHASES', 'BLOCKED', 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    END IF;
END;
/