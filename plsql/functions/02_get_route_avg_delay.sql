
CREATE OR REPLACE FUNCTION fn_get_route_avg_delay (
    p_route_id IN route.route_id%TYPE
)
RETURN NUMBER
AS
    v_avg_delay NUMBER;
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

    SELECT AVG(obs.delay_minutes)
    INTO v_avg_delay
    FROM trip_observation obs
    JOIN scheduled_stop_time sst
        ON obs.scheduled_stop_time_id = sst.scheduled_stop_time_id
    JOIN scheduled_trip st
        ON sst.trip_id = st.trip_id
    WHERE st.route_id = p_route_id
      AND obs.record_status = 'ACTIVE'
      AND obs.delay_minutes IS NOT NULL;

    RETURN ROUND(NVL(v_avg_delay, 0), 2);

EXCEPTION
    WHEN ex_route_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20050,
            'Route ID does not exist.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20051,
                'Could not calculate average route delay: ' || SQLERRM
            );
        END IF;
END fn_get_route_avg_delay;
/
