# Generated samples (real rows from your raw file)

## UNF: one nested record (one trip with its repeating list of stops)

```json
{
  "trip_id": "24626201",
  "headsign": "",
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

## 1NF: repeating group removed, one row per (trip_id, stop_sequence)

| trip_id | stop_sequence | route_id | route_short_name | route_long_name | service_id | direction_id | stop_id | stop_name | stop_lat | stop_lon | arrival_time | departure_time |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 24626201 | 1 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626187 | campkigali | -1.94346 | 30.05725 | 19:59:46 | 19:59:46 |
| 24626201 | 2 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626202 | chuk | -1.941428 | 30.058161 | 20:03:01 | 20:03:01 |
| 24626201 | 3 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626203 | Unknown | -1.943847 | 30.061545 | 20:05:51 | 20:05:51 |
| 24626201 | 4 | 101 | 101 | KBS - Zone I - 101 | 0 | 0 | 24626204 | city market | -1.944546 | 30.06202 | 20:07:35 | 20:07:35 |

## 2NF: partial dependencies removed

**SCHEDULED_STOP_TIME** (natural key: trip_id + stop_sequence; final design uses scheduled_stop_time_id as the primary key and keeps this pair UNIQUE)

| trip_id | stop_sequence | stop_id | arrival_time | departure_time |
|---|---|---|---|---|
| 24626201 | 1 | 24626187 | 19:59:46 | 19:59:46 |
| 24626201 | 2 | 24626202 | 20:03:01 | 20:03:01 |
| 24626201 | 3 | 24626203 | 20:05:51 | 20:05:51 |
| 24626201 | 4 | 24626204 | 20:07:35 | 20:07:35 |

**SCHEDULED_TRIP** (depends on trip_id only)

| trip_id | route_id | service_id | direction_id |
|---|---|---|---|
| 24626201 | 101 | 0 | 0 |
| 24729990 | 101 | 0 | 0 |
| 22907888 | 101 | 0 | 1 |
| 24727494 | 101 | 0 | 1 |

**STOP** (depends on stop_id only)

| stop_id | stop_name | stop_lat | stop_lon |
|---|---|---|---|
| 24626187 | campkigali | -1.94346 | 30.05725 |
| 24626202 | chuk | -1.941428 | 30.058161 |
| 24626203 | Unknown | -1.943847 | 30.061545 |
| 24626204 | city market | -1.944546 | 30.06202 |

## 3NF: transitive dependencies removed

**ROUTE** (route names depend on route_id, not on trip_id)

| route_id | agency_id | route_short_name | route_long_name | route_type | route_desc |
|---|---|---|---|---|---|
| 101 | 1 | 101 | KBS - Zone I - 101 | 3 | Remera Taxi Park-Sonatubes-Rwandex-CBD |
| 102 | 1 | 102 | KBS - Zone I - 102 | 3 | Kabuga-Mulindi-Remera-Sonatubes-Rwandex Nyabugogo Taxi Park |
| 103 | 1 | 103 | KBS - Zone I - 103 | 3 | Rubilizi-Kabeza-Remera-Sonatubes-Rwandex-CBD |
| 104 | 1 | 104 | KBS - Zone I - 104 | 3 | Kibaya-Kanombe MH-Airport-Remera-Sonatubes-Rwandex-CBD |

**SERVICE_CALENDAR** (day pattern and dates depend on service_id, not on trip_id)

| service_id | monday | tuesday | wednesday | thursday | friday | saturday | sunday | start_date | end_date |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 20190225 | 20210225 |
| 1 | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 20190225 | 20210225 |
