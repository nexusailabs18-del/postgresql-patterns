\c analysis

-- ============================================================
-- Chapter 11: Working with Dates and Times
-- ============================================================

-- ------------------------------------------------------------
-- 1. Extracting components of a timestamp (date_part)
-- ------------------------------------------------------------
\echo '=== Extracting timestamp components ==='
SELECT
    date_part('year', '2019-12-01 18:37:12 EST'::timestamptz) AS "year",
    date_part('month', '2019-12-01 18:37:12 EST'::timestamptz) AS "month",
    date_part('day', '2019-12-01 18:37:12 EST'::timestamptz) AS "day",
    date_part('hour', '2019-12-01 18:37:12 EST'::timestamptz) AS "hour",
    date_part('minute', '2019-12-01 18:37:12 EST'::timestamptz) AS "minute",
    date_part('seconds', '2019-12-01 18:37:12 EST'::timestamptz) AS "seconds",
    date_part('timezone_hour', '2019-12-01 18:37:12 EST'::timestamptz) AS "tz",
    date_part('week', '2019-12-01 18:37:12 EST'::timestamptz) AS "week",
    date_part('quarter', '2019-12-01 18:37:12 EST'::timestamptz) AS "quarter",
    date_part('epoch', '2019-12-01 18:37:12 EST'::timestamptz) AS "epoch";

-- ------------------------------------------------------------
-- 2. Making datetimes from components
-- ------------------------------------------------------------
\echo '=== Making datetimes ==='
SELECT make_date(2018, 2, 22);
SELECT make_time(18, 4, 30.3);
SELECT make_timestamptz(2018, 2, 22, 18, 4, 30.3, 'Europe/Lisbon');

-- ------------------------------------------------------------
-- 3. Current date/time functions
-- ------------------------------------------------------------
\echo '=== Current date/time ==='
SELECT current_date, current_time, current_timestamp, now(), localtime, localtimestamp;

-- Demonstrate clock_timestamp() vs current_timestamp
DROP TABLE IF EXISTS current_time_example;
CREATE TABLE current_time_example (
    time_id bigserial,
    current_timestamp_col timestamp with time zone,
    clock_timestamp_col timestamp with time zone
);
INSERT INTO current_time_example (current_timestamp_col, clock_timestamp_col)
    (SELECT current_timestamp, clock_timestamp()
     FROM generate_series(1, 1000));
SELECT * FROM current_time_example LIMIT 5;

-- ------------------------------------------------------------
-- 4. Time zone operations
-- ------------------------------------------------------------
\echo '=== Time zones ==='
SHOW timezone;

-- See some time zone names
SELECT * FROM pg_timezone_names WHERE name LIKE 'Europe%' LIMIT 5;

-- Set session time zone (will be reset after script ends)
SET timezone TO 'US/Pacific';
DROP TABLE IF EXISTS time_zone_test;
CREATE TABLE time_zone_test (test_date timestamp with time zone);
INSERT INTO time_zone_test VALUES ('2020-01-01 4:00');
SELECT test_date FROM time_zone_test;

SET timezone TO 'US/Eastern';
SELECT test_date FROM time_zone_test;

SELECT test_date AT TIME ZONE 'Asia/Seoul' FROM time_zone_test;

-- Reset to Eastern for consistency with the rest of the chapter
SET timezone TO 'US/Eastern';

-- ------------------------------------------------------------
-- 5. Simple date arithmetic
-- ------------------------------------------------------------
\echo '=== Date arithmetic ==='
SELECT '9/30/1929'::date - '9/27/1929'::date AS day_diff;
SELECT '9/30/1929'::date + '5 years'::interval AS five_years_later;

-- ------------------------------------------------------------
-- 6. NYC Yellow Taxi data – create and import
-- ------------------------------------------------------------
\echo '=== NYC Taxi Data ==='
DROP TABLE IF EXISTS nyc_yellow_taxi_trips_2016_06_01 CASCADE;

CREATE TABLE nyc_yellow_taxi_trips_2016_06_01 (
    trip_id bigserial PRIMARY KEY,
    vendor_id varchar(1) NOT NULL,
    tpep_pickup_datetime timestamp with time zone NOT NULL,
    tpep_dropoff_datetime timestamp with time zone NOT NULL,
    passenger_count integer NOT NULL,
    trip_distance numeric(8,2) NOT NULL,
    pickup_longitude numeric(18,15) NOT NULL,
    pickup_latitude numeric(18,15) NOT NULL,
    rate_code_id varchar(2) NOT NULL,
    store_and_fwd_flag varchar(1) NOT NULL,
    dropoff_longitude numeric(18,15) NOT NULL,
    dropoff_latitude numeric(18,15) NOT NULL,
    payment_type varchar(1) NOT NULL,
    fare_amount numeric(9,2) NOT NULL,
    extra numeric(9,2) NOT NULL,
    mta_tax numeric(5,2) NOT NULL,
    tip_amount numeric(9,2) NOT NULL,
    tolls_amount numeric(9,2) NOT NULL,
    improvement_surcharge numeric(9,2) NOT NULL,
    total_amount numeric(9,2) NOT NULL
);

-- Copy the CSV (make sure it's inside the container at /yellow_tripdata_2016_06_01.csv)
\echo 'Importing taxi data...'
COPY nyc_yellow_taxi_trips_2016_06_01 (
    vendor_id,
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    pickup_longitude,
    pickup_latitude,
    rate_code_id,
    store_and_fwd_flag,
    dropoff_longitude,
    dropoff_latitude,
    payment_type,
    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    total_amount
) FROM '/yellow_tripdata_2016_06_01.csv'
WITH (FORMAT CSV, HEADER, DELIMITER ',');

CREATE INDEX tpep_pickup_idx ON nyc_yellow_taxi_trips_2016_06_01 (tpep_pickup_datetime);

SELECT count(*) AS taxi_row_count FROM nyc_yellow_taxi_trips_2016_06_01;

-- Busiest hour
SELECT
    date_part('hour', tpep_pickup_datetime) AS trip_hour,
    count(*)
FROM nyc_yellow_taxi_trips_2016_06_01
GROUP BY trip_hour
ORDER BY trip_hour;

-- Median trip time by hour
SELECT
    date_part('hour', tpep_pickup_datetime) AS trip_hour,
    percentile_cont(.5) WITHIN GROUP (ORDER BY
        tpep_dropoff_datetime - tpep_pickup_datetime) AS median_trip
FROM nyc_yellow_taxi_trips_2016_06_01
GROUP BY trip_hour
ORDER BY trip_hour;

-- ------------------------------------------------------------
-- 7. Amtrak train trips
-- ------------------------------------------------------------
\echo '=== Amtrak train trips ==='
SET timezone TO 'US/Central';

DROP TABLE IF EXISTS train_rides;
CREATE TABLE train_rides (
    trip_id bigserial PRIMARY KEY,
    segment varchar(50) NOT NULL,
    departure timestamp with time zone NOT NULL,
    arrival timestamp with time zone NOT NULL
);

INSERT INTO train_rides (segment, departure, arrival) VALUES
    ('Chicago to New York', '2017-11-13 21:30 CST', '2017-11-14 18:23 EST'),
    ('New York to New Orleans', '2017-11-15 14:15 EST', '2017-11-16 19:32 CST'),
    ('New Orleans to Los Angeles', '2017-11-17 13:45 CST', '2017-11-18 9:00 PST'),
    ('Los Angeles to San Francisco', '2017-11-19 10:10 PST', '2017-11-19 21:24 PST'),
    ('San Francisco to Denver', '2017-11-20 9:10 PST', '2017-11-21 18:38 MST'),
    ('Denver to Chicago', '2017-11-22 19:10 MST', '2017-11-23 14:50 CST');

SELECT * FROM train_rides;

-- Formatted departure and segment time
SELECT segment,
       to_char(departure, 'YYYY-MM-DD HH12:MI a.m. TZ') AS departure,
       arrival - departure AS segment_time
FROM train_rides;

-- Cumulative trip time (clean format)
SELECT segment,
       arrival - departure AS segment_time,
       sum(date_part('epoch', (arrival - departure)))
           OVER (ORDER BY trip_id) * interval '1 second' AS cume_time
FROM train_rides;

-- Reset time zone
SET timezone TO 'US/Eastern';

-- ============================================================
-- EXERCISES
-- ============================================================

\echo '=== Exercise 1: Longest / shortest taxi rides ==='
SELECT
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    tpep_dropoff_datetime - tpep_pickup_datetime AS ride_length
FROM nyc_yellow_taxi_trips_2016_06_01
ORDER BY ride_length DESC
LIMIT 5;

SELECT
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    tpep_dropoff_datetime - tpep_pickup_datetime AS ride_length
FROM nyc_yellow_taxi_trips_2016_06_01
ORDER BY ride_length ASC
LIMIT 5;

\echo '=== Exercise 2: New Year 2100 around the world ==='
SELECT '2100-01-01 00:00:00 EST'::timestamptz AT TIME ZONE 'Europe/London' AS London,
       '2100-01-01 00:00:00 EST'::timestamptz AT TIME ZONE 'Africa/Johannesburg' AS Johannesburg,
       '2100-01-01 00:00:00 EST'::timestamptz AT TIME ZONE 'Europe/Moscow' AS Moscow,
       '2100-01-01 00:00:00 EST'::timestamptz AT TIME ZONE 'Australia/Melbourne' AS Melbourne;

\echo '=== Exercise 3: Correlation trip time / distance vs fare ==='
SELECT
    round(corr(total_amount, extract(epoch from (tpep_dropoff_datetime - tpep_pickup_datetime)))::numeric, 2) AS time_fare_corr,
    round(corr(total_amount, trip_distance)::numeric, 2) AS distance_fare_corr
FROM nyc_yellow_taxi_trips_2016_06_01
WHERE (tpep_dropoff_datetime - tpep_pickup_datetime) <= interval '3 hours';

SELECT
    round(regr_r2(total_amount, extract(epoch from (tpep_dropoff_datetime - tpep_pickup_datetime)))::numeric, 3) AS time_fare_r2,
    round(regr_r2(total_amount, trip_distance)::numeric, 3) AS distance_fare_r2
FROM nyc_yellow_taxi_trips_2016_06_01
WHERE (tpep_dropoff_datetime - tpep_pickup_datetime) <= interval '3 hours';

\echo 'Chapter 11 complete.'