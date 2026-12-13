
CREATE OR REPLACE PACKAGE pkg_transit_monitor
AS
    -- Public function: get an observation's delay
    FUNCTION get_observation_delay (
        p_observation_id IN NUMBER
    ) RETURN NUMBER;

    -- Public function: get a route's average delay
    FUNCTION get_route_avg_delay (
        p_route_id IN VARCHAR2
    ) RETURN NUMBER;

    -- Public function: count observations for a route
    FUNCTION get_route_observation_count (
        p_route_id IN VARCHAR2
    ) RETURN NUMBER;

    -- Public function: validate an observer code
    FUNCTION validate_observer_code (
        p_observer_code IN VARCHAR2
    ) RETURN NUMBER;

END pkg_transit_monitor;
/
