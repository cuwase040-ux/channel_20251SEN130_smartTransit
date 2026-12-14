
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase VI: TRIP_OBSERVATION compound trigger

CREATE OR REPLACE TRIGGER TRG_OBSERVATION_COMPOUND
FOR INSERT OR UPDATE OR DELETE ON TRIP_OBSERVATION
COMPOUND TRIGGER

    V_OPERATION VARCHAR2(10);

    BEFORE STATEMENT IS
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
                'TRIP_OBSERVATION',
                V_OPERATION,
                'DENIED',
                'DML blocked: weekday or public holiday'
            );

            RAISE_APPLICATION_ERROR(
                -20062,
                'DML denied on TRIP_OBSERVATION: operations are not allowed on weekdays or public holidays.'
            );
        ELSE
            PR_LOG_DML_ATTEMPT(
                USER,
                'TRIP_OBSERVATION',
                V_OPERATION,
                'ALLOWED',
                'DML permitted: ordinary weekend'
            );
        END IF;
    END BEFORE STATEMENT;

END TRG_OBSERVATION_COMPOUND;
/
SHOW ERRORS;
