-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE PROCEDURE prc_record_fuel (
    p_plate_number IN VARCHAR2,
    p_fuel_date    IN DATE,
    p_fuel_cost    IN NUMBER,
    p_fuel_id      OUT NUMBER
) IS
    e_high_fuel EXCEPTION;
    c_max_cost CONSTANT NUMBER := 5000;
BEGIN
    IF p_fuel_cost > c_max_cost THEN
        RAISE e_high_fuel;
    END IF;

    INSERT INTO fuel_purchases (plate_number, fuel_date, fuel_cost)
    VALUES (p_plate_number, p_fuel_date, p_fuel_cost)
    RETURNING fuel_id INTO p_fuel_id;
    COMMIT;

EXCEPTION
    WHEN e_high_fuel THEN
        DBMS_OUTPUT.PUT_LINE('Fuel price exceeds market threshold.');
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        ROLLBACK;
END prc_record_fuel;
/