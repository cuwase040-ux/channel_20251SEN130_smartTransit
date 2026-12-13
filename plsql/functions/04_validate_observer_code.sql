CREATE OR REPLACE FUNCTION fn_validate_observer_code (
    p_observer_code IN VARCHAR2
)
RETURN NUMBER
IS
    v_count NUMBER;
BEGIN
    IF p_observer_code IS NULL
       OR TRIM(p_observer_code) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20070,
            'Observer code cannot be empty.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM observer
    WHERE UPPER(observer_code) = UPPER(TRIM(p_observer_code));

    IF v_count > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20071,
                'Error validating observer code: ' || SQLERRM
            );
        END IF;
END;
/