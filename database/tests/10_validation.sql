
/*
    Student Name: Uwase Channel
    Student ID: 20251SEN130
    Group: I
    Project: Smart Transit Monitor
    Course: INSY 8311 - Database Development with PL/SQL
    Instructor: Eric Maniraguha

    Script: 10_validation.sql
    Purpose: Validate normalized records, relationships,
             constraints, joins, GROUP BY and subqueries.
*/

SET DEFINE OFF;
SET SQLBLANKLINES ON;
SET PAGESIZE 100;
SET LINESIZE 200;

PROMPT =====================================================
PROMPT PHASE IV - FINAL DATABASE VALIDATION
PROMPT =====================================================

-------------------------------------------------------------
-- 1. RECORD COUNTS FOR ALL NINE TABLES
-------------------------------------------------------------


-------------------------------------------------------------
-- 1. RECORD COUNTS FOR ALL NINE TABLES
-------------------------------------------------------------

PROMPT
PROMPT 1. RECORD COUNTS
PROMPT

SELECT TABLE_NAME, TOTAL_ROWS
FROM (
    SELECT 'AGENCY' AS TABLE_NAME, COUNT(*) AS TOTAL_ROWS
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
    SELECT 'DELAY_SUMMARY', COUNT(*) FROM delay_summary
)
ORDER BY TABLE_NAME;

-------------------------------------------------------------
-- 2. TOTAL LOADED SCHEDULED DATA
-------------------------------------------------------------

PROMPT
PROMPT 2. TOTAL SCHEDULED DATA RECORDS
PROMPT

SELECT
    (SELECT COUNT(*) FROM agency)
  + (SELECT COUNT(*) FROM service_calendar)
  + (SELECT COUNT(*) FROM route)
  + (SELECT COUNT(*) FROM stop)
  + (SELECT COUNT(*) FROM scheduled_trip)
  + (SELECT COUNT(*) FROM scheduled_stop_time)
    AS TOTAL_SCHEDULED_RECORDS
FROM dual;

-------------------------------------------------------------
-- 3. REFERENTIAL INTEGRITY - ORPHAN CHECKS
-------------------------------------------------------------

-------------------------------------------------------------
-- 3. REFERENTIAL INTEGRITY - ORPHAN CHECKS
-------------------------------------------------------------

PROMPT
PROMPT 3. REFERENTIAL INTEGRITY CHECKS
PROMPT

SELECT CHECK_NAME, ORPHAN_ROWS
FROM (
    SELECT 'ROUTE WITHOUT AGENCY' AS CHECK_NAME,
           COUNT(*) AS ORPHAN_ROWS
    FROM route r
    WHERE NOT EXISTS (
        SELECT 1 FROM agency a
        WHERE a.agency_id = r.agency_id
    )
    UNION ALL
    SELECT 'TRIP WITHOUT ROUTE', COUNT(*)
    FROM scheduled_trip t
    WHERE NOT EXISTS (
        SELECT 1 FROM route r
        WHERE r.route_id = t.route_id
    )
    UNION ALL
    SELECT 'TRIP WITHOUT SERVICE', COUNT(*)
    FROM scheduled_trip t
    WHERE NOT EXISTS (
        SELECT 1 FROM service_calendar sc
        WHERE sc.service_id = t.service_id
    )
    UNION ALL
    SELECT 'STOP TIME WITHOUT TRIP', COUNT(*)
    FROM scheduled_stop_time sst
    WHERE NOT EXISTS (
        SELECT 1 FROM scheduled_trip t
        WHERE t.trip_id = sst.trip_id
    )
    UNION ALL
    SELECT 'STOP TIME WITHOUT STOP', COUNT(*)
    FROM scheduled_stop_time sst
    WHERE NOT EXISTS (
        SELECT 1 FROM stop s
        WHERE s.stop_id = sst.stop_id
    )
    UNION ALL
    SELECT 'OBSERVATION WITHOUT STOP TIME', COUNT(*)
    FROM trip_observation o
    WHERE NOT EXISTS (
        SELECT 1 FROM scheduled_stop_time sst
        WHERE sst.scheduled_stop_time_id =
              o.scheduled_stop_time_id
    )
    UNION ALL
    SELECT 'SUMMARY WITHOUT ROUTE', COUNT(*)
    FROM delay_summary ds
    WHERE NOT EXISTS (
        SELECT 1 FROM route r
        WHERE r.route_id = ds.route_id
    )
)
ORDER BY CHECK_NAME;


-------------------------------------------------------------
-- 4. CONSTRAINT STATUS
-------------------------------------------------------------

PROMPT
PROMPT 4. TABLE CONSTRAINT STATUS
PROMPT

SELECT
    constraint_type,
    status,
    validated,
    COUNT(*) AS TOTAL_CONSTRAINTS
FROM user_constraints
WHERE table_name IN (
    'AGENCY',
    'SERVICE_CALENDAR',
    'ROUTE',
    'STOP',
    'SCHEDULED_TRIP',
    'SCHEDULED_STOP_TIME',
    'OBSERVER',
    'TRIP_OBSERVATION',
    'DELAY_SUMMARY'
)
GROUP BY constraint_type, status, validated
ORDER BY constraint_type, status;

-------------------------------------------------------------
-- 5. JOIN QUERY - ROUTE SCHEDULE REPORT
-------------------------------------------------------------

PROMPT
PROMPT 5. REPORTING JOIN - SAMPLE ROUTE SCHEDULE
PROMPT

SELECT
    route_id,
    route_short_name,
    agency_name,
    trip_id,
    stop_sequence,
    stop_name,
    arrival_time,
    departure_time
FROM vw_route_schedule_report
WHERE route_id = '101'
  AND ROWNUM <= 10
ORDER BY trip_id, stop_sequence;

-------------------------------------------------------------
-- 6. GROUP BY QUERY - TRIPS PER ROUTE
-------------------------------------------------------------

PROMPT
PROMPT 6. GROUP BY - NUMBER OF TRIPS PER ROUTE
PROMPT

SELECT
    r.route_id,
    r.route_long_name,
    COUNT(t.trip_id) AS TOTAL_TRIPS
FROM route r
LEFT JOIN scheduled_trip t
    ON r.route_id = t.route_id
GROUP BY
    r.route_id,
    r.route_long_name
ORDER BY TOTAL_TRIPS DESC, r.route_id;

-------------------------------------------------------------
-- 7. SUBQUERY - ROUTES ABOVE AVERAGE TRIP COUNT
-------------------------------------------------------------

PROMPT
PROMPT 7. SUBQUERY - ROUTES WITH ABOVE-AVERAGE TRIPS
PROMPT

SELECT
    r.route_id,
    r.route_long_name,
    COUNT(t.trip_id) AS TOTAL_TRIPS
FROM route r
LEFT JOIN scheduled_trip t
    ON r.route_id = t.route_id
GROUP BY
    r.route_id,
    r.route_long_name
HAVING COUNT(t.trip_id) > (
    SELECT AVG(route_trip_count)
    FROM (
        SELECT COUNT(*) AS route_trip_count
        FROM scheduled_trip
        GROUP BY route_id
    )
)
ORDER BY TOTAL_TRIPS DESC;

-------------------------------------------------------------
-- 8. VIEW VALIDATION
-------------------------------------------------------------


-------------------------------------------------------------
-- 8. VIEW VALIDATION
-------------------------------------------------------------

PROMPT
PROMPT 8. REPORTING VIEW VALIDATION
PROMPT

SELECT
    object_name AS view_name,
    status
FROM user_objects
WHERE object_type = 'VIEW'
  AND object_name IN (
      'VW_ROUTE_SCHEDULE_REPORT',
      'VW_ROUTE_PERFORMANCE',
      'VW_ACTIVE_OBSERVATIONS'
  )
ORDER BY object_name;

SELECT
    'VW_ROUTE_SCHEDULE_REPORT' AS VIEW_NAME,
    COUNT(*) AS TOTAL_ROWS
FROM vw_route_schedule_report
UNION ALL
SELECT
    'VW_ROUTE_PERFORMANCE',
    COUNT(*)
FROM vw_route_performance
UNION ALL
SELECT
    'VW_ACTIVE_OBSERVATIONS',
    COUNT(*)
FROM vw_active_observations;


-------------------------------------------------------------
-- 9. FINAL DATA VALIDATION SUMMARY
-------------------------------------------------------------

PROMPT
PROMPT 9. FINAL VALIDATION SUMMARY
PROMPT

SELECT
    (SELECT COUNT(*) FROM agency) AS AGENCIES,
    (SELECT COUNT(*) FROM route) AS ROUTES,
    (SELECT COUNT(*) FROM stop) AS STOPS,
    (SELECT COUNT(*) FROM scheduled_trip) AS TRIPS,
    (SELECT COUNT(*) FROM scheduled_stop_time) AS STOP_TIMES
FROM dual;

PROMPT
PROMPT NOTE:
PROMPT OBSERVER, TRIP_OBSERVATION AND DELAY_SUMMARY
PROMPT REMAIN EMPTY UNTIL GENUINE FIELD OBSERVATIONS
PROMPT AND DERIVED SUMMARIES ARE AVAILABLE.
PROMPT NO ACTUAL OBSERVATIONS HAVE BEEN INVENTED.

PROMPT
PROMPT FINAL DATABASE VALIDATION COMPLETED.
PROMPT =====================================================
