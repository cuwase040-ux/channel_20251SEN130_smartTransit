OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/stop_times.txt'
APPEND
INTO TABLE stg_stop_times
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    trip_id,
    arrival_time,
    departure_time,
    stop_id,
    stop_sequence
)
