# Data Dictionary (logical, no Oracle types or sizes)

Required = value must be present (NOT NULL). Unique = no two rows may share the value. PK = primary key, FK = foreign key.

## AGENCY: one transport agency

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| agency_id | PK | Identifier of the transport agency | Yes | Yes |
| agency_name | | Name of the transport agency | Yes | No |
| agency_url | | Agency website address | No | No |
| agency_timezone | | Time zone used by the agency | No | No |

## SERVICE_CALENDAR: one service pattern (weekdays and date range)
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| service_id | PK | Identifier of the service pattern | Yes | Yes |
| monday … sunday | | 1 if the pattern runs that day, otherwise 0 (seven columns) | Yes | No |
| start_date | | First date the pattern is valid | Yes | No |
| end_date | | Last date the pattern is valid | Yes | No |

## ROUTE: one bus route
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| route_id | PK | Route identifier | Yes | Yes |
| agency_id | FK → AGENCY | Agency operating the route | Yes | No |
| route_short_name | | Route number or code shown to riders | No | No |
| route_long_name | | Descriptive name, for example origin and destination | Yes | No |
| route_desc | | Description of the route, including the areas it serves | No | No |
| route_type | | Transport mode code (bus) | Yes | No |

## STOP: one physical stop
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| stop_id | PK | Stop identifier | Yes | Yes |
| stop_name | | Name of the stop | Yes | No |
| stop_lat | | Latitude | Yes | No |
| stop_lon | | Longitude | Yes | No |


## SCHEDULED_TRIP: one scheduled run of a route
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| trip_id | PK | Trip identifier | Yes | Yes |
| route_id | FK → ROUTE | Route the trip runs on | Yes | No |
| service_id | FK → SERVICE_CALENDAR | Service pattern the trip follows | Yes | No |
| direction_id | | Direction of travel (0 or 1) | No | No |

## SCHEDULED_STOP_TIME: scheduled visit of a trip to a stop (junction SCHEDULED_TRIP ↔ STOP)
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| scheduled_stop_time_id | PK | System-generated identifier for a scheduled stop visit | Yes | Yes |
| trip_id | FK → SCHEDULED_TRIP | Trip | Yes | Unique together with stop_sequence |
| stop_sequence | | Position of the stop within the trip | Yes | Unique together with trip_id |
| stop_id | FK → STOP | Stop visited | Yes | No |
| arrival_time | | Scheduled arrival time | No | No |
| departure_time | | Scheduled departure time | No | No |

## OBSERVER: anonymous field observer
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| observer_id | PK | Identifier | Yes | Yes |
| observer_code | | Anonymous code, never a name, phone or ID number | Yes | Yes |

## TRIP_OBSERVATION: one observed departure or arrival at a stop

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| observation_id | PK | Unique observation identifier | Yes | Yes |
| scheduled_stop_time_id | FK → SCHEDULED_STOP_TIME | Scheduled stop visit being observed | Yes | No |
| observer_id | FK → OBSERVER | Anonymous observer who recorded it; may be unknown | No | No |
| observation_date | | Service date of the scheduled trip | Yes | No |
| observation_type | | DEPARTURE or ARRIVAL | Yes | No |
| actual_datetime | | Actual local date and time; NULL if the bus did not come | No | No |
| passenger_count_estimate | | Approximate passenger count | No | No |
| delay_minutes | | Actual minus scheduled time, calculated by PL/SQL (derived) | No | No |
| punctuality_status | | EARLY, ON_TIME, LATE or MISSED, calculated by PL/SQL (derived) | No | No |
| record_status | | ACTIVE or ARCHIVED (archiving instead of deleting) | Yes | No |
| observer_note | | Free-text note | No | No |

**Date and time handling:**
- `observation_date` represents the GTFS service date, not necessarily the calendar date on which the observation occurred.
- `actual_datetime` stores the actual local date and time in the Africa/Kigali time zone.
- Scheduled GTFS times remain in their original `HH:MM:SS` character format so values beyond midnight, such as `25:10:00`, are preserved.
- If a bus does not arrive, `actual_datetime` is NULL and the observation can still be recorded as MISSED.


## DELAY_SUMMARY: aggregated reliability results (derived)
| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| summary_id | PK | Identifier | Yes | Yes |
| route_id | FK → ROUTE | Route summarised | Yes | No |
| summary_date | | Date summarised | Yes | No |
| period_type | | PEAK or OFF_PEAK | Yes | No |
| observation_count | | Number of observations included | Yes | No |
| avg_delay_minutes | | Average delay | No | No |
| on_time_percent | | Share of observations on time | No | No |

Unique constraint: (route_id, summary_date, period_type).

## Relationships (crow's-foot, as in erd.png)
| Parent (one) | Child (many) | Cardinality | Optionality |
|---|---|---|---|
| AGENCY | ROUTE | 1 : many | A route must belong to one agency; an agency may operate multiple routes |
| SERVICE_CALENDAR | SCHEDULED_TRIP | 1 : many | A trip must have one service pattern; a pattern may have no trips |
| ROUTE | SCHEDULED_TRIP | 1 : many | A trip must have one route; a route may have no trips |
| SCHEDULED_TRIP | SCHEDULED_STOP_TIME | 1 : many | A trip must have at least one stop time |
| STOP | SCHEDULED_STOP_TIME | 1 : many | Mandatory on the child side |
| SCHEDULED_STOP_TIME | TRIP_OBSERVATION | 1 : many | An observation must refer to one scheduled stop time; a stop time may have none |
| OBSERVER | TRIP_OBSERVATION | 1 : many | An observation may have zero or one observer; an observer may have zero or many observations |
| ROUTE | DELAY_SUMMARY | 1 : many | A summary must belong to one route |
