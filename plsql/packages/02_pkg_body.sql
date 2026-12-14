-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE PACKAGE BODY pkg_moto_financials AS

    -- Private function (only visible inside this package)
    FUNCTION check_plate(p_plate_number IN VARCHAR2) RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vehicles WHERE plate_number = p_plate_number;
        RETURN v_count > 0;
    END check_plate;

    PROCEDURE prc_record_ride(
        p_plate_number IN VARCHAR2,
        p_pickup_date  IN DATE,
        p_fare_amount  IN NUMBER,
        p_trip_id      OUT NUMBER
    ) IS
        e_invalid_plate EXCEPTION;
        e_invalid_fare  EXCEPTION;
    BEGIN
        IF NOT check_plate(p_plate_number) THEN
            RAISE e_invalid_plate;
        END IF;
        IF p_fare_amount <= 0 THEN
            RAISE e_invalid_fare;
        END IF;

        INSERT INTO trips (plate_number, pickup_date, fare_amount)
        VALUES (p_plate_number, p_pickup_date, p_fare_amount)
        RETURNING trip_id INTO p_trip_id;
        COMMIT;

    EXCEPTION
        WHEN e_invalid_plate THEN
            DBMS_OUTPUT.PUT_LINE('Plate not found.');
            ROLLBACK;
        WHEN e_invalid_fare THEN
            DBMS_OUTPUT.PUT_LINE('Fare must be > 0.');
            ROLLBACK;
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
            ROLLBACK;
    END prc_record_ride;

    PROCEDURE prc_record_fuel(
        p_plate_number IN VARCHAR2,
        p_fuel_date    IN DATE,
        p_fuel_cost    IN NUMBER,
        p_fuel_id      OUT NUMBER
    ) IS
        e_high_fuel EXCEPTION;
    BEGIN
        IF p_fuel_cost > c_fuel_threshold THEN
            RAISE e_high_fuel;
        END IF;

        INSERT INTO fuel_purchases (plate_number, fuel_date, fuel_cost)
        VALUES (p_plate_number, p_fuel_date, p_fuel_cost)
        RETURNING fuel_id INTO p_fuel_id;
        COMMIT;

    EXCEPTION
        WHEN e_high_fuel THEN
            DBMS_OUTPUT.PUT_LINE('Fuel price exceeds threshold.');
            ROLLBACK;
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
            ROLLBACK;
    END prc_record_fuel;

    FUNCTION fn_calc_profit(
        p_plate_number IN VARCHAR2,
        p_date         IN DATE
    ) RETURN NUMBER IS
        v_fare NUMBER;
        v_fuel NUMBER;
    BEGIN
        SELECT NVL(SUM(fare_amount), 0) INTO v_fare
        FROM trips
        WHERE plate_number = p_plate_number
          AND TRUNC(pickup_date) = TRUNC(p_date);

        SELECT NVL(SUM(fuel_cost), 0) INTO v_fuel
        FROM fuel_purchases
        WHERE plate_number = p_plate_number
          AND TRUNC(fuel_date) = TRUNC(p_date);

        RETURN v_fare - v_fuel;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END fn_calc_profit;

    FUNCTION fn_validate_plate(p_plate_number IN VARCHAR2) RETURN BOOLEAN IS
    BEGIN
        RETURN check_plate(p_plate_number);
    END fn_validate_plate;

    FUNCTION fn_driver_monthly_avg(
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

END pkg_moto_financials;
/