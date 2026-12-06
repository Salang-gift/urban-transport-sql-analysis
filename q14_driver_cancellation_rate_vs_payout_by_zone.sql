-- Question 14 — Driver cancellation rate vs. payout, by zone volume
WITH driver_cancel_rate AS (
    SELECT driver_id,
           ROUND(SUM(CASE WHEN trip_status = 'CANCELLED_BY_DRIVER' THEN 1 ELSE 0 END)
                 / COUNT(*), 4) AS cancel_rate,
           COUNT(*) AS total_assigned_trips
    FROM trip_headers
    GROUP BY driver_id
),
zone_volume AS (
    SELECT zone_id, COUNT(*) AS completed_trips,
           NTILE(3) OVER (ORDER BY COUNT(*)) AS volume_tertile
    FROM trip_headers
    WHERE trip_status = 'COMPLETED'
    GROUP BY zone_id
),
driver_primary_zone AS (
    -- the zone each driver completed the most trips in, used to classify them
    -- into a volume tertile for the comparison
    SELECT driver_id, zone_id,
           RANK() OVER (PARTITION BY driver_id ORDER BY COUNT(*) DESC) AS zone_rank
    FROM trip_headers
    WHERE trip_status = 'COMPLETED'
    GROUP BY driver_id, zone_id
)
SELECT
    CASE zv.volume_tertile WHEN 1 THEN 'Low-volume zone'
                            WHEN 2 THEN 'Medium-volume zone'
                            ELSE 'High-volume zone' END AS zone_density_tier,
    ROUND(AVG(dcr.cancel_rate), 4)          AS avg_driver_cancel_rate,
    ROUND(AVG(fb_avg.avg_payout), 2)        AS avg_driver_payout
FROM driver_primary_zone dpz
JOIN zone_volume zv            ON zv.zone_id = dpz.zone_id
JOIN driver_cancel_rate dcr    ON dcr.driver_id = dpz.driver_id
JOIN (
    SELECT th.driver_id, AVG(fb.driver_payout_zar) AS avg_payout
    FROM trip_headers th
    JOIN trip_fare_breakdown fb ON fb.trip_id = th.trip_id
    WHERE th.trip_status = 'COMPLETED'
    GROUP BY th.driver_id
) fb_avg ON fb_avg.driver_id = dpz.driver_id
WHERE dpz.zone_rank = 1
GROUP BY zv.volume_tertile
ORDER BY zv.volume_tertile;
