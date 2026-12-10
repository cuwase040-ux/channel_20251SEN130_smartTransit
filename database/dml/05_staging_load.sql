-- ============================================================
-- Student Name : Uwase Channel
-- Student ID   : 20251SEN130
-- Group        : I
-- Project      : Smart Transit Monitor
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Instructor   : Eric Maniraguha
-- Script       : 05_staging_load.sql
-- Purpose      : Create staging tables for raw Kigali GTFS data
-- ============================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- ============================================================
-- 1. STAGING TABLE: AGENCY
-- Source: agency.txt
-- ============================================================

CREATE TABLE stg_agency (
    agency_id       VARCHAR2(100),
    agency_name     VARCHAR2(200),
    agency_url      VARCHAR2(500),
    agency_timezone VARCHAR2(100)
)
TABLESPACE TRANSIT_DATA;

-- ============================================================
-- 2. STAGING TABLE: CALENDAR
-- Source: calendar.txt
-- ============================================================

CREATE TABLE stg_calendar (
    service_id VARCHAR2(100),
    monday     VARCHAR2(10),
    tuesday    VARCHAR2(10),
    wednesday  VARCHAR2(10),
    thursday   VARCHAR2(10),
    friday     VARCHAR2(10),
    saturday   VARCHAR2(10),
    sunday     VARCHAR2(10),
    start_date VARCHAR2(20),
    end_date   VARCHAR2(20)
)
TABLESPACE TRANSIT_DATA;

-- ============================================================
-- 3. STAGING TABLE: ROUTES
-- Source: routes.txt
-- ============================================================

CREATE TABLE stg_routes (
    route_id         VARCHAR2(100),
    agency_id        VARCHAR2(100),
    route_short_name VARCHAR2(200),
    route_long_name  VARCHAR2(300),
    route_type       VARCHAR2(20),
    route_desc       VARCHAR2(1000)
)
TABLESPACE TRANSIT_DATA;

-- ============================================================
-- 4. STAGING TABLE: STOPS
-- Source: stops.txt
-- ============================================================

CREATE TABLE stg_stops (
    stop_id   VARCHAR2(100),
    stop_name VARCHAR2(300),
    stop_lat  VARCHAR2(50),
    stop_lon  VARCHAR2(50)
)
TABLESPACE TRANSIT_DATA;

-- ============================================================
-- 5. STAGING TABLE: TRIPS
-- Source: trips.txt
-- ============================================================

CREATE TABLE stg_trips (
    route_id     VARCHAR2(100),
    service_id   VARCHAR2(100),
    trip_id      VARCHAR2(100),
    direction_id VARCHAR2(20),
    shape_id     VARCHAR2(100)
)
TABLESPACE TRANSIT_DATA;

-- ============================================================
-- 6. STAGING TABLE: STOP_TIMES
-- Source: stop_times.txt
-- ============================================================

CREATE TABLE stg_stop_times (
    trip_id        VARCHAR2(100),
    arrival_time   VARCHAR2(50),
    departure_time VARCHAR2(50),
    stop_id        VARCHAR2(100),
    stop_sequence  VARCHAR2(20)
)
TABLESPACE TRANSIT_DATA;
