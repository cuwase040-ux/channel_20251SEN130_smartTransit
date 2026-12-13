
-- Business Question:
-- Which routes experience the highest average delays?

SELECT
    route_id,
    average_delay_minutes,
    RANK() OVER (
        ORDER BY average_delay_minutes DESC
    ) AS delay_rank
FROM (
    SELECT
        st.route_id,
        ROUND(AVG(obs.delay_minutes), 2)
            AS average_delay_minutes
    FROM trip_observation obs
    JOIN scheduled_stop_time sst
        ON obs.scheduled_stop_time_id =
           sst.scheduled_stop_time_id
    JOIN scheduled_trip st
        ON sst.trip_id = st.trip_id
    WHERE obs.record_status = 'ACTIVE'
      AND obs.delay_minutes IS NOT NULL
    GROUP BY st.route_id
)
ORDER BY delay_rank;
