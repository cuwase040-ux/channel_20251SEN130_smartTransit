
-- =========================================================
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase: V - PL/SQL Development
-- Object: PR_REGISTER_OBSERVER
-- Description: Registers an observer and returns their ID.
-- =========================================================

CREATE OR REPLACE PROCEDURE pr_register_observer (
    p_observer_code IN observer.observer_code%TYPE,
    p_observer_id   OUT observer.observer_id%TYPE
)
AS
    ex_invalid_code EXCEPTION;
BEGIN
    -- Validate the observer code
    IF p_observer_code IS NULL
       OR TRIM(p_observer_code) IS NULL THEN
        RAISE ex_invalid_code;
    END IF;

    -- Register observer; Oracle generates OBSERVER_ID
    INSERT INTO observer (observer_code)
    VALUES (TRIM(p_observer_code))
    RETURNING observer_id INTO p_observer_id;

    DBMS_OUTPUT.PUT_LINE(
        'Observer registered successfully. ID: ' || p_observer_id
    );

EXCEPTION
    WHEN ex_invalid_code THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Observer code cannot be empty.'
        );

    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'This observer code is already registered.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Observer registration failed: ' || SQLERRM
        );
END pr_register_observer;
/
