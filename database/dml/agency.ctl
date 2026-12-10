OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/agency.txt'
APPEND
INTO TABLE stg_agency
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    agency_id       CHAR(100),
    agency_name     CHAR(200),
    agency_url      CHAR(500),
    agency_timezone CHAR(100)
)
