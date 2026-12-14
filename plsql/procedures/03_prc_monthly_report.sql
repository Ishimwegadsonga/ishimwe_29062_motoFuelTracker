-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE PROCEDURE prc_monthly_report (
    p_month IN DATE
) IS
    CURSOR c_drivers IS
        SELECT driver_id, driver_name FROM drivers;
    v_total NUMBER;
BEGIN
    FOR r IN c_drivers LOOP
        v_total := fn_driver_monthly_avg(r.driver_id, p_month);
        DBMS_OUTPUT.PUT_LINE('Driver: ' || r.driver_name ||
                             ' | Avg Fare: ' || ROUND(v_total, 2));
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error generating report: ' || SQLERRM);
END prc_monthly_report;
/