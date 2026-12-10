# Physical Data Dictionary
**Project:** Smart Transit Monitor: Public Transport Reliability and Delay Monitoring System

**Student:** Uwase Channel
**Student ID:** 20251SEN130
**Course:** INSY 8311 - Database Development with PL/SQL

This dictionary documents the physical Oracle database design, including data types, sizes, nullability, constraints and design justifications.

## 1. AGENCY

**Purpose:** Stores information about public transport agencies operating the monitored routes.

**3NF justification:** Every non-key attribute depends directly on the primary key `agency_id`. There are no repeating groups, partial dependencies or transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| agency_id | VARCHAR2(20) | No | PRIMARY KEY | Preserves the source agency identifier as text |
| agency_name | VARCHAR2(100) | No | NOT NULL | Stores the agency name with room for future values |
| agency_url | VARCHAR2(500) | Yes | None | Optional website; source values are currently missing |
| agency_timezone | VARCHAR2(50) | Yes | None | Optional time-zone identifier; source values are currently missing |

**Table-level constraints:**
- `pk_agency`: Primary key on `agency_id`.
- `agency_name` must not be NULL.

**Tablespace:** TRANSIT_DATA.

## 2. SERVICE_CALENDAR

**Purpose:** Stores the days and date range during which a public transport service operates.

**3NF justification:** All non-key attributes describe the service identified by `service_id`. There are no repeating groups, partial dependencies or transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| service_id | VARCHAR2(50) | No | PRIMARY KEY | Preserves the GTFS service identifier as text |
| monday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Monday |
| tuesday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Tuesday |
| wednesday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Wednesday |
| thursday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Thursday |
| friday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Friday |
| saturday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Saturday |
| sunday | NUMBER(1,0) | No | ck_service_days | Indicates whether the service operates on Sunday |
| start_date | DATE | No | NOT NULL | Stores the first date on which the service is valid |
| end_date | DATE | No | NOT NULL | Stores the last date on which the service is valid |

**Table-level constraints:**
- `pk_service_calendar`: Primary key on `service_id`.
- `ck_service_days`: Ensures all seven weekday values are either 0 or 1.
- `ck_service_date_range`: Ensures `start_date` is not later than `end_date`.

**Date conversion:** GTFS dates are supplied as `YYYYMMDD` text and will be converted to Oracle `DATE` values during data loading.

**Tablespace:** TRANSIT_DATA.

## 3. ROUTE

**Purpose:** Stores public transport routes and their identifying information.

**3NF justification:** Every non-key attribute depends directly on the primary key `route_id`. Agency details are stored separately in AGENCY, avoiding transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| route_id | VARCHAR2(20) | No | PRIMARY KEY | Preserves the GTFS route identifier as text |
| agency_id | VARCHAR2(20) | No | FOREIGN KEY | References the agency operating the route |
| route_short_name | VARCHAR2(50) | Yes | None | Optional short public route label |
| route_long_name | VARCHAR2(150) | No | NOT NULL | Stores the descriptive route name |
| route_type | NUMBER(2,0) | No | CHECK (0-7) | Stores the GTFS transport category |
| route_desc | VARCHAR2(500) | Yes | None | Optional route description |

**Table-level constraints:**
- `pk_route`: Primary key on `route_id`.
- `fk_route_agency`: Foreign key on `agency_id` referencing `AGENCY(agency_id)`.
- `ck_route_type`: Restricts `route_type` to valid GTFS route types from 0 to 7.
- Required columns: `route_id`, `agency_id`, `route_long_name`, `route_type`.

**Tablespace:** TRANSIT_DATA.

## 4. STOP

**Purpose:** Stores the names and geographic coordinates of public transport stops.

**3NF justification:** Every non-key attribute depends directly on the primary key `stop_id`. There are no partial dependencies or transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| stop_id | VARCHAR2(20) | No | PRIMARY KEY | Preserves the GTFS stop identifier as text |
| stop_name | VARCHAR2(100) | No | NOT NULL | Stores the stop name |
| stop_lat | NUMBER(10,7) | No | CHECK (-90 to 90) | Stores latitude with decimal precision |
| stop_lon | NUMBER(10,7) | No | CHECK (-180 to 180) | Stores longitude with decimal precision |

**Table-level constraints:**
- `pk_stop`: Primary key on `stop_id`.
- `ck_stop_lat`: Ensures latitude is between -90 and 90.
- `ck_stop_lon`: Ensures longitude is between -180 and 180.
- All columns are mandatory (`NOT NULL`).

**Tablespace:** TRANSIT_DATA.

## 5. SCHEDULED_TRIP

**Purpose:** Stores scheduled public transport trips and links each trip to its route and service calendar.

**3NF justification:** Every non-key attribute depends directly on the primary key `trip_id`. Route and service details are stored separately, avoiding transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| trip_id | VARCHAR2(20) | No | PRIMARY KEY | Preserves the GTFS trip identifier as text |
| route_id | VARCHAR2(20) | No | FOREIGN KEY | References the route operated by the trip |
| service_id | VARCHAR2(50) | No | FOREIGN KEY | References the service calendar |
| direction_id | NUMBER(1,0) | Yes | CHECK (0,1) | Optional direction indicator |

**Table-level constraints:**
- `pk_scheduled_trip`: Primary key on `trip_id`.
- `fk_trip_route`: Foreign key on `route_id` referencing `ROUTE(route_id)`.
- `fk_trip_service`: Foreign key on `service_id` referencing `SERVICE_CALENDAR(service_id)`.
- `ck_trip_direction`: Restricts `direction_id` to 0 or 1 when provided.
- `route_id` and `service_id` must not be NULL.

**Tablespace:** TRANSIT_DATA.

## 6. SCHEDULED_STOP_TIME

**Purpose:** Stores the scheduled arrival and departure times for each stop visited by a scheduled trip, including the order of stops.

**3NF justification:** Every non-key attribute describes the scheduled stop-time record identified by `scheduled_stop_time_id`. The combination of `trip_id` and `stop_sequence` is unique. Trip and stop details are stored separately, avoiding transitive dependencies.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| scheduled_stop_time_id | NUMBER | No | PRIMARY KEY | Surrogate identifier generated by a sequence |
| trip_id | VARCHAR2(20) | No | FOREIGN KEY | References the scheduled trip |
| stop_sequence | NUMBER(5,0) | No | UNIQUE with trip_id; CHECK (> 0) | Identifies the stop's position within a trip |
| stop_id | VARCHAR2(20) | No | FOREIGN KEY | References the scheduled stop location |
| arrival_time | VARCHAR2(10) | Yes | ck_sst_arrival_format | GTFS time in HH:MM:SS format; hours may exceed 23 |
| departure_time | VARCHAR2(10) | Yes | ck_sst_departure_format | GTFS time in HH:MM:SS format; hours may exceed 23 |

**Table-level constraints:**
- `pk_scheduled_stop_time`: Primary key on `scheduled_stop_time_id`.
- `fk_sst_trip`: Foreign key on `trip_id` referencing `SCHEDULED_TRIP(trip_id)`.
- `fk_sst_stop`: Foreign key on `stop_id` referencing `STOP(stop_id)`.
- `uq_sst_trip_sequence`: Unique constraint on `(trip_id, stop_sequence)`.
- `ck_sst_sequence`: Ensures `stop_sequence` is greater than zero.
- `ck_sst_arrival_format`: Ensures arrival_time follows the GTFS H:MM:SS or HH:MM:SS format, allowing hours beyond 23.
- `ck_sst_departure_format`: Ensures departure_time follows the GTFS H:MM:SS or HH:MM:SS format, allowing hours beyond 23.
- `trip_id`, `stop_sequence`, and `stop_id` must not be NULL.

**Time storage decision:** GTFS scheduled times are stored as `VARCHAR2(10)` because GTFS permits hours greater than 23 to represent service times after midnight. This preserves the original schedule values without losing service-day information.

**Tablespace:** TRANSIT_DATA.

## 7. OBSERVER

**Purpose:** Stores anonymous identifiers for individuals who collect actual public transport observations.

**3NF justification:** The observer code depends directly on the primary key `observer_id`. No personal details or additional attributes are stored, avoiding unnecessary personal data collection.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| observer_id | NUMBER | No | PRIMARY KEY | Surrogate identifier generated by a sequence |
| observer_code | VARCHAR2(30) | No | UNIQUE | Anonymous code identifying the observer |

**Table-level constraints:**
- `pk_observer`: Primary key on `observer_id`.
- `uq_observer_code`: Unique constraint on `observer_code`.
- Both columns must not be NULL.

**Privacy decision:** The system stores anonymous observer codes instead of names, phone numbers, or personal identification details.

**Data availability:** No actual observer records have been collected yet. Observer records will be added when field observations begin.

**Tablespace:** TRANSIT_DATA.

## 8. TRIP_OBSERVATION

**Purpose:** Stores actual public transport observations collected at scheduled stops, allowing comparison between scheduled and actual bus performance.

**3NF justification:** Every non-key attribute describes the observation identified by `observation_id`. Scheduled stop-time and observer details are stored in their respective tables to avoid unnecessary duplication. `delay_minutes` and `punctuality_status` are intentionally stored derived attributes, calculated from scheduled and actual times and maintained by PL/SQL. These attributes represent a controlled denormalization and must be kept consistent with the underlying observation data.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| observation_id | NUMBER | No | PRIMARY KEY | Surrogate identifier generated by a sequence |
| scheduled_stop_time_id | NUMBER | No | FOREIGN KEY | References the scheduled stop-time record |
| observer_id | NUMBER | Yes | FOREIGN KEY | Optional reference to an anonymous observer |
| observation_date | DATE | No | NOT NULL | Stores the GTFS service date being observed |
| observation_type | VARCHAR2(10) | No | CHECK (DEPARTURE, ARRIVAL) | Identifies the type of observation |
| actual_datetime | TIMESTAMP(6) | Yes | NULL allowed | Stores the actual local observation date and time |
| passenger_count_estimate | NUMBER(5,0) | Yes | CHECK (>= 0) | Stores an estimated passenger count |
| delay_minutes | NUMBER(7,2) | Yes | Derived attribute | Stores the difference between actual and scheduled time |
| punctuality_status | VARCHAR2(10) | Yes | CHECK (EARLY, ON_TIME, DELAYED, MISSED) | Stores the derived punctuality classification |
| record_status | VARCHAR2(10) | No | CHECK (ACTIVE, ARCHIVED) | Identifies whether the observation is active or archived |
| observer_note | VARCHAR2(1000) | Yes | None | Stores optional notes about the observation |

**Table-level constraints:**
- `pk_trip_observation`: Primary key on `observation_id`.
- `fk_obs_sst`: Foreign key on `scheduled_stop_time_id` referencing `SCHEDULED_STOP_TIME(scheduled_stop_time_id)`.
- `fk_obs_observer`: Foreign key on `observer_id` referencing `OBSERVER(observer_id)`, with ON DELETE SET NULL.
- `ck_obs_type`: Restricts observation type to DEPARTURE or ARRIVAL.
- `ck_obs_passengers`: Ensures passenger estimates are zero or greater.
- `ck_obs_punctuality`: Restricts punctuality status to EARLY, ON_TIME, DELAYED or MISSED.
- `ck_obs_record_status`: Restricts record status to ACTIVE or ARCHIVED.
- `ck_obs_missed_time`: A MISSED observation must have a NULL actual_datetime.
- Mandatory columns: observation_id, scheduled_stop_time_id, observation_date, observation_type and record_status.

**Date and time decision:** observation_date stores the GTFS service date. actual_datetime stores the actual local date and time using Oracle TIMESTAMP(6).

**Derived attributes:** delay_minutes and punctuality_status will be maintained by PL/SQL based on scheduled and actual times. A MISSED observation has no actual_datetime.

**Data availability:** No actual field observations have been collected yet. The system will not use invented observation records.

**Privacy decision:** Observer references use anonymous observer codes rather than personal identifying information.

**Tablespace:** TRANSIT_DATA.

## 9. DELAY_SUMMARY

**Purpose:** Stores aggregated public transport reliability and delay statistics for each route, date and service period.

**3NF justification:** Every non-key attribute describes the summary identified by `summary_id`. The combination of `route_id`, `summary_date`, and `period_type` is unique, preventing duplicate summaries for the same route, date, and period. Summary values are intentionally stored aggregates derived from trip observations and maintained by PL/SQL. This represents a controlled denormalization for reporting purposes.

| Column | Oracle Data Type | Nullable | Constraints | Justification |
|---|---|---|---|---|
| summary_id | NUMBER | No | PRIMARY KEY | Surrogate identifier generated by a sequence |
| route_id | VARCHAR2(20) | No | FOREIGN KEY | References the route being summarized |
| summary_date | DATE | No | NOT NULL | Stores the date covered by the summary |
| period_type | VARCHAR2(10) | No | CHECK (PEAK, OFF_PEAK) | Identifies the service period |
| observation_count | NUMBER(8,0) | No | CHECK (>= 0) | Number of observations included |
| avg_delay_minutes | NUMBER(7,2) | Yes | Average delay in minutes |
| on_time_percent | NUMBER(5,2) | Yes | CHECK (0-100) | Percentage of on-time observations |

**Table-level constraints:**
- `pk_delay_summary`: Primary key on `summary_id`.
- `fk_ds_route`: Foreign key on `route_id` referencing `ROUTE(route_id)`.
- `uq_ds_route_date_period`: Unique constraint on `(route_id, summary_date, period_type)`.
- `ck_ds_period`: Restricts period_type to PEAK or OFF_PEAK.
- `ck_ds_count`: Ensures observation_count is zero or greater.
- `ck_ds_on_time_pct`: Ensures on_time_percent is between 0 and 100 when provided.
- Mandatory columns: route_id, summary_date, period_type and observation_count.

**Summary maintenance:** Summary values will be calculated from actual TRIP_OBSERVATION records and refreshed using PL/SQL. No invented summary records will be loaded.

**Tablespace:** TRANSIT_DATA.
