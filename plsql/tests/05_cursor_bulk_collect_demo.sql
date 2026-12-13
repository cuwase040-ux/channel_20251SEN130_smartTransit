
SET SERVEROUTPUT ON;

DECLARE
    -- Explicit cursor
    CURSOR c_active_observations IS
        SELECT
            obs.observation_id,
            st.route_id,
            obs.delay_minutes,
            obs.punctuality_status
        FROM trip_observation obs
        JOIN scheduled_stop_time sst
            ON obs.scheduled_stop_time_id =
               sst.scheduled_stop_time_id
        JOIN scheduled_trip st
            ON sst.trip_id = st.trip_id
        WHERE obs.record_status = 'ACTIVE'
        ORDER BY obs.observation_id;

    -- Collection to hold retrieved records
    TYPE t_observation_table IS TABLE OF
        c_active_observations%ROWTYPE;

    v_observations t_observation_table;

BEGIN
    OPEN c_active_observations;

    FETCH c_active_observations
    BULK COLLECT INTO v_observations;

    CLOSE c_active_observations;

    DBMS_OUTPUT.PUT_LINE(
        'TOTAL ACTIVE OBSERVATIONS: ' ||
        v_observations.COUNT
    );

    FOR i IN 1 .. v_observations.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Observation ID: ' ||
            v_observations(i).observation_id ||
            ' | Route: ' ||
            v_observations(i).route_id ||
            ' | Delay: ' ||
            NVL(TO_CHAR(v_observations(i).delay_minutes), 'N/A') ||
            ' | Status: ' ||
            NVL(v_observations(i).punctuality_status, 'N/A')
        );
    END LOOP;

EXCEPTION
    WHEN OTHERS THEN
        IF c_active_observations%ISOPEN THEN
            CLOSE c_active_observations;
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'ERROR: ' || SQLERRM
        );
        RAISE;
END;
/
