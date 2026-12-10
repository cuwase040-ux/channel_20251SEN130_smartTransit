
/*
    Student Name: Uwase Channel
    Student ID: 20251SEN130
    Group: I
    Project: Smart Transit Monitor
    Course: INSY 8311 - Database Development with PL/SQL
    Instructor: Eric Maniraguha

    Script: 09_cascade_tests.sql
    Purpose: Test ON DELETE SET NULL,
             ON DELETE CASCADE and NO ACTION.
*/

SET DEFINE OFF;
SET SQLBLANKLINES ON;
SET SERVEROUTPUT ON;

PROMPT =====================================================
PROMPT PHASE IV - REFERENTIAL ACTION TESTS
PROMPT =====================================================

SAVEPOINT cascade_test_start;

DECLARE
    v_observer_id       OBSERVER.OBSERVER_ID%TYPE;
    v_observation_id    TRIP_OBSERVATION.OBSERVATION_ID%TYPE;
    v_stop_time_id      SCHEDULED_STOP_TIME.SCHEDULED_STOP_TIME_ID%TYPE;
    v_test_route_id     ROUTE.ROUTE_ID%TYPE;
    v_agency_id         AGENCY.AGENCY_ID%TYPE;
    v_summary_id        DELAY_SUMMARY.SUMMARY_ID%TYPE;
    v_count             NUMBER;
BEGIN

    ---------------------------------------------------------
    -- TEST 1: ON DELETE SET NULL
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 1: ON DELETE SET NULL');

    -- Find a valid scheduled stop time.
    SELECT scheduled_stop_time_id
    INTO v_stop_time_id
    FROM scheduled_stop_time
    WHERE trip_id = '24626201'
      AND stop_sequence = 1;

    -- Create a temporary observer.
    INSERT INTO observer (observer_code)
    VALUES ('TEST_SET_NULL_2026')
    RETURNING observer_id INTO v_observer_id;

    -- Create a temporary observation linked to that observer.
    INSERT INTO trip_observation
        (scheduled_stop_time_id,
         observer_id,
         observation_date,
         observation_type,
         record_status)
    VALUES
        (v_stop_time_id,
         v_observer_id,
         TRUNC(SYSDATE),
         'DEPARTURE',
         'ACTIVE')
    RETURNING observation_id INTO v_observation_id;

    -- Delete the observer.
    DELETE FROM observer
    WHERE observer_id = v_observer_id;

    -- Verify that the observation remains with NULL observer_id.
    SELECT COUNT(*)
    INTO v_count
    FROM trip_observation
    WHERE observation_id = v_observation_id
      AND observer_id IS NULL;

    IF v_count = 1 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASSED: Observation remains and observer_id becomes NULL.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAILED: ON DELETE SET NULL did not behave as expected.'
        );
    END IF;

    ---------------------------------------------------------
    -- TEST 2: ON DELETE CASCADE
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 2: ON DELETE CASCADE');

    -- Get an existing agency for the temporary route.
    SELECT agency_id
    INTO v_agency_id
    FROM agency
    WHERE ROWNUM = 1;

    -- Create a temporary route without scheduled trips.
    INSERT INTO route
        (route_id, agency_id, route_long_name, route_type)
    VALUES
        ('ZZ_TEST_CASCADE', v_agency_id,
         'Cascade Test Route', 3);

    -- Create a delay summary belonging to that route.
    INSERT INTO delay_summary
        (route_id,
         summary_date,
         period_type,
         observation_count)
    VALUES
        ('ZZ_TEST_CASCADE',
         TRUNC(SYSDATE),
         'PEAK',
         0)
    RETURNING summary_id INTO v_summary_id;

    -- Delete the temporary route.
    DELETE FROM route
    WHERE route_id = 'ZZ_TEST_CASCADE';

    -- Verify that its delay summary was deleted automatically.
    SELECT COUNT(*)
    INTO v_count
    FROM delay_summary
    WHERE summary_id = v_summary_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASSED: Deleting the route automatically deleted its delay summary.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAILED: Delay summary still exists after route deletion.'
        );
    END IF;

    ---------------------------------------------------------
    -- TEST 3: NO ACTION
    ---------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 3: NO ACTION');

    BEGIN
        -- Route 101 has dependent scheduled trips.
        DELETE FROM route
        WHERE route_id = '101';

        DBMS_OUTPUT.PUT_LINE(
            'FAILED: Oracle allowed deletion of a route with dependent trips.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASSED: Oracle prevented deletion of a route with dependent trips.'
                );
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || SQLERRM
                );
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('Referential action tests completed.');

END;
/

-------------------------------------------------------------
-- ROLLBACK ALL TEST CHANGES
-------------------------------------------------------------

PROMPT
PROMPT Rolling back referential action test records...

ROLLBACK TO cascade_test_start;

PROMPT
PROMPT Test changes rolled back.
PROMPT Original project data preserved.

-------------------------------------------------------------
-- VERIFY TEMPORARY RECORDS WERE REMOVED
-------------------------------------------------------------

SELECT COUNT(*) AS TEST_OBSERVER_REMAINING
FROM observer
WHERE observer_code = 'TEST_SET_NULL_2026';

SELECT COUNT(*) AS TEST_ROUTE_REMAINING
FROM route
WHERE route_id = 'ZZ_TEST_CASCADE';

PROMPT
PROMPT END OF REFERENTIAL ACTION TEST SCRIPT.
PROMPT =====================================================
