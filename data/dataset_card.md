# Dataset Card: Kigali GTFS (Schedule Reference)

## 1. Dataset identification

| Field | Value |
|---|---|
| Name | Kigali GTFS (`Kigali_GTFS.zip`) |
| Source link | https://hub.tumidata.org/dataset/gtfs-kigali |
| Publisher | Digital Transport for Africa initiative (volunteer-generated), hosted on the TUMI Mobility Data Hub |
| Licence | Not specified in the dataset catalogue. Individual dataset redistribution terms have not been independently confirmed. |
| Format | GTFS Static feed, distributed as a ZIP archive containing 11 CSV-based text files |
| File size | 757,188 bytes (approximately 739.4 KiB) |
| Number of files | 11 |
| Total records | 141,466 |
| Date collected | 2026-12-01 |
| Service period covered | 2019-02-25 to 2021-02-25 |
| Time zone | Africa/Kigali is the project's interpretation timezone. The feed's agency_timezone fields are missing. |
| Personal data | The GTFS schedule and reference records contain no identified passenger or driver personal information. Field observers will be represented using anonymous observer codes, not names or phone numbers. |

## 2. Files included in the dataset

The downloaded ZIP archive contains:

1. agency.txt
2. calendar.txt
3. calendar_dates.txt
4. fare_attributes.txt
5. fare_rules.txt
6. frequencies.txt
7. routes.txt
8. shapes.txt
9. stops.txt
10. stop_times.txt
11. trips.txt

## 3. What one record represents

| File | One record represents |
|---|---|
| agency.txt | One transport agency |
| calendar.txt | One service pattern, including operating weekdays and service dates |
| calendar_dates.txt | An exception to a regular service pattern |
| fare_attributes.txt | One fare definition |
| fare_rules.txt | One rule connecting a fare to a route |
| frequencies.txt | One frequency-based service interval |
| routes.txt | One bus route |
| shapes.txt | One geographical point along a route shape |
| stops.txt | One physical bus stop with geographical coordinates |
| stop_times.txt | One scheduled visit of a trip to a stop |
| trips.txt | One scheduled trip operating on a route |

## 4. Service coverage

The calendar file contains two service patterns:

- Service ID 0: Monday to Friday.
- Service ID 1: Saturday and Sunday.

Both service patterns cover 25 February 2019 to 25 February 2021.

The feed therefore represents historical scheduled public transport information, not a current timetable.

## 5. Second source: Field observations

Field observations will be collected on three selected Kigali bus routes.

The file `observation_template.csv` provides the structure for recording actual departure and arrival information.

No field observations have been collected yet.

When collection begins:
- Store the original observation export in `data/raw/`.
- Record the observation collection dates.
- Record the number of observations.
- Use anonymous observer codes.
- Preserve the original collected data.

These observations will later be compared with scheduled GTFS times to calculate delays and service reliability.

## 6. Data quality assessment

The full quality assessment is available in:

`data/quality_report.md`

Summary of findings:

| Quality measurement | Result |
|---|---:|
| Total records | 141,466 |
| Exact duplicate rows | 0 |
| Duplicate primary keys | 0 |
| Broken foreign-key references | 0 |
| Stops outside Rwanda's bounding box | 0 |
| Invalid scheduled time formats | 0 |
| Agency missing values | 3 missing agency URLs and 3 missing time zones |
| Routes with missing descriptions | 2 |
| Stop-name spelling variations | 66 |
| Stop names associated with multiple stop IDs | 139 |

The quality assessment identifies issues but does not modify the original dataset.

## 7. Known limitations

1. **Historical schedule:** The feed covers 2019–2021 and should not be treated as a current bus timetable.
2. **No actual performance records:** The GTFS feed contains scheduled times only. Actual arrival and departure times must come from field observations.
3. **Missing agency information:** All three agency records have missing agency URLs and time zones.
4. **Stop-name inconsistencies:** Some stops have spelling variations or identical names associated with different stop IDs.
5. **Geographical scope:** The dataset is intended for Kigali public transport analysis.
6. **Licence uncertainty:** The individual dataset's redistribution terms must be confirmed before redistributing the original dataset.

## 8. Data preservation and usage

- The original ZIP file is preserved in `data/raw/Kigali_GTFS.zip`.
- The original source data will not be modified.
- Data transformations and corrections will be documented during implementation.
- The dataset will provide reference information for routes, stops, trips and schedules.
- Field observations will provide actual performance information.

The two sources will be combined to support public transport delay monitoring and reliability analysis in the Smart Transit Monitor system.
