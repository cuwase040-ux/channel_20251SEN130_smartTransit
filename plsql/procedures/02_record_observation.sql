
-- =========================================================
-- Student: Uwase Channel
-- Student ID: 20251SEN130
-- Group: I
-- Project: Smart Transit Monitor
-- Phase: V - PL/SQL Development
-- Object: PR_RECORD_OBSERVATION
-- Description: Records an actual transit observation.
-- =========================================================

CREATE OR REPLACE PROCEDURE pr_record_observation (
    p_scheduled_stop_time_id IN trip_observation.scheduled_stop_time_id%TYPE,
    p_observer_id            IN trip_observation.observer_id%TYPE,
    p_observation_type       IN trip_observation.observation_type%TYPE,
    p_actual_datetime        IN trip_observation.actual_datetime%TYPE,
    p_passenger_count        IN trip_observation.passenger_count_estimate%TYPE,
    p_punctuality_status     IN trip_observation.punctuality_status%TYPE,
    p_observer_note          IN trip_observation.observer_note%TYPE,
    p_observation_id         OUT trip_observation.observation_id%TYPE
)
AS
    ex_invalid_type EXCEPTION;
    ex_invalid_status EXCEPTION;
    ex_invalid_passengers EXCEPTION;
    ex_missed_time EXCEPTION;

    v_record_exists NUMBER;
BEGIN
    -- Validate observation type
    IF p_observation_type NOT IN ('ARRIVAL', 'DEPARTURE')
       OR p_observation_type IS NULL THEN
        RAISE ex_invalid_type;
    END IF;

    -- Validate punctuality status
    IF p_punctuality_status IS NOT NULL
       AND p_punctuality_status NOT IN
           ('EARLY', 'ON_TIME', 'DELAYED', 'MISSED') THEN
        RAISE ex_invalid_status;
    END IF;

    -- Validate passenger count
    IF p_passenger_count IS NOT NULL
       AND p_passenger_count < 0 THEN
        RAISE ex_invalid_passengers;
    END IF;

    -- MISSED observations must not have an actual time
    IF p_punctuality_status = 'MISSED'
       AND p_actual_datetime IS NOT NULL THEN
        RAISE ex_missed_time;
    END IF;

    -- Confirm that the scheduled stop time exists
    SELECT COUNT(*)
    INTO v_record_exists
    FROM scheduled_stop_time
    WHERE scheduled_stop_time_id = p_scheduled_stop_time_id;

    IF v_record_exists = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20010,
            'Scheduled stop-time ID does not exist.'
        );
    END IF;

    -- Insert observation
    INSERT INTO trip_observation (
        scheduled_stop_time_id,
        observer_id,
        observation_date,
        observation_type,
        actual_datetime,
        passenger_count_estimate,
        punctuality_status,
        record_status,
        observer_note
    )
    VALUES (
        p_scheduled_stop_time_id,
        p_observer_id,
        SYSDATE,
        p_observation_type,
        p_actual_datetime,
        p_passenger_count,
        p_punctuality_status,
        'ACTIVE',
        p_observer_note
    )
    RETURNING observation_id INTO p_observation_id;

    DBMS_OUTPUT.PUT_LINE(
        'Observation recorded successfully. ID: '
        || p_observation_id
    );

EXCEPTION
    WHEN ex_invalid_type THEN
        RAISE_APPLICATION_ERROR(-20011,
            'Observation type must be ARRIVAL or DEPARTURE.');

    WHEN ex_invalid_status THEN
        RAISE_APPLICATION_ERROR(-20012,
            'Invalid punctuality status.');

    WHEN ex_invalid_passengers THEN
        RAISE_APPLICATION_ERROR(-20013,
            'Passenger count cannot be negative.');

    WHEN ex_missed_time THEN
        RAISE_APPLICATION_ERROR(-20014,
            'MISSED observations must have NULL actual time.');

    WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20099 AND -20000 THEN
        RAISE;
    ELSE
        RAISE_APPLICATION_ERROR(
            -20015,
            'Observation recording failed: ' || SQLERRM
        );
    END IF;
END pr_record_observation;
/
