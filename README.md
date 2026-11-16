# Smart Transit Monitor: Public Transport Reliability and Delay Monitoring System

**Student:** Uwase Channel  
**Student ID:** 20251SEN130  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Instructor:** Eric Maniraguha

## Problem statement
Public transport passengers in Kigali may experience uncertainty when buses depart or arrive later than scheduled. Smart Transit Monitor compares published schedules with recorded observations to identify delay patterns and assess route reliability.

## Objectives
**Main objective:** Develop a database-supported system for monitoring and analyzing bus service reliability on selected Kigali routes.

**Specific objectives**
1. Obtain route, stop, and schedule reference data.
2. Collect actual departure and arrival observations.
3. Calculate delays and on-time performance.
4. Present reliability indicators through an Oracle APEX dashboard.

## Data source
- Kigali GTFS: https://hub.tumidata.org/dataset/gtfs-kigali
- Kigali Bus Services routes: https://kigalibusservices.rw/routes/
- NISR report: https://statistics.gov.rw/sites/default/files/documents/2025-05/EICV7_Thematic%20Report%20Amenities%20and%20Utilities%20%281%29.pdf
- Student-collected observations from three selected Kigali routes.

**Limitation:** The available GTFS feed has historical service dates (2019–2021). It is a schedule reference, not a live feed. Actual delay analysis depends on observations collected by the student. No observations are claimed as already collected.

## Planned innovation
An Oracle APEX interactive dashboard connected to the Oracle database, showing average delay, on-time percentage, route comparisons, peak/off-peak patterns, and filtered observations. PL/SQL will enforce business rules and calculations.

## Planned tables
ROUTE, STOP, ROUTE_STOP, SCHEDULED_TRIP, TRIP_OBSERVATION, DELAY_SUMMARY.

## Planned PL/SQL features
Procedures, functions, cursors, packages, triggers, and exception handling.

## References
- Rezazada, M., Nassir, N., Tanin, E., & Ceder, A. (2024). Bus bunching: A comprehensive review from demand, supply, and decision-making perspectives. Transport Reviews, 44(4), 766–790. https://doi.org/10.1080/01441647.2024.2313969
- Xuan, Y., Argote, J., & Daganzo, C. F. (2011). Dynamic bus holding strategies for schedule reliability: Optimal linear control and performance analysis. Transportation Research Part B: Methodological, 45(10), 1831–1845. https://doi.org/10.1016/j.trb.2011.07.011
- National Institute of Statistics of Rwanda. (2025). EICV7 thematic report: Amenities and utilities. https://statistics.gov.rw/sites/default/files/documents/2025-05/EICV7_Thematic%20Report%20Amenities%20and%20Utilities%20%281%29.pdf
- Kigali Bus Services. (n.d.). Routes. https://kigalibusservices.rw/routes/
- Digital Transport for Africa. (n.d.). Kigali GTFS dataset. TUMI Datahub. https://hub.tumidata.org/dataset/gtfs-kigali
- Oracle. (2026). Visualizing and analyzing data. Oracle APEX Documentation. https://docs.oracle.com/en/database/oracle/apex/26.1/apxdc/visualizing-and-analyzing-data.html