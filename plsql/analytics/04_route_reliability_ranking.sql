
-- Business Question:
-- Which routes have the highest on-time percentage?

SELECT
    route_id,
    total_observations,
    on_time_observations,
    on_time_percentage,

    NTILE(4) OVER (
        ORDER BY on_time_percentage DESC
    ) AS reliability_quartile

FROM (
    SELECT
        st.route_id,

        COUNT(*) AS total_observations,

        SUM(
            CASE
                WHEN obs.punctuality_status = 'ON_TIME'
                THEN 1
                ELSE 0
            END
        ) AS on_time_observations,

        ROUND(
            100 * SUM(
                CASE
                    WHEN obs.punctuality_status = 'ON_TIME'
                    THEN 1
                    ELSE 0
                END
            ) / COUNT(*), 2
        ) AS on_time_percentage

    FROM trip_observation obs
    JOIN scheduled_stop_time sst
        ON obs.scheduled_stop_time_id =
           sst.scheduled_stop_time_id
    JOIN scheduled_trip st
        ON sst.trip_id = st.trip_id

    WHERE obs.record_status = 'ACTIVE'
      AND obs.punctuality_status IS NOT NULL

    GROUP BY st.route_id
)
ORDER BY reliability_quartile, route_id;
