-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

-- 1. Drop old triggers
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_block_drivers'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_block_vehicles'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_block_trips'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_block_fuel'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- 2. Function: TRUE if action is allowed (weekend and not holiday)
CREATE OR REPLACE FUNCTION fn_is_allowed_day RETURN BOOLEAN IS
    v_day VARCHAR2(10);
    v_holiday_count NUMBER;
BEGIN
    v_day := TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    IF v_day IN ('SAT', 'SUN') THEN
        SELECT COUNT(*) INTO v_holiday_count
        FROM holidays
        WHERE TRUNC(holiday_date) = TRUNC(SYSDATE);
        RETURN v_holiday_count = 0;
    END IF;
    RETURN FALSE;
EXCEPTION
    WHEN OTHERS THEN
        RETURN FALSE;
END fn_is_allowed_day;
/

-- 3. Autonomous log procedure (survives rollback)
CREATE OR REPLACE PROCEDURE log_attempt(
    p_table VARCHAR2, p_op VARCHAR2, p_result VARCHAR2
) AS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO audit_log (user_name, table_name, operation, result)
    VALUES (USER, p_table, p_op, p_result);
    COMMIT;
END log_attempt;
/

-- 4. Triggers
CREATE OR REPLACE TRIGGER trg_block_drivers
BEFORE INSERT OR UPDATE OR DELETE ON drivers
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSIF DELETING THEN v_op := 'DELETE';
    END IF;

    IF NOT fn_is_allowed_day() THEN
        log_attempt('DRIVERS', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    ELSE
        log_attempt('DRIVERS', v_op, 'ALLOWED');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_block_vehicles
BEFORE INSERT OR UPDATE OR DELETE ON vehicles
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSIF DELETING THEN v_op := 'DELETE';
    END IF;

    IF NOT fn_is_allowed_day() THEN
        log_attempt('VEHICLES', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    ELSE
        log_attempt('VEHICLES', v_op, 'ALLOWED');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_block_trips
BEFORE INSERT OR UPDATE OR DELETE ON trips
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSIF DELETING THEN v_op := 'DELETE';
    END IF;

    IF NOT fn_is_allowed_day() THEN
        log_attempt('TRIPS', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    ELSE
        log_attempt('TRIPS', v_op, 'ALLOWED');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_block_fuel
BEFORE INSERT OR UPDATE OR DELETE ON fuel_purchases
FOR EACH ROW
DECLARE
    v_op VARCHAR2(20);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSIF DELETING THEN v_op := 'DELETE';
    END IF;

    IF NOT fn_is_allowed_day() THEN
        log_attempt('FUEL_PURCHASES', v_op, 'DENIED');
        RAISE_APPLICATION_ERROR(-20001, 'Action not allowed: weekday/holiday restriction.');
    ELSE
        log_attempt('FUEL_PURCHASES', v_op, 'ALLOWED');
    END IF;
END;
/