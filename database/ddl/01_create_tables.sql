
-- ============================================================
-- Student Name : Uwase Channel
-- Student ID   : 20251SEN130
-- Group        : I
-- Project      : Smart Transit Monitor
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Instructor   : Eric Maniraguha
-- Script       : 01_create_tables.sql
-- Purpose      : Create the project tables in parent-first order
-- ============================================================

-- Set the tablespace for the project tables.
-- All project tables will be stored in TRANSIT_DATA.

-- ============================================================
-- 1. AGENCY
-- Purpose: Stores public transport agency information.
-- ============================================================

CREATE TABLE agency (
    agency_id       VARCHAR2(20)  NOT NULL,
    agency_name     VARCHAR2(100) NOT NULL,
    agency_url      VARCHAR2(500),
    agency_timezone VARCHAR2(50),

    CONSTRAINT pk_agency PRIMARY KEY (agency_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 2. SERVICE_CALENDAR
-- Purpose: Stores the operating days and date range of a service.
-- ============================================================

CREATE TABLE service_calendar (
    service_id  VARCHAR2(50) NOT NULL,
    monday      NUMBER(1)    NOT NULL,
    tuesday     NUMBER(1)    NOT NULL,
    wednesday   NUMBER(1)    NOT NULL,
    thursday    NUMBER(1)    NOT NULL,
    friday      NUMBER(1)    NOT NULL,
    saturday    NUMBER(1)    NOT NULL,
    sunday      NUMBER(1)    NOT NULL,
    start_date  DATE         NOT NULL,
    end_date    DATE         NOT NULL,

    CONSTRAINT pk_service_calendar PRIMARY KEY (service_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 3. ROUTE
-- Purpose: Stores public transport route information.
-- ============================================================

CREATE TABLE route (
    route_id         VARCHAR2(20)  NOT NULL,
    agency_id        VARCHAR2(20)  NOT NULL,
    route_short_name VARCHAR2(50),
    route_long_name  VARCHAR2(150) NOT NULL,
    route_type       NUMBER(2)     NOT NULL,
    route_desc       VARCHAR2(500),

    CONSTRAINT pk_route PRIMARY KEY (route_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 4. STOP
-- Purpose: Stores bus stop names and geographical coordinates.
-- ============================================================

CREATE TABLE stop (
    stop_id   VARCHAR2(20)  NOT NULL,
    stop_name VARCHAR2(100) NOT NULL,
    stop_lat  NUMBER(10,7)  NOT NULL,
    stop_lon  NUMBER(10,7)  NOT NULL,

    CONSTRAINT pk_stop PRIMARY KEY (stop_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 5. SCHEDULED_TRIP
-- Purpose: Stores scheduled trips assigned to routes and services.
-- ============================================================

CREATE TABLE scheduled_trip (
    trip_id      VARCHAR2(20) NOT NULL,
    route_id     VARCHAR2(20) NOT NULL,
    service_id   VARCHAR2(50) NOT NULL,
    direction_id NUMBER(1),

    CONSTRAINT pk_scheduled_trip PRIMARY KEY (trip_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 6. SCHEDULED_STOP_TIME
-- Purpose: Stores the scheduled stop sequence and times for trips.
-- ============================================================

CREATE TABLE scheduled_stop_time (
    scheduled_stop_time_id NUMBER GENERATED ALWAYS AS IDENTITY,
    trip_id                VARCHAR2(20) NOT NULL,
    stop_sequence          NUMBER(5)   NOT NULL,
    stop_id                VARCHAR2(20) NOT NULL,
    arrival_time           VARCHAR2(10),
    departure_time         VARCHAR2(10),

    CONSTRAINT pk_scheduled_stop_time
        PRIMARY KEY (scheduled_stop_time_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 7. OBSERVER
-- Purpose: Stores anonymous codes for people recording observations.
-- ============================================================

CREATE TABLE observer (
    observer_id   NUMBER GENERATED ALWAYS AS IDENTITY,
    observer_code VARCHAR2(30) NOT NULL,

    CONSTRAINT pk_observer PRIMARY KEY (observer_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 8. TRIP_OBSERVATION
-- Purpose: Stores actual observations of scheduled bus services.
-- ============================================================

CREATE TABLE trip_observation (
    observation_id          NUMBER GENERATED ALWAYS AS IDENTITY,
    scheduled_stop_time_id  NUMBER        NOT NULL,
    observer_id             NUMBER,
    observation_date        DATE          NOT NULL,
    observation_type        VARCHAR2(10)  NOT NULL,
    actual_datetime         TIMESTAMP,
    passenger_count_estimate NUMBER(5),
    delay_minutes           NUMBER(7,2),
    punctuality_status      VARCHAR2(10),
    record_status           VARCHAR2(10)  NOT NULL,
    observer_note           VARCHAR2(1000),

    CONSTRAINT pk_trip_observation
        PRIMARY KEY (observation_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;


-- ============================================================
-- 9. DELAY_SUMMARY
-- Purpose: Stores summarized bus delay and punctuality statistics.
-- ============================================================

CREATE TABLE delay_summary (
    summary_id          NUMBER GENERATED ALWAYS AS IDENTITY,
    route_id            VARCHAR2(20) NOT NULL,
    summary_date        DATE         NOT NULL,
    period_type         VARCHAR2(10) NOT NULL,
    observation_count   NUMBER(8)    NOT NULL,
    avg_delay_minutes   NUMBER(7,2),
    on_time_percent     NUMBER(5,2),

    CONSTRAINT pk_delay_summary
        PRIMARY KEY (summary_id)
        USING INDEX TABLESPACE TRANSIT_INDEX
)
TABLESPACE TRANSIT_DATA;
