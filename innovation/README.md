# Smart Transit Monitor – Oracle APEX Innovation

## 1. Overview

Smart Transit Monitor is an Oracle database-backed application designed to support public transport schedule monitoring and route reliability analysis in Kigali, Rwanda.

The application provides an interface for viewing transit routes, stops, scheduled trips, trip observations, and delay information.

It uses Oracle APEX connected to the project's Oracle database schema.

## 2. Main Features

- **Routes:** Displays available public transport routes.
- **Stops:** Displays transit stops.
- **Scheduled Trips:** Displays scheduled trips.
- **Trip Observations:** Displays recorded transit observations.
- **Delay Summary:** Provides access to the delay summary report.
- **Route Schedule Report:** Displays scheduled arrival and departure information for routes and stops.
- **Scheduled Stops by Route:** A bar chart showing the number of scheduled stops for each route.

## 3. Technology Used

- Oracle Database 21c
- Oracle APEX 24.2
- Oracle REST Data Services (ORDS) 26.3
- SQL and PL/SQL
- HTML-based Oracle APEX interface

## 4. Database Connection

The application uses the existing Oracle database schema:

`TRANSIT_USER`

The APEX workspace is:

`SMART_TRANSIT_MONITOR`

The application retrieves information directly from database tables and views, including:

- ROUTE
- STOP
- SCHEDULED_TRIP
- TRIP_OBSERVATION
- DELAY_SUMMARY
- VW_ROUTE_SCHEDULE_REPORT

## 5. How to Run the Application

1. Ensure Oracle Database is running.
2. Open PowerShell.
3. Start ORDS using:

   `& "C:\Apps\Apps\ords-latest\bin\ords.exe" --config "C:\Apps\Apps\ords-config" serve`

4. Keep the PowerShell window open.
5. Open a browser and visit:

   `http://localhost:8081/ords/`

6. Sign in to the Oracle APEX workspace.
7. Open App Builder.
8. Select Smart Transit Monitor.
9. Run the application.

## 6. Demonstration

The innovation demonstrates a live connection to the Oracle database through interactive reports and a chart.

The application displays real GTFS schedule information and database records.

The delay summary currently has no generated summary records. The application preserves this actual database state rather than displaying fabricated information.

## 7. Screenshots

Application screenshots are stored in:

`innovation/screenshots/`

They demonstrate the application home page, reports, route schedule information, and scheduled stops chart.

## 8. Conclusion

The Smart Transit Monitor innovation provides a working Oracle APEX interface for accessing and exploring public transport database information.

It demonstrates how Oracle Database, SQL, PL/SQL, and Oracle APEX can work together to support transit monitoring and reporting.