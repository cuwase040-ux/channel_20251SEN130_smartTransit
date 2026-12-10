-- ============================================================
-- Student Name : Uwase Channel
-- Student ID   : 20251SEN130
-- Group        : I
-- Project      : Smart Transit Monitor
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Instructor   : Eric Maniraguha
-- Script       : 04_views.sql
-- Purpose      : Create reporting and protected database views
-- ============================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- ============================================================
-- VIEW 1: ROUTE SCHEDULE REPORT
-- Purpose: Display routes with their scheduled trips and stops.
-- ============================================================

CREATE OR REPLACE VIEW vw_route_schedule_report AS
SELECT
    r.route_id,
    r.route_short_name,
    r.route_long_name,
    r.route_type,
    a.agency_name,
    t.trip_id,
    t.direction_id,
    sst.stop_sequence,
    s.stop_id,
    s.stop_name,
    sst.arrival_time,
    sst.departure_time
FROM route r
JOIN agency a
    ON r.agency_id = a.agency_id
JOIN scheduled_trip t
    ON r.route_id = t.route_id
JOIN scheduled_stop_time sst
    ON t.trip_id = sst.trip_id
JOIN stop s
    ON sst.stop_id = s.stop_id;

-- ============================================================
-- VIEW 2: ROUTE PERFORMANCE SUMMARY
-- Purpose: Summarize actual performance by route and date.
-- ============================================================

CREATE OR REPLACE VIEW vw_route_performance AS
SELECT
    r.route_id,
    r.route_long_name,
    o.observation_date,
    COUNT(*) AS observation_count,
    ROUND(AVG(o.delay_minutes), 2) AS avg_delay_minutes,
    ROUND(
        100 * SUM(
            CASE
                WHEN o.punctuality_status IN ('EARLY', 'ON_TIME')
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(o.punctuality_status), 0),
        2
    ) AS on_time_percent
FROM trip_observation o
JOIN scheduled_stop_time sst
    ON o.scheduled_stop_time_id = sst.scheduled_stop_time_id
JOIN scheduled_trip t
    ON sst.trip_id = t.trip_id
JOIN route r
    ON t.route_id = r.route_id
WHERE o.record_status = 'ACTIVE'
GROUP BY
    r.route_id,
    r.route_long_name,
    o.observation_date;

-- ============================================================
-- VIEW 3: ACTIVE OBSERVATIONS
-- Purpose: Display active observations without allowing changes.
-- Protection: WITH READ ONLY.
-- ============================================================

CREATE OR REPLACE VIEW vw_active_observations AS
SELECT
    observation_id,
    scheduled_stop_time_id,
    observer_id,
    observation_date,
    observation_type,
    actual_datetime,
    passenger_count_estimate,
    delay_minutes,
    punctuality_status,
    record_status,
    observer_note
FROM trip_observation
WHERE record_status = 'ACTIVE'
WITH READ ONLY;
