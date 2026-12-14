-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker
CREATE OR REPLACE PACKAGE pkg_moto_financials AS
    c_fuel_threshold CONSTANT NUMBER := 5000;

    PROCEDURE prc_record_ride(
        p_plate_number IN VARCHAR2,
        p_pickup_date  IN DATE,
        p_fare_amount  IN NUMBER,
        p_trip_id      OUT NUMBER
    );
    PROCEDURE prc_record_fuel(
        p_plate_number IN VARCHAR2,
        p_fuel_date    IN DATE,
        p_fuel_cost    IN NUMBER,
        p_fuel_id      OUT NUMBER
    );
    FUNCTION fn_calc_profit(
        p_plate_number IN VARCHAR2,
        p_date         IN DATE
    ) RETURN NUMBER;
    FUNCTION fn_validate_plate(
        p_plate_number IN VARCHAR2
    ) RETURN BOOLEAN;
    FUNCTION fn_driver_monthly_avg(
        p_driver_id IN NUMBER,
        p_month     IN DATE
    ) RETURN NUMBER;
END pkg_moto_financials;
/