-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE PROCEDURE prc_record_ride (
    p_plate_number IN VARCHAR2,
    p_pickup_date  IN DATE,
    p_fare_amount  IN NUMBER,
    p_trip_id      OUT NUMBER
) IS
    e_invalid_plate EXCEPTION;
    e_invalid_fare  EXCEPTION;
BEGIN
    IF NOT fn_validate_plate(p_plate_number) THEN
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
        DBMS_OUTPUT.PUT_LINE('Plate not found. Register the vehicle first.');
        ROLLBACK;
    WHEN e_invalid_fare THEN
        DBMS_OUTPUT.PUT_LINE('Fare must be greater than zero.');
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Unexpected error: ' || SQLERRM);
        ROLLBACK;
END prc_record_ride;
/