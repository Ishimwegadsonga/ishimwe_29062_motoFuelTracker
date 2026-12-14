-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
SET SERVEROUTPUT ON;

DECLARE
    v_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Test 1: Valid Ride ===');
    prc_record_ride('RAB 123 A', SYSDATE, 3000, v_id);
    DBMS_OUTPUT.PUT_LINE('Ride ID: ' || v_id);
END;
/

DECLARE
    v_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Test 2: Invalid Fare ===');
    prc_record_ride('RAB 123 A', SYSDATE, -500, v_id);
END;
/

DECLARE
    v_id NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Test 3: Invalid Plate ===');
    prc_record_ride('XXX 999 Z', SYSDATE, 3000, v_id);
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Test 4: Profit Calculation ===');
    DBMS_OUTPUT.PUT_LINE('Profit: ' || fn_calc_profit('RAB 123 A', SYSDATE));
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Test 5: Monthly Report ===');
    prc_monthly_report(SYSDATE);
END;
/