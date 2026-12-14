-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE FUNCTION fn_driver_monthly_avg (
    p_driver_id IN NUMBER,
    p_month     IN DATE
) RETURN NUMBER IS
    v_avg NUMBER;
BEGIN
    SELECT NVL(AVG(t.fare_amount), 0) INTO v_avg
    FROM trips t
    JOIN vehicles v ON t.plate_number = v.plate_number
    WHERE v.driver_id = p_driver_id
      AND TRUNC(t.pickup_date, 'MM') = TRUNC(p_month, 'MM');
    RETURN v_avg;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END fn_driver_monthly_avg;
/