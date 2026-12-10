OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/stops.txt'
APPEND
INTO TABLE stg_stops
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    stop_id,
    stop_name,
    stop_lat,
    stop_lon
)
