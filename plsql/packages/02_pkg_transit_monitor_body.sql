
CREATE OR REPLACE PACKAGE BODY pkg_transit_monitor
AS

    -- PRIVATE procedure: check whether a route exists
    PROCEDURE check_route_exists (
        p_route_id IN VARCHAR2
    )
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM route
        WHERE route_id = p_route_id;

        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20080,
                'Route does not exist.'
            );
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20099 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20081,
                    'Error checking route: ' || SQLERRM
                );
            END IF;
    END check_route_exists;


    -- PUBLIC function: get observation delay
    FUNCTION get_observation_delay (
        p_observation_id IN NUMBER
    ) RETURN NUMBER
    IS
    BEGIN
        RETURN fn_get_observation_delay(p_observation_id);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END get_observation_delay;


    -- PUBLIC function: get route average delay
    FUNCTION get_route_avg_delay (
        p_route_id IN VARCHAR2
    ) RETURN NUMBER
    IS
    BEGIN
        check_route_exists(p_route_id);

        RETURN fn_get_route_avg_delay(p_route_id);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END get_route_avg_delay;


    -- PUBLIC function: get route observation count
    FUNCTION get_route_observation_count (
        p_route_id IN VARCHAR2
    ) RETURN NUMBER
    IS
    BEGIN
        check_route_exists(p_route_id);

        RETURN fn_get_route_observation_count(p_route_id);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END get_route_observation_count;


    -- PUBLIC function: validate observer code
    FUNCTION validate_observer_code (
        p_observer_code IN VARCHAR2
    ) RETURN NUMBER
    IS
    BEGIN
        RETURN fn_validate_observer_code(p_observer_code);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END validate_observer_code;

END pkg_transit_monitor;
/
