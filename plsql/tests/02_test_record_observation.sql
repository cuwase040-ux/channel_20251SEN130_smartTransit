SET SERVEROUTPUT ON;

DECLARE
    v_observer_id OBSERVER.OBSERVER_ID%TYPE;
    v_observation_id TRIP_OBSERVATION.OBSERVATION_ID%TYPE;
BEGIN
    SELECT observer_id
    INTO v_observer_id
    FROM observer
    WHERE observer_code = 'OBS001';

    PR_RECORD_OBSERVATION(
        p_scheduled_stop_time_id => 301,
        p_observer_id            => v_observer_id,
        p_observation_type       => 'ARRIVAL',
        p_actual_datetime        => SYSTIMESTAMP,
        p_passenger_count        => 35,
        p_punctuality_status     => 'DELAYED',
        p_observer_note          => 'Phase V test observation',
        p_observation_id         => v_observation_id
    );

    DBMS_OUTPUT.PUT_LINE('TEST: Record Observation');
    DBMS_OUTPUT.PUT_LINE('Observation ID: ' || v_observation_id);
    DBMS_OUTPUT.PUT_LINE('RESULT: PASS');

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('RESULT: FAIL');
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
        RAISE;
END;
/