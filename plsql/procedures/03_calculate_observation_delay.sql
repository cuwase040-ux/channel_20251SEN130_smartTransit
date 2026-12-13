
CREATE OR REPLACE PROCEDURE pr_calculate_observation_delay (
    p_observation_id IN trip_observation.observation_id%TYPE
)
AS
    v_observation_type trip_observation.observation_type%TYPE;
    v_actual_datetime  trip_observation.actual_datetime%TYPE;
    v_scheduled_time   VARCHAR2(10);
    v_hours            NUMBER;
    v_minutes          NUMBER;
    v_seconds          NUMBER;
    v_scheduled_seconds NUMBER;
    v_actual_seconds   NUMBER;
    v_delay_minutes    NUMBER;
    v_observation_exists NUMBER;

    ex_observation_not_found EXCEPTION;
    ex_actual_time_missing   EXCEPTION;
BEGIN
    SELECT COUNT(*)
    INTO v_observation_exists
    FROM trip_observation
    WHERE observation_id = p_observation_id;

    IF v_observation_exists = 0 THEN
        RAISE ex_observation_not_found;
    END IF;

    SELECT observation_type, actual_datetime
    INTO v_observation_type, v_actual_datetime
    FROM trip_observation
    WHERE observation_id = p_observation_id;

    IF v_actual_datetime IS NULL THEN
        RAISE ex_actual_time_missing;
    END IF;

    SELECT
        CASE
            WHEN v_observation_type = 'ARRIVAL'
            THEN arrival_time
            ELSE departure_time
        END
    INTO v_scheduled_time
    FROM scheduled_stop_time
    WHERE scheduled_stop_time_id = (
        SELECT scheduled_stop_time_id
        FROM trip_observation
        WHERE observation_id = p_observation_id
    );

    v_hours := TO_NUMBER(SUBSTR(v_scheduled_time, 1, 2));
    v_minutes := TO_NUMBER(SUBSTR(v_scheduled_time, 4, 2));
    v_seconds := TO_NUMBER(SUBSTR(v_scheduled_time, 7, 2));

    v_scheduled_seconds :=
        (v_hours * 3600) + (v_minutes * 60) + v_seconds;

    v_actual_seconds :=
        (EXTRACT(HOUR FROM v_actual_datetime) * 3600)
        + (EXTRACT(MINUTE FROM v_actual_datetime) * 60)
        + EXTRACT(SECOND FROM v_actual_datetime);

    v_delay_minutes :=
        ROUND((v_actual_seconds - v_scheduled_seconds) / 60, 2);

    UPDATE trip_observation
    SET delay_minutes = v_delay_minutes
    WHERE observation_id = p_observation_id;

    DBMS_OUTPUT.PUT_LINE(
        'Observation delay calculated: ' || v_delay_minutes || ' minutes.'
    );

EXCEPTION
    WHEN ex_observation_not_found THEN
        RAISE_APPLICATION_ERROR(-20020, 'Observation ID does not exist.');

    WHEN ex_actual_time_missing THEN
        RAISE_APPLICATION_ERROR(-20021, 'Actual datetime is required to calculate delay.');

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20022,
                'Delay calculation failed: ' || SQLERRM
            );
        END IF;
END pr_calculate_observation_delay;
/
