-- Name: Ishimwe Gad | Student ID: 29062 | Group: I | Project: MotoFuel Tracker

-- Q1: Top 3 drivers by daily fare
SELECT plate_number, pickup_date, fare_amount,
       RANK() OVER (PARTITION BY TRUNC(pickup_date) ORDER BY fare_amount DESC) AS rnk
FROM trips
FETCH FIRST 10 ROWS ONLY;

-- Q2: Compare today's fare to yesterday's (per plate)
SELECT plate_number, pickup_date, fare_amount,
       LAG(fare_amount) OVER (PARTITION BY plate_number ORDER BY pickup_date) AS prev_fare
FROM trips
FETCH FIRST 10 ROWS ONLY;

-- Q3: Running total of fares per plate
SELECT plate_number, pickup_date, fare_amount,
       SUM(fare_amount) OVER (PARTITION BY plate_number ORDER BY pickup_date) AS running_total
FROM trips
FETCH FIRST 10 ROWS ONLY;

-- Q4: Rank trips per vehicle
SELECT plate_number, trip_id, fare_amount,
       ROW_NUMBER() OVER (PARTITION BY plate_number ORDER BY fare_amount DESC) AS row_num
FROM trips
FETCH FIRST 10 ROWS ONLY;

-- Q5: Daily fare trend per driver
SELECT d.driver_name, TRUNC(t.pickup_date) AS trip_day, SUM(t.fare_amount) AS daily_fare,
       LAG(SUM(t.fare_amount)) OVER (PARTITION BY d.driver_name ORDER BY TRUNC(t.pickup_date)) AS yesterday_fare
FROM trips t
JOIN vehicles v ON t.plate_number = v.plate_number
JOIN drivers d ON v.driver_id = d.driver_id
GROUP BY d.driver_name, TRUNC(t.pickup_date)
FETCH FIRST 10 ROWS ONLY;