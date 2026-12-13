
-- Business Question:
-- Is a route's delay increasing or decreasing?

SELECT
    observation_id,
    route_id,
    observation_date,
    delay_minutes,

    LAG(delay_minutes) OVER (
        PARTITION BY route_id
        ORDER BY observation_date, observation_id
    ) AS previous_delay,

    delay_minutes -
    LAG(delay_minutes) OVER (
        PARTITION BY route_id
        ORDER BY observation_date, observation_id
    ) AS delay_change

FROM (
    SELECT
        obs.observation_id,
        st.route_id,
        obs.observation_date,
        obs.delay_minutes
    FROM trip_observation obs
    JOIN scheduled_stop_time sst
        ON obs.scheduled_stop_time_id =
           sst.scheduled_stop_time_id
    JOIN scheduled_trip st
        ON sst.trip_id = st.trip_id
    WHERE obs.record_status = 'ACTIVE'
      AND obs.delay_minutes IS NOT NULL
)
ORDER BY route_id, observation_date;
