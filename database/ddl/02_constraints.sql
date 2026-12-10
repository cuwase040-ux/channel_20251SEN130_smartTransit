
-- ============================================================
-- Student Name : Uwase Channel
-- Student ID   : 20251SEN130
-- Group        : I
-- Project      : Smart Transit Monitor
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Instructor   : Eric Maniraguha
-- Script       : 02_constraints.sql
-- Purpose      : Add named constraints and referential integrity
-- ============================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- Constraints will be added to the nine project tables.


-- ============================================================
-- SECTION 1: RENAME EXISTING NOT NULL CONSTRAINTS
-- Purpose: Replace Oracle-generated names with meaningful names.
-- ============================================================

-- AGENCY
--ALTER TABLE agency RENAME CONSTRAINT SYS_C008220 TO nn_agency_id;
--ALTER TABLE agency RENAME CONSTRAINT SYS_C008221 TO nn_agency_name;

-- DELAY_SUMMARY
--ALTER TABLE delay_summary RENAME CONSTRAINT SYS_C008262 TO nn_ds_id;
--ALTER TABLE delay_summary RENAME CONSTRAINT SYS_C008263 TO nn_ds_route_id;
--ALTER TABLE delay_summary RENAME CONSTRAINT SYS_C008264 TO nn_ds_date;
--ALTER TABLE delay_summary RENAME CONSTRAINT SYS_C008265 TO nn_ds_period;
--ALTER TABLE delay_summary RENAME CONSTRAINT SYS_C008266 TO nn_ds_count;

-- OBSERVER
--ALTER TABLE observer RENAME CONSTRAINT SYS_C008253 TO nn_observer_id;
--ALTER TABLE observer RENAME CONSTRAINT SYS_C008254 TO nn_observer_code;

-- ROUTE
--ALTER TABLE route RENAME CONSTRAINT SYS_C008234 TO nn_route_id;
--ALTER TABLE route RENAME CONSTRAINT SYS_C008235 TO nn_route_agency_id;
--ALTER TABLE route RENAME CONSTRAINT SYS_C008236 TO nn_route_long_name;
--ALTER TABLE route RENAME CONSTRAINT SYS_C008237 TO nn_route_type;

-- SCHEDULED_STOP_TIME
--ALTER TABLE scheduled_stop_time RENAME CONSTRAINT SYS_C008248 TO nn_sst_id;
--ALTER TABLE scheduled_stop_time RENAME CONSTRAINT SYS_C008249 TO nn_sst_trip_id;
--ALTER TABLE scheduled_stop_time RENAME CONSTRAINT SYS_C008250 TO nn_sst_sequence;
--ALTER TABLE scheduled_stop_time RENAME CONSTRAINT SYS_C008251 TO nn_sst_stop_id;

-- SCHEDULED_TRIP
--ALTER TABLE scheduled_trip RENAME CONSTRAINT SYS_C008244 TO nn_trip_id;
--ALTER TABLE scheduled_trip RENAME CONSTRAINT SYS_C008245 TO nn_trip_route_id;
--ALTER TABLE scheduled_trip RENAME CONSTRAINT SYS_C008246 TO nn_trip_service_id;

-- SERVICE_CALENDAR
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008223 TO nn_cal_service_id;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008224 TO nn_cal_monday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008225 TO nn_cal_tuesday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008226 TO nn_cal_wednesday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008227 TO nn_cal_thursday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008228 TO nn_cal_friday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008229 TO nn_cal_saturday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008230 TO nn_cal_sunday;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008231 TO nn_cal_start_date;
--ALTER TABLE service_calendar RENAME CONSTRAINT SYS_C008232 TO nn_cal_end_date;

-- STOP
--ALTER TABLE stop RENAME CONSTRAINT SYS_C008239 TO nn_stop_id;
--ALTER TABLE stop RENAME CONSTRAINT SYS_C008240 TO nn_stop_name;
--ALTER TABLE stop RENAME CONSTRAINT SYS_C008241 TO nn_stop_lat;
--ALTER TABLE stop RENAME CONSTRAINT SYS_C008242 TO nn_stop_lon;

-- TRIP_OBSERVATION
--ALTER TABLE trip_observation RENAME CONSTRAINT SYS_C008256 TO nn_obs_id;
--ALTER TABLE trip_observation RENAME CONSTRAINT SYS_C008257 TO nn_obs_sst_id;
--ALTER TABLE trip_observation RENAME CONSTRAINT SYS_C008258 TO nn_obs_date;
--ALTER TABLE trip_observation RENAME CONSTRAINT SYS_C008259 TO nn_obs_type;
--ALTER TABLE trip_observation RENAME CONSTRAINT SYS_C008260 TO nn_obs_status;

-- ============================================================
-- SECTION 2: FOREIGN KEY CONSTRAINTS
-- Purpose: Establish relationships between project tables.
-- All foreign keys are ENABLED and VALIDATED.
-- ============================================================

-- AGENCY -> ROUTE
-- Default Oracle behavior: NO ACTION
--ALTER TABLE route
--ADD CONSTRAINT fk_route_agency
--FOREIGN KEY (agency_id)
--REFERENCES agency (agency_id)
--ENABLE VALIDATE;

-- ROUTE -> SCHEDULED_TRIP
-- Default Oracle behavior: NO ACTION
--ALTER TABLE scheduled_trip
--ADD CONSTRAINT fk_trip_route
--FOREIGN KEY (route_id)
--REFERENCES route (route_id)
--ENABLE VALIDATE;

-- SERVICE_CALENDAR -> SCHEDULED_TRIP
-- Default Oracle behavior: NO ACTION
--ALTER TABLE scheduled_trip
--ADD CONSTRAINT fk_trip_service
--FOREIGN KEY (service_id)
--REFERENCES service_calendar (service_id)
--ENABLE VALIDATE;

-- SCHEDULED_TRIP -> SCHEDULED_STOP_TIME
-- Default Oracle behavior: NO ACTION
--ALTER TABLE scheduled_stop_time
--ADD CONSTRAINT fk_sst_trip
--FOREIGN KEY (trip_id)
--REFERENCES scheduled_trip (trip_id)
--ENABLE VALIDATE;

-- STOP -> SCHEDULED_STOP_TIME
-- Default Oracle behavior: NO ACTION
--ALTER TABLE scheduled_stop_time
--ADD CONSTRAINT fk_sst_stop
--FOREIGN KEY (stop_id)
--REFERENCES stop (stop_id)
--ENABLE VALIDATE;

-- SCHEDULED_STOP_TIME -> TRIP_OBSERVATION
-- Default Oracle behavior: NO ACTION
--ALTER TABLE trip_observation
--ADD CONSTRAINT fk_obs_sst
--FOREIGN KEY (scheduled_stop_time_id)
--REFERENCES scheduled_stop_time (scheduled_stop_time_id)
--ENABLE VALIDATE;

-- OBSERVER -> TRIP_OBSERVATION
-- Preserve observations when an observer is deleted.
--ALTER TABLE trip_observation
--ADD CONSTRAINT fk_obs_observer
--FOREIGN KEY (observer_id)
--REFERENCES observer (observer_id)
--ON DELETE SET NULL
--ENABLE VALIDATE;

-- ROUTE -> DELAY_SUMMARY
-- Delete associated summaries when a route is deleted.
--ALTER TABLE delay_summary
--ADD CONSTRAINT fk_ds_route
--FOREIGN KEY (route_id)
--REFERENCES route (route_id)
--ON DELETE CASCADE
--ENABLE VALIDATE;

-- ============================================================
-- SECTION 3: UNIQUE CONSTRAINTS
-- Purpose: Prevent duplicate business records.
-- Unique indexes are stored in TRANSIT_INDEX.
-- ============================================================

-- Each observer must have a unique anonymous code.
--ALTER TABLE observer
--ADD CONSTRAINT uq_observer_code
--UNIQUE (observer_code)
--USING INDEX TABLESPACE TRANSIT_INDEX
--ENABLE VALIDATE;

-- A trip cannot visit the same stop sequence twice.
--ALTER TABLE scheduled_stop_time
--ADD CONSTRAINT uq_sst_trip_sequence
--UNIQUE (trip_id, stop_sequence)
--USING INDEX TABLESPACE TRANSIT_INDEX
--ENABLE VALIDATE;

-- One summary per route, date, and period.
--ALTER TABLE delay_summary
--ADD CONSTRAINT uq_ds_route_date_period
--UNIQUE (route_id, summary_date, period_type)
--USING INDEX TABLESPACE TRANSIT_INDEX
--ENABLE VALIDATE;

-- ============================================================
-- SECTION 4: CHECK CONSTRAINTS
-- Purpose: Validate values stored in project tables.
-- All constraints are ENABLED and VALIDATED.
-- ============================================================

-- SERVICE_CALENDAR
ALTER TABLE service_calendar
ADD CONSTRAINT ck_service_days
CHECK (
    monday IN (0, 1)
    AND tuesday IN (0, 1)
    AND wednesday IN (0, 1)
    AND thursday IN (0, 1)
    AND friday IN (0, 1)
    AND saturday IN (0, 1)
    AND sunday IN (0, 1)
)
ENABLE VALIDATE;

ALTER TABLE service_calendar
ADD CONSTRAINT ck_service_date_range
CHECK (start_date <= end_date)
ENABLE VALIDATE;

-- ROUTE
ALTER TABLE route
ADD CONSTRAINT ck_route_type
CHECK (route_type BETWEEN 0 AND 7)
ENABLE VALIDATE;

-- STOP
ALTER TABLE stop
ADD CONSTRAINT ck_stop_lat
CHECK (stop_lat BETWEEN -90 AND 90)
ENABLE VALIDATE;

ALTER TABLE stop
ADD CONSTRAINT ck_stop_lon
CHECK (stop_lon BETWEEN -180 AND 180)
ENABLE VALIDATE;

-- SCHEDULED_TRIP
ALTER TABLE scheduled_trip
ADD CONSTRAINT ck_trip_direction
CHECK (direction_id IS NULL OR direction_id IN (0, 1))
ENABLE VALIDATE;

-- SCHEDULED_STOP_TIME
ALTER TABLE scheduled_stop_time
ADD CONSTRAINT ck_sst_sequence
CHECK (stop_sequence > 0)
ENABLE VALIDATE;

ALTER TABLE scheduled_stop_time
ADD CONSTRAINT ck_sst_arrival_format
CHECK (
    arrival_time IS NULL
    OR REGEXP_LIKE(
        arrival_time,
        '^[0-9]{1,4}:[0-5][0-9]:[0-5][0-9]$'
    )
)
ENABLE VALIDATE;

ALTER TABLE scheduled_stop_time
ADD CONSTRAINT ck_sst_departure_format
CHECK (
    departure_time IS NULL
    OR REGEXP_LIKE(
        departure_time,
        '^[0-9]{1,4}:[0-5][0-9]:[0-5][0-9]$'
    )
)
ENABLE VALIDATE;

-- TRIP_OBSERVATION
ALTER TABLE trip_observation
ADD CONSTRAINT ck_obs_type
CHECK (observation_type IN ('DEPARTURE', 'ARRIVAL'))
ENABLE VALIDATE;

ALTER TABLE trip_observation
ADD CONSTRAINT ck_obs_passengers
CHECK (
    passenger_count_estimate IS NULL
    OR passenger_count_estimate >= 0
)
ENABLE VALIDATE;

ALTER TABLE trip_observation
ADD CONSTRAINT ck_obs_punctuality
CHECK (
    punctuality_status IS NULL
    OR punctuality_status IN ('EARLY', 'ON_TIME', 'DELAYED', 'MISSED')
)
ENABLE VALIDATE;

ALTER TABLE trip_observation
ADD CONSTRAINT ck_obs_record_status
CHECK (record_status IN ('ACTIVE', 'ARCHIVED'))
ENABLE VALIDATE;

ALTER TABLE trip_observation
ADD CONSTRAINT ck_obs_missed_time
CHECK (
    punctuality_status <> 'MISSED'
    OR actual_datetime IS NULL
)
ENABLE VALIDATE;

-- DELAY_SUMMARY
ALTER TABLE delay_summary
ADD CONSTRAINT ck_ds_period
CHECK (period_type IN ('PEAK', 'OFF_PEAK'))
ENABLE VALIDATE;

ALTER TABLE delay_summary
ADD CONSTRAINT ck_ds_count
CHECK (observation_count >= 0)
ENABLE VALIDATE;

ALTER TABLE delay_summary
ADD CONSTRAINT ck_ds_on_time_pct
CHECK (
    on_time_percent IS NULL
    OR on_time_percent BETWEEN 0 AND 100
)
ENABLE VALIDATE;
