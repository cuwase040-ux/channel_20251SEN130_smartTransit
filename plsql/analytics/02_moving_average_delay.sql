
-- Business Question:
-- How does the average delay change over time?

SELECT
    obs.observation_id,
    st.route_id,
    obs.observation_date,
    obs.delay_minutes,

    ROUND(
        AVG(obs.delay_minutes) OVER (
            PARTITION BY st.route_id
            ORDER BY obs.observation_date,
                     obs.observation_id
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ), 2
    ) AS moving_average_delay

FROM trip_observation obs
JOIN scheduled_stop_time sst
    ON obs.scheduled_stop_time_id =
       sst.scheduled_stop_time_id
JOIN scheduled_trip st
    ON sst.trip_id = st.trip_id

WHERE obs.delay_minutes IS NOT NULL
  AND obs.record_status = 'ACTIVE'

ORDER BY st.route_id, obs.observation_date;
