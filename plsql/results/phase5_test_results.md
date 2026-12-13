# Phase V – PL/SQL Test Results

**Project:** Smart Transit Monitor  
**Student:** Uwase Channel  
**Student ID:** 20251SEN130  
**Database:** Oracle 21c – ORCLPDB  
**Schema:** TRANSIT_USER

## 1. Compilation Verification

| Object | Count | Result |
|---|---:|---|
| Procedures | 4 | VALID |
| Functions | 4 | VALID |
| Package | 1 | VALID |
| Package body | 1 | VALID |

No compilation errors were reported in `USER_ERRORS`.

## 2. Procedure Tests

| Procedure | Test performed | Actual result |
|---|---|---|
| PR_REGISTER_OBSERVER | Register valid observer | PASS |
| PR_REGISTER_OBSERVER | Blank and duplicate observer codes | Expected application errors |
| PR_RECORD_OBSERVATION | Record valid observation | PASS |
| PR_RECORD_OBSERVATION | Invalid passenger count, type, status, schedule ID, and MISSED timestamp | Expected application errors |
| PR_CALCULATE_OBSERVATION_DELAY | Calculate observation 21 delay | PASS – 5 minutes |
| PR_ARCHIVE_OBSERVATION | Archive observation | PASS |

## 3. Function Tests

| Function | Test performed | Actual result |
|---|---|---|
| FN_GET_OBSERVATION_DELAY | Retrieve observation 21 delay | 5 minutes |
| FN_GET_ROUTE_AVG_DELAY | Retrieve route 108 average delay | 5 minutes when active; 0 when archived |
| FN_GET_ROUTE_OBSERVATION_COUNT | Count observations for routes 108 and 208 | 1 and 0 |
| FN_VALIDATE_OBSERVER_CODE | Validate OBS001 and UNKNOWN001 | 1 and 0 |

## 4. Package Tests

All four public package functions were executed successfully:
- GET_OBSERVATION_DELAY
- GET_ROUTE_AVG_DELAY
- GET_ROUTE_OBSERVATION_COUNT
- VALIDATE_OBSERVER_CODE

The package specification and body compiled successfully. The package body also contains a private route-validation helper.

## 5. Exception Handling

A predefined `NO_DATA_FOUND` exception was tested using a nonexistent observation ID. It was caught and translated into application error `ORA-20041`.

User-defined application errors were also tested using invalid inputs to the procedures and functions.

## 6. Analytical Query Tests

The four analytical queries were tested using a temporarily active observation for route 108.

| Query | Analysis | Actual result |
|---|---|---|
| 01 | Route delay ranking using RANK | Route 108, average delay 5, rank 1 |
| 02 | Moving average using AVG OVER | Observation 21, moving average 5 |
| 03 | Previous delay using LAG | Observation 21; no previous record available |
| 04 | Reliability quartile using NTILE | Route 108, on-time percentage 0%, quartile 1 |

The observation was restored to its archived status using `ROLLBACK TO` after testing.

## 7. Explicit Cursor and BULK COLLECT

The cursor demonstration executed successfully. It used an explicit cursor and `BULK COLLECT` to retrieve active observations.

The demonstration returned zero active observations because the test observation was archived. This was the expected result at the time of execution.

## 8. Transaction Management

The transaction test demonstrated:
- SAVEPOINT creation.
- Temporary observer insertion.
- Simulated application failure (`ORA-20090`).
- ROLLBACK TO SAVEPOINT.
- Verification that the temporary record was removed.
- COMMIT demonstration and cleanup.

The rollback test passed, and no temporary test records remained.

## 9. Overall Result

The Phase V procedures, functions, package, analytical queries, cursor demonstration, exception handling, and transaction-management examples were executed and verified.

**Note:** This document summarizes the tests performed. Individual test scripts and screenshots provide additional supporting evidence.