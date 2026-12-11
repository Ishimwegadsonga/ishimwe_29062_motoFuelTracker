-- Name: Ishimwe Gad
--Student ID: 29062
-- Group: I
-- Project: MotoFuel Tracker

ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

CREATE TABLE drivers (
    driver_id NUMBER GENERATED ALWAYS AS IDENTITY,
    driver_name VARCHAR2(100) NOT NULL,
    driver_phone VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_driver PRIMARY KEY (driver_id),
    CONSTRAINT uq_driver_phone UNIQUE (driver_phone)
);

CREATE TABLE vehicles (
    plate_number VARCHAR2(20),
    driver_id NUMBER NOT NULL,
    CONSTRAINT pk_vehicle PRIMARY KEY (plate_number),
    CONSTRAINT fk_vehicle_driver FOREIGN KEY (driver_id) REFERENCES drivers(driver_id)
);

CREATE TABLE trips (
    trip_id NUMBER GENERATED ALWAYS AS IDENTITY,
    plate_number VARCHAR2(20) NOT NULL,
    pickup_date DATE NOT NULL,
    fare_amount NUMBER(10,2) NOT NULL,
    CONSTRAINT pk_trip PRIMARY KEY (trip_id),
    CONSTRAINT fk_trip_vehicle FOREIGN KEY (plate_number) REFERENCES vehicles(plate_number),
    CONSTRAINT ck_trip_fare CHECK (fare_amount > 0)
);

CREATE TABLE fuel_purchases (
    fuel_id NUMBER GENERATED ALWAYS AS IDENTITY,
    plate_number VARCHAR2(20) NOT NULL,
    fuel_date DATE NOT NULL,
    fuel_cost NUMBER(10,2) NOT NULL,
    CONSTRAINT pk_fuel PRIMARY KEY (fuel_id),
    CONSTRAINT fk_fuel_vehicle FOREIGN KEY (plate_number) REFERENCES vehicles(plate_number),
    CONSTRAINT ck_fuel_cost CHECK (fuel_cost > 0)
);