OPTIONS (SKIP=1)

LOAD DATA
INFILE 'data/raw/gtfs_extracted/calendar.txt'
APPEND
INTO TABLE stg_calendar
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    service_id,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    sunday,
    start_date,
    end_date
)
