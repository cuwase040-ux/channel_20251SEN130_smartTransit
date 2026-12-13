
CREATE OR REPLACE FUNCTION fn_get_route_observation_count (
    p_route_id IN route.route_id%TYPE
)
RETURN NUMBER
AS
    v_observation_count NUMBER;
    v_route_exists NUMBER;

    ex_route_not_found EXCEPTION;
BEGIN
    SELECT COUNT(*)
    INTO v_route_exists
    FROM route
    WHERE route_id = p_route_id;

    IF v_route_exists = 0 THEN
        RAISE ex_route_not_found;
    END IF;

    SELECT COUNT(*)
    INTO v_observation_count
    FROM trip_observation obs
    JOIN scheduled_stop_time sst
        ON obs.scheduled_stop_time_id = sst.scheduled_stop_time_id
    JOIN scheduled_trip st
        ON sst.trip_id = st.trip_id
    WHERE st.route_id = p_route_id;

    RETURN v_observation_count;

EXCEPTION
    WHEN ex_route_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20060,
            'Route ID does not exist.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20061,
                'Could not count route observations: ' || SQLERRM
            );
        END IF;
END fn_get_route_observation_count;
/
