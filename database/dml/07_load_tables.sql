/*
    Student Name: Uwase Channel
    Student ID: 20251SEN130
    Group: I
    Project: Smart Transit Monitor
    Course: INSY 8311 - Database Development with PL/SQL
    Instructor: Eric Maniraguha

    Script: 07_load_tables.sql
    Purpose: Load validated GTFS staging data into normalized tables.
*/

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- Load order:
-- 1. AGENCY
-- 2. SERVICE_CALENDAR
-- 3. ROUTE
-- 4. STOP
-- 5. SCHEDULED_TRIP
-- 6. SCHEDULED_STOP_TIME
--
-- OBSERVER, TRIP_OBSERVATION and DELAY_SUMMARY
-- remain empty until genuine field observations exist.

PROMPT ==========================================
PROMPT 1. LOAD AGENCY
PROMPT ==========================================

INSERT INTO agency (
    agency_id,
    agency_name,
    agency_url,
    agency_timezone
)
SELECT
    TRIM(agency_id),
    TRIM(agency_name),
    NULLIF(TRIM(agency_url), ''),
    NULLIF(TRIM(agency_timezone), '')
FROM stg_agency;

COMMIT;

SELECT COUNT(*) AS agencies_loaded
FROM agency;

PROMPT ==========================================
PROMPT 2. LOAD SERVICE_CALENDAR
PROMPT ==========================================

INSERT INTO service_calendar (
    service_id,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    sunday,
    start_date,
    end_date
)
SELECT
    TRIM(service_id),
    TO_NUMBER(TRIM(monday)),
    TO_NUMBER(TRIM(tuesday)),
    TO_NUMBER(TRIM(wednesday)),
    TO_NUMBER(TRIM(thursday)),
    TO_NUMBER(TRIM(friday)),
    TO_NUMBER(TRIM(saturday)),
    TO_NUMBER(TRIM(sunday)),
    TO_DATE(TRIM(start_date), 'YYYYMMDD'),
    TO_DATE(TRIM(end_date), 'YYYYMMDD')
FROM stg_calendar;

COMMIT;

SELECT COUNT(*) AS service_calendars_loaded
FROM service_calendar;

PROMPT ==========================================
PROMPT 3. LOAD ROUTE
PROMPT ==========================================

INSERT INTO route (
    route_id,
    agency_id,
    route_short_name,
    route_long_name,
    route_type,
    route_desc
)
SELECT
    TRIM(route_id),
    TRIM(agency_id),
    NULLIF(TRIM(route_short_name), ''),
    TRIM(route_long_name),
    TO_NUMBER(TRIM(route_type)),
    NULLIF(TRIM(route_desc), '')
FROM stg_routes;

COMMIT;

SELECT COUNT(*) AS routes_loaded
FROM route;

PROMPT ==========================================
PROMPT 4. LOAD STOP
PROMPT ==========================================

INSERT INTO stop (
    stop_id,
    stop_name,
    stop_lat,
    stop_lon
)
SELECT
    TRIM(stop_id),
    TRIM(stop_name),
    TO_NUMBER(TRIM(stop_lat)),
    TO_NUMBER(TRIM(stop_lon))
FROM stg_stops;

COMMIT;

SELECT COUNT(*) AS stops_loaded
FROM stop;

PROMPT ==========================================
PROMPT 5. LOAD SCHEDULED_TRIP
PROMPT ==========================================

INSERT INTO scheduled_trip (
    trip_id,
    route_id,
    service_id,
    direction_id
)
SELECT
    TRIM(trip_id),
    TRIM(route_id),
    TRIM(service_id),
    CASE
        WHEN TRIM(direction_id) IS NULL THEN NULL
        ELSE TO_NUMBER(TRIM(direction_id))
    END
FROM stg_trips;

COMMIT;

SELECT COUNT(*) AS scheduled_trips_loaded
FROM scheduled_trip;

PROMPT ==========================================
PROMPT 6. LOAD SCHEDULED_STOP_TIME
PROMPT ==========================================

INSERT INTO scheduled_stop_time (
    trip_id,
    stop_sequence,
    stop_id,
    arrival_time,
    departure_time
)
SELECT
    TRIM(trip_id),
    TO_NUMBER(TRIM(stop_sequence)),
    TRIM(stop_id),
    NULLIF(TRIM(arrival_time), ''),
    NULLIF(TRIM(departure_time), '')
FROM stg_stop_times;

COMMIT;

SELECT COUNT(*) AS scheduled_stop_times_loaded
FROM scheduled_stop_time;

PROMPT ==========================================
PROMPT 7. FINAL TARGET TABLE ROW COUNTS
PROMPT ==========================================

SELECT 'AGENCY' AS table_name, COUNT(*) AS total_rows
FROM agency

UNION ALL
SELECT 'SERVICE_CALENDAR', COUNT(*) FROM service_calendar

UNION ALL
SELECT 'ROUTE', COUNT(*) FROM route

UNION ALL
SELECT 'STOP', COUNT(*) FROM stop

UNION ALL
SELECT 'SCHEDULED_TRIP', COUNT(*) FROM scheduled_trip

UNION ALL
SELECT 'SCHEDULED_STOP_TIME', COUNT(*) FROM scheduled_stop_time

UNION ALL
SELECT 'OBSERVER', COUNT(*) FROM observer

UNION ALL
SELECT 'TRIP_OBSERVATION', COUNT(*) FROM trip_observation

UNION ALL
SELECT 'DELAY_SUMMARY', COUNT(*) FROM delay_summary;
