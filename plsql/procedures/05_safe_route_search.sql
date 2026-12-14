-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase VI: SQL Injection Protection

CREATE OR REPLACE PROCEDURE PR_SAFE_ROUTE_SEARCH (
    P_ROUTE_NAME IN VARCHAR2
)
IS
BEGIN
    FOR R IN (
        SELECT ROUTE_ID, ROUTE_SHORT_NAME, ROUTE_LONG_NAME
        FROM ROUTE
        WHERE ROUTE_SHORT_NAME = P_ROUTE_NAME
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE(
            R.ROUTE_ID || ' - ' || R.ROUTE_SHORT_NAME ||
            ' - ' || R.ROUTE_LONG_NAME
        );
    END LOOP;
END;
/
SHOW ERRORS;