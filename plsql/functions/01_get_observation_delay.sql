
CREATE OR REPLACE FUNCTION fn_get_observation_delay (
    p_observation_id IN trip_observation.observation_id%TYPE
)
RETURN NUMBER
AS
    v_delay_minutes trip_observation.delay_minutes%TYPE;
BEGIN
    SELECT delay_minutes
    INTO v_delay_minutes
    FROM trip_observation
    WHERE observation_id = p_observation_id;

    IF v_delay_minutes IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20040,
            'Delay has not yet been calculated for this observation.'
        );
    END IF;

    RETURN v_delay_minutes;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'Observation ID does not exist.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20042,
                'Could not retrieve observation delay: ' || SQLERRM
            );
        END IF;
END fn_get_observation_delay;
/
