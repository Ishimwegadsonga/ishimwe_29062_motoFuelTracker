-- Name: Ishimwe Gad
-- Student ID: 29062
-- Group: I
-- Project: MotoFuel Tracker

ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

CREATE TABLE staging_raw (
    trip_id VARCHAR2(20),
    driver_name VARCHAR2(100),
    driver_phone VARCHAR2(30),
    plate_number VARCHAR2(30),
    pickup_date VARCHAR2(40),
    fare_amount VARCHAR2(20),
    fuel_cost VARCHAR2(20)
);