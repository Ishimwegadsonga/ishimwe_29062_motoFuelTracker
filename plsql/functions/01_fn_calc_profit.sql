-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE FUNCTION fn_calc_profit (
    p_plate_number IN VARCHAR2,
    p_date         IN DATE
) RETURN NUMBER IS
    v_total_fare NUMBER;
    v_total_fuel NUMBER;
BEGIN
    SELECT NVL(SUM(fare_amount), 0) INTO v_total_fare
    FROM trips
    WHERE plate_number = p_plate_number
      AND TRUNC(pickup_date) = TRUNC(p_date);

    SELECT NVL(SUM(fuel_cost), 0) INTO v_total_fuel
    FROM fuel_purchases
    WHERE plate_number = p_plate_number
      AND TRUNC(fuel_date) = TRUNC(p_date);

    RETURN v_total_fare - v_total_fuel;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error calculating profit: ' || SQLERRM);
        RETURN NULL;
END fn_calc_profit;
/