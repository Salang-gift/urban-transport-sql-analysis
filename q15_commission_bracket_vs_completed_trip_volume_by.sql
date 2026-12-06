-- Question 15 — Commission bracket vs. completed-trip volume, by city
WITH driver_commission_bracket AS (
    SELECT driver_id, operating_city,
           CASE
               WHEN platform_commission_pct <= 0.21 THEN '20-21%'
               WHEN platform_commission_pct <= 0.23 THEN '21-23%'
               ELSE '23-25%'
           END AS commission_bracket
    FROM sa_drivers
)
SELECT
    dcb.operating_city,
    dcb.commission_bracket,
    COUNT(DISTINCT dcb.driver_id)                          AS num_drivers,
    COUNT(th.trip_id)                                       AS completed_trips,
    ROUND(COUNT(th.trip_id) / COUNT(DISTINCT dcb.driver_id), 1) AS avg_trips_per_driver
FROM driver_commission_bracket dcb
JOIN trip_headers th ON th.driver_id = dcb.driver_id AND th.trip_status = 'COMPLETED'
GROUP BY dcb.operating_city, dcb.commission_bracket
HAVING COUNT(DISTINCT dcb.driver_id) > 0
ORDER BY dcb.operating_city,
         CASE dcb.commission_bracket WHEN '20-21%' THEN 1 WHEN '21-23%' THEN 2 ELSE 3 END;
