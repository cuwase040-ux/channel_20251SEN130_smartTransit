SET SERVEROUTPUT ON;

DECLARE
    v_observer_id OBSERVER.OBSERVER_ID%TYPE;
    v_observer_code OBSERVER.OBSERVER_CODE%TYPE;
BEGIN
    v_observer_code := 'TEST_' ||
        TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    PR_REGISTER_OBSERVER(
        p_observer_code => v_observer_code,
        p_observer_id   => v_observer_id
    );

    DBMS_OUTPUT.PUT_LINE('TEST: Register Observer');
    DBMS_OUTPUT.PUT_LINE('Observer Code: ' || v_observer_code);
    DBMS_OUTPUT.PUT_LINE('Generated Observer ID: ' || v_observer_id);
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