-- =====================================================================
-- Cyclistic Bike-Share Case Study — Google Data Analytics Capstone
-- Author: Raul Hernandez Reyes
-- Tool:   Google BigQuery
-- Data:   Divvy trip data, Dec 2024 – Dec 2025 (13 monthly files)
-- Table:  sql-practice-511119.cyclistic.all_tripdata
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. DATA QUALITY CHECKS
-- ---------------------------------------------------------------------

-- Row count before cleaning vs. distinct ride IDs (checks for duplicates)
SELECT
    COUNT(*)                AS total_rows,
    COUNT(DISTINCT ride_id) AS distinct_rides
FROM `sql-practice-511119.cyclistic.all_tripdata`;

-- Rows removed by the ride-length filter
SELECT
    COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, MINUTE) < 1)     AS under_1_min,
    COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, MINUTE) > 1440)  AS over_24_hrs
FROM `sql-practice-511119.cyclistic.all_tripdata`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025;

-- Missing station names
SELECT
    COUNTIF(start_station_name IS NULL) AS null_start_station,
    COUNTIF(end_station_name IS NULL)   AS null_end_station
FROM `sql-practice-511119.cyclistic.all_tripdata`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025;


-- FINDING: November 2025 had 713,012 rows but only 356,512 distinct
-- ride_ids (356,500 rides appeared twice, so the file was loaded twice).
-- October also had 128 duplicate rows.

-- Fix: build a deduplicated table that keeps one row per ride_id
CREATE OR REPLACE TABLE `sql-practice-511119.cyclistic.all_tripdata_clean` AS
SELECT *
FROM `sql-practice-511119.cyclistic.all_tripdata`
WHERE TRUE
QUALIFY ROW_NUMBER() OVER (PARTITION BY ride_id ORDER BY started_at) = 1;

-- Verify: duplicates should now be 0 for every month
SELECT
  FORMAT_DATE('%Y-%m', DATE(started_at)) AS month,
  COUNT(*) - COUNT(DISTINCT ride_id) AS duplicates
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
GROUP BY month
ORDER BY month;


-- ---------------------------------------------------------------------
-- CLEANING RULES applied in every analysis query below (all of which
-- read from all_tripdata_clean):
--   * Only trips that started in 2025
--   * Ride length between 1 and 1,440 minutes (removes false starts
--     and trips over 24 hours)
-- ---------------------------------------------------------------------


-- 2. Total rides: members vs. casual
SELECT
    member_casual,
    COUNT(*) AS total_rides
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY member_casual;


-- 3. Average ride length (minutes)
SELECT
    member_casual,
    AVG(TIMESTAMP_DIFF(ended_at, started_at, MINUTE)) AS avg_ride_minutes
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY member_casual;


-- 4. Weekly activity: rides by day of week
SELECT
    FORMAT_DATE('%A', DATE(started_at)) AS day_of_week,
    member_casual,
    COUNT(*) AS total_rides
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY day_of_week, member_casual
ORDER BY
  CASE day_of_week
    WHEN 'Sunday'    THEN 1
    WHEN 'Monday'    THEN 2
    WHEN 'Tuesday'   THEN 3
    WHEN 'Wednesday' THEN 4
    WHEN 'Thursday'  THEN 5
    WHEN 'Friday'    THEN 6
    WHEN 'Saturday'  THEN 7
  END,
  member_casual;


-- 5. Ride totals by bike type
SELECT
    rideable_type,
    member_casual,
    COUNT(*) AS total_rides
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY rideable_type, member_casual
ORDER BY rideable_type, member_casual;


-- 6. 2025 seasonality: rides by month
SELECT
    FORMAT_DATE('%Y-%m', DATE(started_at)) AS month,
    member_casual,
    COUNT(*) AS total_rides
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY month, member_casual
ORDER BY month, member_casual;


-- 7. Average ride length by rider type and bike type
SELECT
    member_casual,
    rideable_type,
    AVG(TIMESTAMP_DIFF(ended_at, started_at, MINUTE)) AS avg_ride_minutes
FROM `sql-practice-511119.cyclistic.all_tripdata_clean`
WHERE EXTRACT(YEAR FROM DATE(started_at)) = 2025
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) BETWEEN 1 AND 1440
GROUP BY member_casual, rideable_type
ORDER BY member_casual, rideable_type;
