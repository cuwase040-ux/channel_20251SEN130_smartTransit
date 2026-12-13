
CREATE OR REPLACE PROCEDURE pr_archive_observation (
    p_observation_id IN trip_observation.observation_id%TYPE,
    p_record_status  IN OUT trip_observation.record_status%TYPE
)
AS
    v_current_status trip_observation.record_status%TYPE;

    ex_observation_not_found EXCEPTION;
    ex_already_archived EXCEPTION;
    ex_invalid_status EXCEPTION;
BEGIN
    SELECT record_status
    INTO v_current_status
    FROM trip_observation
    WHERE observation_id = p_observation_id;

    IF p_record_status IS NULL
       OR p_record_status <> 'ARCHIVED' THEN
        RAISE ex_invalid_status;
    END IF;

    IF v_current_status = 'ARCHIVED' THEN
        RAISE ex_already_archived;
    END IF;

    UPDATE trip_observation
    SET record_status = 'ARCHIVED'
    WHERE observation_id = p_observation_id;

    p_record_status := 'ARCHIVED';

    DBMS_OUTPUT.PUT_LINE(
        'Observation ' || p_observation_id || ' archived successfully.'
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20030,
            'Observation ID does not exist.'
        );

    WHEN ex_already_archived THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'This observation is already archived.'
        );

    WHEN ex_invalid_status THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'The IN OUT status parameter must contain ARCHIVED.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20033,
                'Observation archiving failed: ' || SQLERRM
            );
        END IF;
END pr_archive_observation;
/
