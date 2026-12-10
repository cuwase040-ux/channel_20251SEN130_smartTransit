-- ============================================================
-- Student Name : Uwase Channel
-- Student ID   : 20251SEN130
-- Group        : I
-- Project      : Smart Transit Monitor
-- Course       : INSY 8311 - Database Development with PL/SQL
-- Instructor   : Eric Maniraguha
-- Script       : 03_indexes.sql
-- Purpose      : Create indexes for joins, filtering and searches
-- ============================================================

SET DEFINE OFF;
SET SQLBLANKLINES ON;

-- All additional indexes are stored in TRANSIT_INDEX.

-- ============================================================
-- SECTION 1: FOREIGN KEY INDEXES
-- ============================================================

-- Supports joins from ROUTE to AGENCY.
CREATE INDEX idx_route_agency
ON route (agency_id)
TABLESPACE TRANSIT_INDEX;

-- Supports joins and filtering by route.
CREATE INDEX idx_trip_route
ON scheduled_trip (route_id)
TABLESPACE TRANSIT_INDEX;

-- Supports joins and filtering by service calendar.
CREATE INDEX idx_trip_service
ON scheduled_trip (service_id)
TABLESPACE TRANSIT_INDEX;

-- Supports joins from scheduled stop times to stops.
CREATE INDEX idx_sst_stop
ON scheduled_stop_time (stop_id)
TABLESPACE TRANSIT_INDEX;

-- Supports joins from observations to scheduled stop times.
CREATE INDEX idx_obs_sst
ON trip_observation (scheduled_stop_time_id)
TABLESPACE TRANSIT_INDEX;

-- Supports searches and joins by observer.
CREATE INDEX idx_obs_observer
ON trip_observation (observer_id)
TABLESPACE TRANSIT_INDEX;

-- ============================================================
-- SECTION 2: COMPOSITE INDEX
-- ============================================================

-- Supports reports filtering observations by date and status.
CREATE INDEX idx_obs_date_status
ON trip_observation (observation_date, record_status)
TABLESPACE TRANSIT_INDEX;

-- ============================================================
-- SECTION 3: FUNCTION-BASED INDEX
-- ============================================================

-- Supports case-insensitive searches for stop names using UPPER().
CREATE INDEX idx_stop_name_upper
ON stop (UPPER(stop_name))
TABLESPACE TRANSIT_INDEX;
