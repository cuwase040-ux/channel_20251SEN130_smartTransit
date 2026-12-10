OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/routes.txt'
APPEND
INTO TABLE stg_routes
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    route_id,
    agency_id,
    route_short_name,
    route_long_name,
    route_type,
    route_desc
)
