# Data quality report (counts only, nothing fixed)

Files found: agency, calendar, calendar_dates, fare_attributes, fare_rules, frequencies, routes, shapes, stop_times, stops, trips

**Total records across all files: 141466**

## 1. Size and completeness per file

| File | Records | Columns | Exact duplicate rows | Missing values (column: count) |
|---|---|---|---|---|
| agency | 3 | 4 | 0 | agency_url: 3, agency_timezone: 3 |
| calendar | 2 | 10 | 0 | none |
| calendar_dates | 0 | 3 | 0 | none |
| fare_attributes | 49 | 6 | 0 | none |
| fare_rules | 62 | 2 | 0 | none |
| frequencies | 220 | 4 | 0 | none |
| routes | 55 | 6 | 0 | route_desc: 2 |
| shapes | 135640 | 4 | 0 | none |
| stop_times | 2608 | 5 | 0 | none |
| stops | 2607 | 4 | 0 | none |
| trips | 220 | 5 | 0 | none |

## 2. Duplicate primary keys

- routes (route_id): 0 duplicate key value(s)
- stops (stop_id): 0 duplicate key value(s)
- trips (trip_id): 0 duplicate key value(s)
- stop_times (trip_id, stop_sequence): 0 duplicate key value(s)
- calendar (service_id): 0 duplicate key value(s)
- agency (agency_id): 0 duplicate key value(s)

## 3. Values stored as text that should be numbers / dates / times

- stops.stop_lat: 0 non-numeric value(s)
- stops.stop_lon: 0 non-numeric value(s)
- stop_times.stop_sequence: 0 non-numeric value(s)
- trips.direction_id: 0 non-numeric value(s)
- routes.route_type: 0 non-numeric value(s)
- stops with coordinates outside Rwanda's bounding box: 0
- stop_times.arrival_time: 0 badly formatted, 0 at or after 24:00:00 (GTFS allows this; Oracle DATE will not)
- stop_times.departure_time: 0 badly formatted, 0 at or after 24:00:00 (GTFS allows this; Oracle DATE will not)
- stop_times rows where arrival is after departure: 0
- calendar.start_date: 0 value(s) not in YYYYMMDD form (all 2 are stored as text and need conversion to DATE)
- calendar.end_date: 0 value(s) not in YYYYMMDD form (all 2 are stored as text and need conversion to DATE)

## 4. Inconsistent spellings of the same value

- stops.stop_name: 66 name(s) with more than one spelling (case/space only), 0 value(s) with leading/trailing spaces
- stops.stop_name: 139 stop name(s) used by more than one stop_id
- routes.route_long_name: 0 name(s) with more than one spelling (case/space only), 0 value(s) with leading/trailing spaces
- routes.route_short_name: 0 name(s) with more than one spelling (case/space only), 0 value(s) with leading/trailing spaces

## 5. Broken references (orphans)

- trips.route_id not found in routes.route_id: 0
- stop_times.trip_id not found in trips.trip_id: 0
- stop_times.stop_id not found in stops.stop_id: 0
- trips.service_id not found in calendar/calendar_dates: 0
- stops never used in stop_times: 0
- routes with no trips: 0

## 6. Observed-performance data

- The GTFS feed holds scheduled times only: 0 observed/actual times. Actual times come from your own field collection (observation_template.csv).
