-- Name: Ishimwe Gad
-- Student ID: 29062
-- Group: I
-- Project: MotoFuel Tracker

ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

-- 1. Reporting View: Joins trips, vehicles, and drivers
CREATE OR REPLACE VIEW vw_trip_details AS
SELECT t.trip_id, t.pickup_date, t.fare_amount,
       v.plate_number, d.driver_name
FROM trips t
JOIN vehicles v ON t.plate_number = v.plate_number
JOIN drivers d ON v.driver_id = d.driver_id;

-- 2. Summary View: Total fare per day
CREATE OR REPLACE VIEW vw_daily_summary AS
SELECT pickup_date, SUM(fare_amount) AS total_fare, COUNT(*) AS trip_count
FROM trips
GROUP BY pickup_date;

-- 3. Protected View: Read-only view of drivers (for security)
CREATE OR REPLACE VIEW vw_drivers_readonly AS
SELECT driver_id, driver_name
FROM drivers
WITH READ ONLY;