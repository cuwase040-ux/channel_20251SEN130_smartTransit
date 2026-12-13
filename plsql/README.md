# Phase V — PL/SQL Development

## Project Information

- **Student Name:** Uwase Channel
- **Student ID:** 20251SEN130
- **Group:** I
- **Course:** INSY 8311 – Database Development with PL/SQL
- **Project Name:** Smart Transit Monitor: Public Transport Reliability and Delay Monitoring System
- **Database:** Oracle 21c Enterprise Edition
- **PDB:** ORCLPDB
- **Schema/User:** TRANSIT_USER

---

## 1. Business Problems Solved by Procedures and Functions

The Smart Transit Monitor system addresses the problem of unreliable public transport schedules and delays experienced by passengers in Kigali.

The system compares scheduled bus arrival and departure times with actual observations recorded by observers. PL/SQL procedures and functions implement important business operations directly in the Oracle database.

### Procedures implemented

Four procedures were developed:

1. **PR_REGISTER_OBSERVER:** Registers a new observer and returns the generated observer ID.
2. **PR_RECORD_OBSERVATION:** Records an actual bus arrival or departure observation, including passenger estimates and punctuality information.
3. **PR_CALCULATE_OBSERVATION_DELAY:** Calculates the difference between scheduled and actual transit times and updates the observation's delay.
4. **PR_ARCHIVE_OBSERVATION:** Changes an observation's record status to archived using an IN OUT parameter.

### Functions implemented

Four standalone functions were developed:

1. **FN_GET_OBSERVATION_DELAY:** Retrieves the delay associated with an observation.
2. **FN_GET_ROUTE_AVG_DELAY:** Calculates the average delay for active observations belonging to a route.
3. **FN_GET_ROUTE_OBSERVATION_COUNT:** Returns the total number of observations associated with a route.
4. **FN_VALIDATE_OBSERVER_CODE:** Checks whether an observer code exists.

These operations belong in the database because Oracle manages the transit information and can enforce business rules consistently. Keeping important calculations and validations in PL/SQL also reduces duplicated logic in applications accessing the database.

---

## 2. Handling Changes in Column Data Types and Sizes

To make PL/SQL code easier to maintain when database columns change, Oracle attributes such as `%TYPE` and `%ROWTYPE` can be used.

- `%TYPE` allows a variable or parameter to inherit the data type of an existing database column.
- `%ROWTYPE` allows a record to inherit the structure of a database table or cursor.

For example:

```sql
v_route_id ROUTE.ROUTE_ID%TYPE;
```

This avoids manually declaring a data type for a variable that stores a route identifier.

The cursor demonstration also uses `%ROWTYPE` to define a collection based on the cursor's returned records.

These attributes reduce hardcoding and help maintain consistency between PL/SQL declarations and database structures.

One important database design decision was storing scheduled arrival and departure times as `VARCHAR2(10)`. GTFS schedule values can contain hours greater than 23, so a conventional time representation may not adequately preserve every scheduled value.

---

## 3. Values That Might Change in the Future

Some values in the Smart Transit Monitor system may change, including:

- Delay thresholds used to classify bus delays.
- Route reliability thresholds.
- Time validation rules.
- Observation processing limits.

These values should not be scattered throughout the code. Where appropriate, parameters, constants and configuration tables can be used to make future changes easier.

For example, procedures accept parameters for observation details and record status rather than requiring users to modify the procedure whenever the input changes.

This approach improves maintainability and reduces unnecessary modifications to multiple database objects.

---

## 4. Oracle Errors and Exception Handling

Errors may occur when users provide invalid information, reference records that do not exist, or attempt operations that violate database constraints.

Oracle provides predefined exceptions, including:

- `NO_DATA_FOUND`
- `TOO_MANY_ROWS`
- `DUP_VAL_ON_INDEX`
- `ZERO_DIVIDE`

User-defined application errors were also implemented using `RAISE_APPLICATION_ERROR` to communicate business-rule violations.

Examples include:

- `ORA-20001`: Invalid observer code.
- `ORA-20002`: Duplicate observer code.
- `ORA-20010`: Scheduled stop time does not exist.
- `ORA-20013`: Invalid passenger count.
- `ORA-20020`: Observation does not exist.
- `ORA-20030`: Observation cannot be found for archiving.
- `ORA-20040`: Observation delay is unavailable.
- `ORA-20050`: Route does not exist.

Each procedure and function includes exception handling to handle expected errors and unexpected failures appropriately.

Meaningful error messages help users understand why an operation could not be completed.

---

## 5. COMMIT Placement and Transaction Management

Transaction control is generally managed by the calling program or test script rather than automatically inside individual procedures.

This allows multiple related operations to succeed or fail as one logical transaction.

The following transaction commands were demonstrated:

- **COMMIT:** Permanently saves successful changes.
- **ROLLBACK:** Undoes uncommitted changes.
- **SAVEPOINT:** Marks a point in a transaction to which changes can be partially rolled back.

A rollback test was implemented to demonstrate that a simulated failure after a temporary insert does not leave unwanted data in the database.

The test verified that the temporary observer record was removed after rollback.

A separate analytics test also used a savepoint to temporarily activate an archived observation. After testing the analytical queries, `ROLLBACK TO phase5_analytics_test` restored the original archived status.

The final verification confirmed that observation 21 retained its five-minute delay and its original `ARCHIVED` status.

---

## 6. Meaning of Window-Function Results

Analytical window functions help examine transit reliability and delay patterns without combining all observations into a single result.

Four analytical queries were implemented.

### 6.1 Route Delay Ranking — RANK()

The first query calculates average delay per route and ranks routes according to their average delay.

This helps management identify routes experiencing the highest delays and determine where improvements may be needed.

### 6.2 Moving Average Delay — AVG() OVER

The second query calculates a moving or running average delay for observations belonging to each route.

This helps identify changes in delay patterns over time.

### 6.3 Previous Delay Comparison — LAG()

The third query uses `LAG()` to retrieve the previous observation's delay for the same route.

It also calculates the difference between the current delay and the previous delay. This helps determine whether service reliability is improving or deteriorating.

### 6.4 Route Reliability Ranking — NTILE(4)

The fourth query calculates the on-time percentage for each route and uses `NTILE(4)` to divide the ranked routes into four reliability groups, or quartiles.

This helps compare route performance and identify routes requiring attention.

The analytical queries were tested using observation data from route 108. The test observation produced a five-minute delay, and the queries returned the expected results.

The analytical queries use active observations for performance calculations.

---

## 7. Proving That Database Objects Compile Successfully

Compilation status was verified using Oracle data dictionary views.

The following views were used:

- `USER_OBJECTS` to check database object names, types and compilation status.
- `USER_ERRORS` to identify compilation errors.

The procedures, standalone functions, package specification and package body were checked to ensure they compiled successfully.

The package specification and body were both verified as `VALID`.

The procedures and functions were also executed using normal, invalid and edge-case tests.

The cursor and bulk collection demonstration was executed successfully.

Screenshots of the SQL*Plus execution results and the active PDB should be included as evidence in the submission.

---

## 8. Naming Conventions

Consistent naming conventions were used throughout the PL/SQL implementation.

| Database Object | Naming Convention | Example |
|---|---|---|
| Procedures | `PR_` | `PR_RECORD_OBSERVATION` |
| Functions | `FN_` | `FN_GET_OBSERVATION_DELAY` |
| Packages | `PKG_` | `PKG_TRANSIT_MONITOR` |
| Cursors | `C_` | `C_ACTIVE_OBSERVATIONS` |
| Parameters | `P_` | `P_ROUTE_ID` |
| Variables | `V_` | `V_DELAY_MINUTES` |
| Constants | `C_` | `C_MAX_DELAY` |

Consistent naming makes database code easier to read, understand, debug and maintain.

---

## 9. Explicit Cursor and Bulk Processing

An explicit cursor was implemented in:

`tests/05_cursor_bulk_collect_demo.sql`

The cursor retrieves active transit observations, including their observation IDs, route IDs, delay values and punctuality statuses.

`BULK COLLECT` was used to fetch the cursor records into a PL/SQL collection.

This demonstrates how Oracle can retrieve multiple records in a single operation rather than processing every record individually.

The script executed successfully. At the time of the final test, there were no active observations, so the output was:

```text
TOTAL ACTIVE OBSERVATIONS: 0

PL/SQL procedure successfully completed.
```

The successful execution confirmed that the cursor and bulk collection block completed without errors.

---

## Conclusion

Phase V introduced PL/SQL business logic into the Smart Transit Monitor database.

The implementation includes:

- Four stored procedures.
- Four standalone functions.
- One package with public functions and a private helper procedure.
- Four analytical queries using window functions.
- An explicit cursor and `BULK COLLECT` demonstration.
- Exception handling and custom application errors.
- COMMIT, ROLLBACK and SAVEPOINT transaction demonstrations.
- Testing of normal, invalid and edge-case scenarios.

The database objects were compiled and tested in Oracle 21c under the `TRANSIT_USER` schema in `ORCLPDB`.

The implementation provides a foundation for monitoring public transport delays and analyzing route reliability in Kigali.
