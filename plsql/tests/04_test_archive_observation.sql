SET SERVEROUTPUT ON;

DECLARE
    v_observation_id TRIP_OBSERVATION.OBSERVATION_ID%TYPE := 21;
    v_record_status  TRIP_OBSERVATION.RECORD_STATUS%TYPE := 'ARCHIVED';
    v_final_status   TRIP_OBSERVATION.RECORD_STATUS%TYPE;
BEGIN
    SAVEPOINT before_archive_test;

    UPDATE trip_observation
    SET record_status = 'ACTIVE'
    WHERE observation_id = v_observation_id;

    PR_ARCHIVE_OBSERVATION(
        p_observation_id => v_observation_id,
        p_record_status  => v_record_status
    );

    SELECT record_status
    INTO v_final_status
    FROM trip_observation
    WHERE observation_id = v_observation_id;

    IF v_final_status = 'ARCHIVED' THEN
        DBMS_OUTPUT.PUT_LINE('TEST: Archive Observation');
        DBMS_OUTPUT.PUT_LINE('Observation ID: ' || v_observation_id);
        DBMS_OUTPUT.PUT_LINE('Final Status: ' || v_final_status);
        DBMS_OUTPUT.PUT_LINE('RESULT: PASS');
    ELSE
        RAISE_APPLICATION_ERROR(-20095, 'Archive test failed.');
    END IF;

    ROLLBACK TO before_archive_test;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('RESULT: FAIL');
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
        RAISE;
END;
/