# Normalization: UNF â†’ 1NF â†’ 2NF â†’ 3NF

Source: Kigali GTFS (`data/raw/Kigali_GTFS.zip`). Real rows come from `scripts/gtfs_tools.py samples`, which writes them to `docs/design/generated_samples.md`.
Replace every **PASTE** line below with 3â€“5 real rows from that file. Do not invent rows.

## Step 0: Entities identified (Task 3)

| Source of the entity | Becomes |
|---|---|
| Agency records in agency.txt | AGENCY |
| Route records in routes.txt | ROUTE |
| Stop records in stops.txt | STOP |
| Service patterns in calendar.txt | SERVICE_CALENDAR |
| Trip records in trips.txt | SCHEDULED_TRIP |
| Repeating stop-time records in stop_times.txt | SCHEDULED_STOP_TIME |
| Actual departure and arrival observations collected in the field | TRIP_OBSERVATION |
| Anonymous observer information | OBSERVER |
| Calculated route reliability results | DELAY_SUMMARY (derived reporting table) |

The design contains eight core relational tables and one derived reporting table. The source GTFS files provide the agency, route, stop, service, trip and scheduled stop-time information. OBSERVER and TRIP_OBSERVATION will be populated through field data collection.

## UNF: Unnormalised form

One trip is represented as a single record containing route information, service information and a repeating list of stops. The nested `stops` list is a repeating group because one trip can visit multiple stops.

The following is a real example generated from the Kigali GTFS dataset:

```json
{
  "trip_id": "24626201",
  "direction_id": "0",
  "service_id": "0",
  "route": {
    "route_id": "101",
    "route_short_name": "101",
    "route_long_name": "KBS - Zone I - 101",
    "route_type": "3"
  },
  "stops": [
    {
      "stop_sequence": "1",
      "stop_id": "24626187",
      "stop_name": "campkigali",
      "arrival_time": "19:59:46",
      "departure_time": "19:59:46"
    },
    {
      "stop_sequence": "2",
      "stop_id": "24626202",
      "stop_name": "chuk",
      "arrival_time": "20:03:01",
      "departure_time": "20:03:01"
    },
    {
      "stop_sequence": "3",
      "stop_id": "24626203",
      "stop_name": "Unknown",
      "arrival_time": "20:05:51",
      "departure_time": "20:05:51"
    }
  ]
}
```

**Dependency removed in the next stage:** The repeating group of stops is removed by creating one row for each scheduled stop visit.

## 1NF: First normal form
The repeating `stops` list from the UNF record is expanded so that each scheduled stop becomes a separate row. All values are atomic.

| trip_id | stop_sequence | route_id | route_short_name | route_long_name | service_id | direction_id | stop_id | stop_name | stop_lat | stop_lon | arrival_time | departure_time |
|---|---:|---|---|---|---|---|---|---|---:|---:|---|---|
| 24626201 | 1 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626187 | campkigali | -1.94346 | 30.05725 | 19:59:46 | 19:59:46 |
| 24626201 | 2 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626202 | chuk | -1.941428 | 30.058161 | 20:03:01 | 20:03:01 |
| 24626201 | 3 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626203 | Unknown | -1.943847 | 30.061545 | 20:05:51 | 20:05:51 |
| 24626201 | 4 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626204 | city market | -1.944546 | 30.06202 | 20:07:35 | 20:07:35 |

**Dependency removed:** The repeating stops list is removed by creating one row for each stop visit, identified by the combination of `trip_id` and `stop_sequence`.

**Note:** These are four sample rows from the generated GTFS data. The original source files remain unchanged.

## 2NF: Second normal form
### Table 1: SCHEDULED_TRIP

Each trip has its own route, service and direction information.

| trip_id | route_id | service_id | direction_id |
|---|---|---|---|
| 24626201 | 101 | 0 | 0 |
| 24729990 | 101 | 0 | 0 |
| 22907888 | 101 | 0 | 1 |
| 24727494 | 101 | 0 | 1 |

### Table 2: SCHEDULED_STOP_TIME

Each row represents one stop visit within a scheduled trip.

| trip_id | stop_sequence | stop_id | arrival_time | departure_time |
|---|---:|---|---|---|
| 24626201 | 1 | 24626187 | 19:59:46 | 19:59:46 |
| 24626201 | 2 | 24626202 | 20:03:01 | 20:03:01 |
| 24626201 | 3 | 24626203 | 20:05:51 | 20:05:51 |
| 24626201 | 4 | 24626204 | 20:07:35 | 20:07:35 |

**Dependency removed:** Route, service and direction information depends on `trip_id` alone, so it is moved into SCHEDULED_TRIP. Stop-time information remains associated with the complete key `(trip_id, stop_sequence)`.

**Note:** The four stop-time rows belong to the same trip. The trip table includes four sample trips from the source data.

## 3NF: Remove transitive dependencies
### Table 1: AGENCY

Agency information is stored separately so that agency details do not need to be repeated in route and trip records.

| agency_id | agency_name | agency_url | agency_timezone |
|---|---|---|---|
| 1 | KBS | NULL | NULL |
| 3 | RFTC | NULL | NULL |
| 2 | Royal Express | NULL | NULL |

**Dependency removed:** Agency attributes depend on `agency_id`, so they are stored in AGENCY and referenced by ROUTE through a foreign key.

**Data quality note:** The original `agency.txt` contains three agencies, but their URL and timezone fields are empty. These missing values are represented as NULL in this example.

### Table 2: ROUTE

Route details are stored separately from trips. Each route references the agency that operates it.
| route_id | agency_id | route_short_name | route_long_name | route_type | route_desc |
|---|---|---|---|---|---|
| 101 | 1 | 101 | KBS - Zone I - 101 | 3 | Remera Taxi Park-Sonatubes-Rwandex-CBD |
| 102 | 1 | 102 | KBS - Zone I - 102 | 3 | Kabuga-Mulindi-Remera-Sonatubes-Rwandex Nyabugogo Taxi Park |
| 103 | 1 | 103 | KBS - Zone I - 103 | 3 | Rubilizi-Kabeza-Remera-Sonatubes-Rwandex-CBD |
| 104 | 1 | 104 | KBS - Zone I - 104 | 3 | Kibaya-Kanombe MH-Airport-Remera-Sonatubes-Rwandex-CBD |

**Dependency removed:** Route attributes depend on `route_id`, so they are stored in ROUTE rather than repeated in every trip record. `agency_id` is retained as a foreign key to AGENCY.

**Note:** These are four actual route records selected from the original `routes.txt` file. The dataset contains 55 routes in total.

### Table 3: SERVICE_CALENDAR

Service calendar information is stored separately to describe which days a scheduled service operates and the period during which the service is valid.

| service_id | monday | tuesday | wednesday | thursday | friday | saturday | sunday | start_date | end_date |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| 0 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 20190225 | 20210225 |
| 1 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 20190225 | 20210225 |

**Dependency removed:** Operating-day indicators and date ranges depend on `service_id`, so they are stored in SERVICE_CALENDAR instead of being repeated in every scheduled trip.

**Data type note:** The source dates are stored as text in YYYYMMDD format. They will need conversion to DATE values during Phase IV implementation.

**Note:** The original calendar.txt contains two service records. The values above are taken directly from the source file.

### Table 4: STOP

Stop information is stored separately so that the name and geographical coordinates of a stop are not repeated in every scheduled stop-time record.

| stop_id | stop_name | stop_lat | stop_lon |
|---|---|---:|---:|
| 24626187 | campkigali | -1.94346 | 30.05725 |
| 24626202 | chuk | -1.941428 | 30.058161 |
| 24626203 | Unknown | -1.943847 | 30.061545 |
| 24626204 | city market | -1.944546 | 30.06202 |

**Dependency removed:** Stop names and coordinates depend on `stop_id`, not directly on the scheduled trip and stop sequence. They are therefore stored in STOP, while SCHEDULED_STOP_TIME references STOP using `stop_id`.

**Note:** These four records are taken from the original stops.txt file. The dataset contains 2,607 stop records.

### Table 5: SCHEDULED_TRIP

Each scheduled trip references one route and one service calendar. Trip-specific information is stored here.

| trip_id | route_id | service_id | direction_id |
|---|---|---|---|
| 24626201 | 101 | 0 | 0 |
| 24729990 | 101 | 0 | 0 |
| 22907888 | 101 | 0 | 1 |
| 24727494 | 101 | 0 | 1 |

**Dependencies:** All non-key attributes depend on the primary key `trip_id`. `route_id` and `service_id` are foreign keys referencing ROUTE and SERVICE_CALENDAR.

### Table 6: SCHEDULED_STOP_TIME

Each record represents one scheduled visit to a stop during a trip. It connects SCHEDULED_TRIP with STOP.

| trip_id | stop_sequence | stop_id | arrival_time | departure_time |
|---|---:|---|---|---|
| 24626201 | 1 | 24626187 | 19:59:46 | 19:59:46 |
| 24626201 | 2 | 24626202 | 20:03:01 | 20:03:01 |
| 24626201 | 3 | 24626203 | 20:05:51 | 20:05:51 |
| 24626201 | 4 | 24626204 | 20:07:35 | 20:07:35 |

**Dependencies:** The implementation uses `scheduled_stop_time_id` as the primary key. The combination `(trip_id, stop_sequence)` is a UNIQUE alternate key that identifies each scheduled stop visit. The stop and scheduled times depend on the complete scheduled stop visit. `trip_id` and `stop_id` are foreign keys.

**Design note:** The implementation may use a system-generated `scheduled_stop_time_id` as its primary key, as specified in the data dictionary. The combination `(trip_id, stop_sequence)` must still have a UNIQUE constraint.

### Table 7: OBSERVER

This table stores anonymous identifiers for people collecting public transport observations. Personal names, phone numbers and identification numbers are not stored.

| observer_id | observer_code |
|---|---|
| No real records collected yet | No real records collected yet |

**Dependencies:** The observer's anonymous code depends on `observer_id`. The `observer_id` is the primary key, while `observer_code` must be unique.

**Design decision:** Each field observer receives an anonymous code. The same observer can record multiple observations, and each observation references the observer through `observer_id`.

**Note:** No observer records have been collected yet. Real records will be added when field observation begins.

### Table 8: TRIP_OBSERVATION

This table stores actual departure and arrival observations collected at scheduled bus stops. Each observation is linked to a scheduled stop visit and an anonymous field observer.

| Column | Description |
|---|---|
| observation_id | Unique identifier for the observation (PK) |
| scheduled_stop_time_id | Scheduled stop visit being observed (FK) |
| observer_id | Observer who recorded the information (FK) |
| observation_date | Date of the observation |
| observation_type | DEPARTURE or ARRIVAL |
| actual_time | Actual observed time; NULL if the bus did not come |
| passenger_count_estimate | Approximate passenger count |
| delay_minutes | Calculated difference between actual and scheduled time |
| punctuality_status | Early, on time, late or missed |
| record_status | ACTIVE or ARCHIVED |
| observer_note | Optional observation comment |

**Dependencies:** All observation attributes depend on the primary key `observation_id`. The foreign keys `scheduled_stop_time_id` and `observer_id` reference SCHEDULED_STOP_TIME and OBSERVER respectively.

**Design decision:** Delay and punctuality values are derived from scheduled and actual times using PL/SQL. Records are archived instead of physically deleted.

**Note:** No actual field observations have been collected yet. Real observation records will be added after field data collection begins.

### Table 9: DELAY_SUMMARY

This table stores aggregated public transport reliability results for individual routes and dates. The values are calculated from TRIP_OBSERVATION records and used by the dashboard.

| Column | Description |
|---|---|
| summary_id | Unique identifier for the summary (PK) |
| route_id | Route being summarised (FK) |
| summary_date | Date covered by the summary |
| period_type | PEAK or OFF_PEAK |
| observation_count | Number of observations included |
| avg_delay_minutes | Average delay in minutes |
| on_time_percent | Percentage of observations that were on time |

**Dependencies:** All summary attributes depend on `summary_id`. The foreign key `route_id` references ROUTE.

**Unique constraint:** The combination `(route_id, summary_date, period_type)` must be unique. This prevents duplicate summaries for the same route, date and period.

**Design decision:** DELAY_SUMMARY is a derived reporting table. Its values are calculated from TRIP_OBSERVATION records using PL/SQL procedures and are intended to support dashboard reporting.

**Note:** No summary records have been generated yet because field observations have not been collected.

## Observation data (same steps, using your template)
`observation_template.csv` columns: observation_id, observation_date, route_name, direction, stop_name, observation_type, scheduled_datetime, actual_datetime, passenger_count_estimate, observer_note.
- 2NF/3NF: route_name, direction and stop_name only identify which scheduled stop visit was observed. Store the foreign key `scheduled_stop_time_id` instead of repeating names (transitive dependency removed; names stay in ROUTE and STOP).
- scheduled_datetime is not stored again: it comes from SCHEDULED_STOP_TIME plus the observation date.
- The observer is stored as an anonymous `observer_code` in OBSERVER (no names or phone numbers).
**Add** 3â€“5 real rows here after you collect the first observations.

## Design decisions to confirm (ask your instructor if unsure)
1. **Derived columns:** `delay_minutes` and `punctuality_status` are calculated by PL/SQL from actual vs scheduled time. Strict 3NF would compute them in a view; they are stored for reporting speed, marked "derived" in the dictionary.
2. **DELAY_SUMMARY** is an aggregate (derived) table built by a cursor-based procedure for the dashboard, not a base entity.
3. **Raw format:** GTFS is already a set of related files, so the UNF step is shown on a nested record built from joining them. If your instructor wants one wide CSV, tell them the flattened join is derived and the raw ZIP stays untouched.

---

# Field mapping (Task 5): every raw field â†’ target

Adjust to the columns your file really has (`python scripts/gtfs_tools.py quality` lists them). Conversions here become the Phase IV cleaning checklist.

## routes.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| route_id | ROUTE.route_id | Primary key; preserve identifier |
| agency_id | ROUTE.agency_id | Foreign key to AGENCY.agency_id |
| route_short_name | ROUTE.route_short_name | Preserve route number; trim spaces if needed |
| route_long_name | ROUTE.route_long_name | Trim spaces if needed |
| route_type | ROUTE.route_type | Text â†’ NUMBER |
| route_desc | ROUTE.route_desc | Optional descriptive text; preserve source value |

## agency.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| agency_id | AGENCY.agency_id | Primary key; preserve identifier |
| agency_name | AGENCY.agency_name | Preserve source value |
| agency_url | AGENCY.agency_url | Optional; source values are missing |
| agency_timezone | AGENCY.agency_timezone | Optional; source values are missing |

**Data quality note:** The source contains three agency records. All three have missing agency_url and agency_timezone values.

## stops.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| stop_id | STOP.stop_id | Primary key; preserve identifier |
| stop_name | STOP.stop_name | Preserve source value; investigate case variations during Phase IV |
| stop_lat | STOP.stop_lat | Text â†’ NUMBER; validate coordinate range |
| stop_lon | STOP.stop_lon | Text â†’ NUMBER; validate coordinate range |

## calendar.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| service_id | SERVICE_CALENDAR.service_id | Primary key; preserve identifier |
| monday | SERVICE_CALENDAR.monday | Text 0/1 â†’ NUMBER |
| tuesday | SERVICE_CALENDAR.tuesday | Text 0/1 â†’ NUMBER |
| wednesday | SERVICE_CALENDAR.wednesday | Text 0/1 â†’ NUMBER |
| thursday | SERVICE_CALENDAR.thursday | Text 0/1 â†’ NUMBER |
| friday | SERVICE_CALENDAR.friday | Text 0/1 â†’ NUMBER |
| saturday | SERVICE_CALENDAR.saturday | Text 0/1 â†’ NUMBER |
| sunday | SERVICE_CALENDAR.sunday | Text 0/1 â†’ NUMBER |
| start_date | SERVICE_CALENDAR.start_date | Text YYYYMMDD â†’ DATE |
| end_date | SERVICE_CALENDAR.end_date | Text YYYYMMDD â†’ DATE |

## calendar_dates.txt

This source file contains three columns but zero data records. It represents service-date exceptions in GTFS. No target table is currently included in the logical design. Record this limitation in the dataset card and confirm with the instructor whether exception dates should be supported in a future extension.

## trips.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| trip_id | SCHEDULED_TRIP.trip_id | Primary key; preserve identifier |
| route_id | SCHEDULED_TRIP.route_id | Foreign key to ROUTE.route_id |
| service_id | SCHEDULED_TRIP.service_id | Foreign key to SERVICE_CALENDAR.service_id |
| direction_id | SCHEDULED_TRIP.direction_id | Text â†’ NUMBER; preserve direction value |
| shape_id | Not included in current logical design | References route geometry in shapes.txt; excluded from the current delay-monitoring scope |

## stop_times.txt

| Raw field | Target | Conversion / note |
|---|---|---|
| trip_id | SCHEDULED_STOP_TIME.trip_id | Foreign key to SCHEDULED_TRIP.trip_id |
| arrival_time | SCHEDULED_STOP_TIME.arrival_time | Text HH:MM:SS â†’ time value; preserve hours above 23 if encountered |
| departure_time | SCHEDULED_STOP_TIME.departure_time | Text HH:MM:SS â†’ time value; preserve hours above 23 if encountered |
| stop_id | SCHEDULED_STOP_TIME.stop_id | Foreign key to STOP.stop_id |
| stop_sequence | SCHEDULED_STOP_TIME.stop_sequence | Text â†’ NUMBER; together with trip_id identifies a scheduled stop visit |

**Additional source files:**

| Source file | Target | Conversion / note |
|---|---|---|
| shapes.txt | Not included in current logical design | Contains route geometry points; excluded from current delay-monitoring scope |
| frequencies.txt | Not included in current logical design | Contains trip frequency and headway information; excluded from current scope |
| fare_attributes.txt | Not included in current logical design | Contains fare information; outside current delay-monitoring scope |
| fare_rules.txt | Not included in current logical design | Contains fare-to-route associations; outside current delay-monitoring scope |

**Note:** The dataset also includes `calendar_dates.txt`, which has zero data records, as documented above. The raw ZIP contains 11 GTFS files in total.

## observation_template.csv

| Raw field | Target | Conversion / note |
|---|---|---|
| observation_id | TRIP_OBSERVATION.observation_id | Primary key; uniquely identifies an observation |
| observation_date | TRIP_OBSERVATION.observation_date | Text â†’ DATE |
| route_name | Used to identify the relevant scheduled trip | Lookup using ROUTE and SCHEDULED_TRIP; not stored repeatedly |
| direction | Used to identify the relevant scheduled trip | Match with SCHEDULED_TRIP.direction_id |
| stop_name | Used to identify the relevant scheduled stop | Lookup using STOP; not stored repeatedly |
| observation_type | TRIP_OBSERVATION.observation_type | Standardise to DEPARTURE or ARRIVAL |
| scheduled_datetime | Derived from scheduled date and stop time | Used for delay calculation; not stored again |
| actual_datetime | TRIP_OBSERVATION.actual_time | Text â†’ TIMESTAMP, using Africa/Kigali local time |
| passenger_count_estimate | TRIP_OBSERVATION.passenger_count_estimate | Text â†’ NUMBER; optional |
| observer_note | TRIP_OBSERVATION.observer_note | Optional text |
| (new field to add) observer_code | OBSERVER.observer_code | Anonymous observer identifier; no names or phone numbers |

**Additional database fields:**

- `scheduled_stop_time_id`: Foreign key identifying the scheduled stop visit being observed.
- `observer_id`: Foreign key linking the observation to OBSERVER.
- `delay_minutes`: Calculated from actual and scheduled times.
- `punctuality_status`: Calculated from the delay.
- `record_status`: Used to track the observation record's status.

**Note:** The observation template is intended for future field collection. Do not invent observation records. Add real sample rows after collecting actual observations.
