OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/trips.txt'
APPEND
INTO TABLE stg_trips
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    route_id,
    service_id,
    trip_id,
    direction_id,
    shape_id
)
