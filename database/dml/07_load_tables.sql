-- Name: Ishimwe Gad
-- Student ID: 29062
-- Group: I
-- Project: MotoFuel Tracker

ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

-- 1. Insert unique DRIVERS (using ROW_NUMBER to generate Driver IDs)
INSERT INTO drivers (driver_id, driver_name, driver_phone)
SELECT ROW_NUMBER() OVER (ORDER BY driver_name), driver_name, driver_phone
FROM (SELECT DISTINCT driver_name, driver_phone FROM staging_raw)
WHERE NOT EXISTS (
    SELECT 1 FROM drivers d 
    WHERE d.driver_name = staging_raw.driver_name 
    AND d.driver_phone = staging_raw.driver_phone
);

-- 2. Insert VEHICLES (linking each plate to its driver)
INSERT INTO vehicles (plate_number, driver_id)
SELECT DISTINCT s.plate_number, d.driver_id
FROM staging_raw s
JOIN drivers d ON s.driver_name = d.driver_name AND s.driver_phone = d.driver_phone
WHERE NOT EXISTS (
    SELECT 1 FROM vehicles v WHERE v.plate_number = s.plate_number
);

-- 3. Insert TRIPS (converting dates and numbers)
INSERT INTO trips (trip_id, plate_number, pickup_date, fare_amount)
SELECT trip_id, plate_number, 
       TO_DATE(pickup_date, 'YYYY-MM-DD HH24:MI:SS'), 
       TO_NUMBER(fare_amount)
FROM staging_raw
WHERE NOT EXISTS (
    SELECT 1 FROM trips t WHERE t.trip_id = staging_raw.trip_id
);

-- 4. Insert FUEL_PURCHASES (converting dates and numbers)
INSERT INTO fuel_purchases (fuel_id, plate_number, fuel_date, fuel_cost)
SELECT trip_id, plate_number, 
       TO_DATE(pickup_date, 'YYYY-MM-DD HH24:MI:SS'), 
       TO_NUMBER(fuel_cost)
FROM staging_raw
WHERE NOT EXISTS (
    SELECT 1 FROM fuel_purchases f WHERE f.fuel_id = staging_raw.trip_id
);

COMMIT;