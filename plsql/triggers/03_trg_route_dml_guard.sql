
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase VI: ROUTE statement-level DML restriction trigger

CREATE OR REPLACE TRIGGER TRG_ROUTE_DML_GUARD
BEFORE INSERT OR UPDATE OR DELETE ON ROUTE
DECLARE
    V_OPERATION VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        V_OPERATION := 'INSERT';
    ELSIF UPDATING THEN
        V_OPERATION := 'UPDATE';
    ELSE
        V_OPERATION := 'DELETE';
    END IF;

    IF FN_IS_RESTRICTED_DAY(TRUNC(SYSDATE)) = 1 THEN
        PR_LOG_DML_ATTEMPT(
            USER,
            'ROUTE',
            V_OPERATION,
            'DENIED',
            'DML blocked: weekday or public holiday'
        );

        RAISE_APPLICATION_ERROR(
            -20061,
            'DML denied on ROUTE: operations are not allowed on weekdays or public holidays.'
        );
    ELSE
        PR_LOG_DML_ATTEMPT(
            USER,
            'ROUTE',
            V_OPERATION,
            'ALLOWED',
            'DML permitted: ordinary weekend'
        );
    END IF;
END;
/
SHOW ERRORS;
