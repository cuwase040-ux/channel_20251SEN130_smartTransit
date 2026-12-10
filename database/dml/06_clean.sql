/*
    Student Name: Uwase Channel
    Student ID: 20251SEN130
    Group: I
    Project: Smart Transit Monitor
    Course: INSY 8311 - Database Development with PL/SQL
    Instructor: Eric Maniraguha

    Script: 06_clean.sql
    Purpose: Validate and clean raw GTFS staging data
*/

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- Preserve raw staging data.
-- Cleaning will be performed through validation
-- and controlled transformations during target loading.

PROMPT ==========================================
PROMPT 1. CHECK FOR MISSING MANDATORY VALUES
PROMPT ==========================================

SELECT 'AGENCY_ID' AS field_name, COUNT(*) AS issue_count
FROM stg_agency
WHERE TRIM(agency_id) IS NULL

UNION ALL

SELECT 'AGENCY_NAME', COUNT(*)
FROM stg_agency
WHERE TRIM(agency_name) IS NULL

UNION ALL

SELECT 'SERVICE_ID', COUNT(*)
FROM stg_calendar
WHERE TRIM(service_id) IS NULL

UNION ALL

SELECT 'ROUTE_ID', COUNT(*)
FROM stg_routes
WHERE TRIM(route_id) IS NULL

UNION ALL

SELECT 'ROUTE_AGENCY_ID', COUNT(*)
FROM stg_routes
WHERE TRIM(agency_id) IS NULL

UNION ALL

SELECT 'STOP_ID', COUNT(*)
FROM stg_stops
WHERE TRIM(stop_id) IS NULL

UNION ALL

SELECT 'STOP_NAME', COUNT(*)
FROM stg_stops
WHERE TRIM(stop_name) IS NULL

UNION ALL

SELECT 'TRIP_ID', COUNT(*)
FROM stg_trips
WHERE TRIM(trip_id) IS NULL

UNION ALL

SELECT 'TRIP_ROUTE_ID', COUNT(*)
FROM stg_trips
WHERE TRIM(route_id) IS NULL

UNION ALL

SELECT 'TRIP_SERVICE_ID', COUNT(*)
FROM stg_trips
WHERE TRIM(service_id) IS NULL

UNION ALL

SELECT 'STOP_TIME_TRIP_ID', COUNT(*)
FROM stg_stop_times
WHERE TRIM(trip_id) IS NULL

UNION ALL

SELECT 'STOP_TIME_STOP_ID', COUNT(*)
FROM stg_stop_times
WHERE TRIM(stop_id) IS NULL;

PROMPT ==========================================
PROMPT 2. CHECK FOR DUPLICATE IDENTIFIERS
PROMPT ==========================================

SELECT 'AGENCY_ID' AS field_name, COUNT(*) AS duplicate_count
FROM (
    SELECT agency_id
    FROM stg_agency
    GROUP BY agency_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'SERVICE_ID', COUNT(*)
FROM (
    SELECT service_id
    FROM stg_calendar
    GROUP BY service_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'ROUTE_ID', COUNT(*)
FROM (
    SELECT route_id
    FROM stg_routes
    GROUP BY route_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'STOP_ID', COUNT(*)
FROM (
    SELECT stop_id
    FROM stg_stops
    GROUP BY stop_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'TRIP_ID', COUNT(*)
FROM (
    SELECT trip_id
    FROM stg_trips
    GROUP BY trip_id
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'TRIP_ID + STOP_SEQUENCE', COUNT(*)
FROM (
    SELECT trip_id, stop_sequence
    FROM stg_stop_times
    GROUP BY trip_id, stop_sequence
    HAVING COUNT(*) > 1
);

PROMPT ==========================================
PROMPT 3. CHECK FOR ORPHAN REFERENCES
PROMPT ==========================================

SELECT 'ROUTE -> AGENCY' AS relationship_name,
       COUNT(*) AS orphan_count
FROM stg_routes r
WHERE NOT EXISTS (
    SELECT 1
    FROM stg_agency a
    WHERE a.agency_id = r.agency_id
)

UNION ALL

SELECT 'TRIP -> ROUTE', COUNT(*)
FROM stg_trips t
WHERE NOT EXISTS (
    SELECT 1
    FROM stg_routes r
    WHERE r.route_id = t.route_id
)

UNION ALL

SELECT 'TRIP -> SERVICE', COUNT(*)
FROM stg_trips t
WHERE NOT EXISTS (
    SELECT 1
    FROM stg_calendar c
    WHERE c.service_id = t.service_id
)

UNION ALL

SELECT 'STOP_TIME -> TRIP', COUNT(*)
FROM stg_stop_times s
WHERE NOT EXISTS (
    SELECT 1
    FROM stg_trips t
    WHERE t.trip_id = s.trip_id
)

UNION ALL

SELECT 'STOP_TIME -> STOP', COUNT(*)
FROM stg_stop_times s
WHERE NOT EXISTS (
    SELECT 1
    FROM stg_stops p
    WHERE p.stop_id = s.stop_id
);

PROMPT ==========================================
PROMPT 4. CHECK INVALID NUMERIC VALUES
PROMPT ==========================================

SELECT 'STOP_LATITUDE' AS field_name, COUNT(*) AS invalid_count
FROM stg_stops
WHERE VALIDATE_CONVERSION(TRIM(stop_lat) AS NUMBER) = 0

UNION ALL

SELECT 'STOP_LONGITUDE', COUNT(*)
FROM stg_stops
WHERE VALIDATE_CONVERSION(TRIM(stop_lon) AS NUMBER) = 0

UNION ALL

SELECT 'ROUTE_TYPE', COUNT(*)
FROM stg_routes
WHERE VALIDATE_CONVERSION(TRIM(route_type) AS NUMBER) = 0

UNION ALL

SELECT 'TRIP_DIRECTION', COUNT(*)
FROM stg_trips
WHERE TRIM(direction_id) IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(direction_id) AS NUMBER) = 0

UNION ALL

SELECT 'STOP_SEQUENCE', COUNT(*)
FROM stg_stop_times
WHERE VALIDATE_CONVERSION(TRIM(stop_sequence) AS NUMBER) = 0;

PROMPT ==========================================
PROMPT 5. CHECK NUMERIC VALUE RANGES
PROMPT ==========================================

SELECT 'STOP_LATITUDE_OUT_OF_RANGE' AS field_name,
       COUNT(*) AS invalid_count
FROM stg_stops
WHERE VALIDATE_CONVERSION(TRIM(stop_lat) AS NUMBER) = 1
  AND TRIM(stop_lat) IS NOT NULL
  AND (TO_NUMBER(TRIM(stop_lat)) < -90
       OR TO_NUMBER(TRIM(stop_lat)) > 90)

UNION ALL

SELECT 'STOP_LONGITUDE_OUT_OF_RANGE', COUNT(*)
FROM stg_stops
WHERE VALIDATE_CONVERSION(TRIM(stop_lon) AS NUMBER) = 1
  AND TRIM(stop_lon) IS NOT NULL
  AND (TO_NUMBER(TRIM(stop_lon)) < -180
       OR TO_NUMBER(TRIM(stop_lon)) > 180)

UNION ALL

SELECT 'ROUTE_TYPE_OUT_OF_RANGE', COUNT(*)
FROM stg_routes
WHERE VALIDATE_CONVERSION(TRIM(route_type) AS NUMBER) = 1
  AND TRIM(route_type) IS NOT NULL
  AND TO_NUMBER(TRIM(route_type)) NOT BETWEEN 0 AND 7

UNION ALL

SELECT 'TRIP_DIRECTION_OUT_OF_RANGE', COUNT(*)
FROM stg_trips
WHERE TRIM(direction_id) IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(direction_id) AS NUMBER) = 1
  AND TO_NUMBER(TRIM(direction_id)) NOT IN (0, 1)

UNION ALL

SELECT 'STOP_SEQUENCE_NOT_POSITIVE', COUNT(*)
FROM stg_stop_times
WHERE VALIDATE_CONVERSION(TRIM(stop_sequence) AS NUMBER) = 1
  AND TRIM(stop_sequence) IS NOT NULL
  AND TO_NUMBER(TRIM(stop_sequence)) <= 0;

PROMPT ==========================================
PROMPT 6. CHECK INVALID DATES AND TIMES
PROMPT ==========================================

SELECT 'CALENDAR_START_DATE' AS field_name,
       COUNT(*) AS invalid_count
FROM stg_calendar
WHERE VALIDATE_CONVERSION(TRIM(start_date) AS DATE, 'YYYYMMDD') = 0

UNION ALL

SELECT 'CALENDAR_END_DATE', COUNT(*)
FROM stg_calendar
WHERE VALIDATE_CONVERSION(TRIM(end_date) AS DATE, 'YYYYMMDD') = 0

UNION ALL

SELECT 'ARRIVAL_TIME_FORMAT', COUNT(*)
FROM stg_stop_times
WHERE TRIM(arrival_time) IS NOT NULL
  AND NOT REGEXP_LIKE(
      TRIM(arrival_time),
      '^[0-9]{1,4}:[0-5][0-9]:[0-5][0-9]$'
  )

UNION ALL

SELECT 'DEPARTURE_TIME_FORMAT', COUNT(*)
FROM stg_stop_times
WHERE TRIM(departure_time) IS NOT NULL
  AND NOT REGEXP_LIKE(
      TRIM(departure_time),
      '^[0-9]{1,4}:[0-5][0-9]:[0-5][0-9]$'
  );

PROMPT ==========================================
PROMPT 7. CHECK SERVICE CALENDAR VALUES
PROMPT ==========================================

SELECT 'INVALID_MONDAY' AS field_name, COUNT(*) AS invalid_count
FROM stg_calendar
WHERE TRIM(monday) NOT IN ('0', '1')
   OR TRIM(monday) IS NULL

UNION ALL

SELECT 'INVALID_TUESDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(tuesday) NOT IN ('0', '1')
   OR TRIM(tuesday) IS NULL

UNION ALL

SELECT 'INVALID_WEDNESDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(wednesday) NOT IN ('0', '1')
   OR TRIM(wednesday) IS NULL

UNION ALL

SELECT 'INVALID_THURSDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(thursday) NOT IN ('0', '1')
   OR TRIM(thursday) IS NULL

UNION ALL

SELECT 'INVALID_FRIDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(friday) NOT IN ('0', '1')
   OR TRIM(friday) IS NULL

UNION ALL

SELECT 'INVALID_SATURDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(saturday) NOT IN ('0', '1')
   OR TRIM(saturday) IS NULL

UNION ALL

SELECT 'INVALID_SUNDAY', COUNT(*)
FROM stg_calendar
WHERE TRIM(sunday) NOT IN ('0', '1')
   OR TRIM(sunday) IS NULL

UNION ALL

SELECT 'INVALID_DATE_RANGE', COUNT(*)
FROM stg_calendar
WHERE VALIDATE_CONVERSION(TRIM(start_date) AS DATE, 'YYYYMMDD') = 1
  AND VALIDATE_CONVERSION(TRIM(end_date) AS DATE, 'YYYYMMDD') = 1
  AND TO_DATE(TRIM(start_date), 'YYYYMMDD')
      > TO_DATE(TRIM(end_date), 'YYYYMMDD');

PROMPT ==========================================
PROMPT 8. CHECK OTHER REQUIRED FIELDS
PROMPT ==========================================

SELECT 'STOP_LATITUDE_MISSING' AS field_name,
       COUNT(*) AS missing_count
FROM stg_stops
WHERE TRIM(stop_lat) IS NULL

UNION ALL

SELECT 'STOP_LONGITUDE_MISSING', COUNT(*)
FROM stg_stops
WHERE TRIM(stop_lon) IS NULL

UNION ALL

SELECT 'ROUTE_LONG_NAME_MISSING', COUNT(*)
FROM stg_routes
WHERE TRIM(route_long_name) IS NULL

UNION ALL

SELECT 'ROUTE_TYPE_MISSING', COUNT(*)
FROM stg_routes
WHERE TRIM(route_type) IS NULL

UNION ALL

SELECT 'CALENDAR_START_DATE_MISSING', COUNT(*)
FROM stg_calendar
WHERE TRIM(start_date) IS NULL

UNION ALL

SELECT 'CALENDAR_END_DATE_MISSING', COUNT(*)
FROM stg_calendar
WHERE TRIM(end_date) IS NULL

UNION ALL

SELECT 'STOP_SEQUENCE_MISSING', COUNT(*)
FROM stg_stop_times
WHERE TRIM(stop_sequence) IS NULL;

PROMPT ==========================================
PROMPT 9. DATA CLEANING SUMMARY
PROMPT ==========================================

PROMPT Raw staging records are preserved.
PROMPT No source records have been deleted.
PROMPT No source records have been modified.
PROMPT Invalid records, if any, must be resolved before target loading.

SELECT 'STG_AGENCY' AS table_name, COUNT(*) AS rows_checked,
       0 AS rows_modified
FROM stg_agency

UNION ALL
SELECT 'STG_CALENDAR', COUNT(*), 0 FROM stg_calendar

UNION ALL
SELECT 'STG_ROUTES', COUNT(*), 0 FROM stg_routes

UNION ALL
SELECT 'STG_STOPS', COUNT(*), 0 FROM stg_stops

UNION ALL
SELECT 'STG_TRIPS', COUNT(*), 0 FROM stg_trips

UNION ALL
SELECT 'STG_STOP_TIMES', COUNT(*), 0 FROM stg_stop_times;
