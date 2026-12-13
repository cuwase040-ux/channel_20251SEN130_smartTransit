SET SERVEROUTPUT ON;

DECLARE
    v_observation_id TRIP_OBSERVATION.OBSERVATION_ID%TYPE;
    v_delay_minutes  TRIP_OBSERVATION.DELAY_MINUTES%TYPE;
BEGIN
    v_observation_id := 21;

    SAVEPOINT before_delay_test;

    PR_CALCULATE_OBSERVATION_DELAY(v_observation_id);

    SELECT delay_minutes
    INTO v_delay_minutes
    FROM trip_observation
    WHERE observation_id = v_observation_id;

    DBMS_OUTPUT.PUT_LINE('TEST: Calculate Observation Delay');
    DBMS_OUTPUT.PUT_LINE('Observation ID: ' || v_observation_id);
    DBMS_OUTPUT.PUT_LINE('Calculated Delay: ' || v_delay_minutes);
    DBMS_OUTPUT.PUT_LINE('RESULT: PASS');

    ROLLBACK TO before_delay_test;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('RESULT: FAIL');
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
        RAISE;
END;
/