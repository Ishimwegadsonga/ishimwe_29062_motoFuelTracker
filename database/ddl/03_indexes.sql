-- Name: Ishimwe Gad
-- Student ID: 29062
-- Group: I
-- Project: MotoFuel Tracker

ALTER SESSION SET CONTAINER = ishimwe_29062_gad_motofuel_db;

-- Index on foreign key in VEHICLES (driver_id)
CREATE INDEX idx_vehicle_driver ON vehicles(driver_id) TABLESPACE motofuel_idx;

-- Index on foreign key in TRIPS (plate_number)
CREATE INDEX idx_trip_vehicle ON trips(plate_number) TABLESPACE motofuel_idx;

-- Index on foreign key in FUEL_PURCHASES (plate_number)
CREATE INDEX idx_fuel_vehicle ON fuel_purchases(plate_number) TABLESPACE motofuel_idx;

-- Index on frequently searched column: pickup_date in TRIPS
CREATE INDEX idx_trip_date ON trips(pickup_date) TABLESPACE motofuel_idx;

-- Composite index on (plate_number, pickup_date) in TRIPS
CREATE INDEX idx_trip_plate_date ON trips(plate_number, pickup_date) TABLESPACE motofuel_idx;