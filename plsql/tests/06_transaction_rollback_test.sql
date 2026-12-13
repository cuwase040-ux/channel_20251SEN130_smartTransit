
SET SERVEROUTPUT ON;

DECLARE
    v_observer_id NUMBER;
    v_count       NUMBER;
BEGIN
    -- Start by creating a checkpoint
    SAVEPOINT before_transaction_test;

    -- Insert a temporary observer
    INSERT INTO observer (observer_code)
    VALUES ('ROLLBACK_TEST');

    DBMS_OUTPUT.PUT_LINE(
        'Temporary observer inserted.'
    );

    -- Confirm that the record exists
    SELECT COUNT(*)
    INTO v_count
    FROM observer
    WHERE observer_code = 'ROLLBACK_TEST';

    DBMS_OUTPUT.PUT_LINE(
        'Records before rollback: ' || v_count
    );

    -- Simulate a failure after the insert
    RAISE_APPLICATION_ERROR(
        -20090,
        'Simulated failure for rollback testing.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Error encountered: ' || SQLERRM
        );

        -- Undo the partial insert
        ROLLBACK TO before_transaction_test;

        DBMS_OUTPUT.PUT_LINE(
            'Transaction rolled back to savepoint.'
        );

        -- Verify the record no longer exists
        SELECT COUNT(*)
        INTO v_count
        FROM observer
        WHERE observer_code = 'ROLLBACK_TEST';

        DBMS_OUTPUT.PUT_LINE(
            'Records after rollback: ' || v_count
        );
END;
/

-- Verify transaction result
SELECT COUNT(*) AS remaining_test_records
FROM observer
WHERE observer_code = 'ROLLBACK_TEST';
