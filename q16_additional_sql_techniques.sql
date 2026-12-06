-- Additional SQL techniques
START TRANSACTION;

SAVEPOINT start_update;

UPDATE pricing_surge_zones
SET base_fare_zar = base_fare_zar * 1.05
WHERE zone_id = 'ZONE_CPT_AIRPORT';

-- verify the change before committing
SELECT zone_id, zone_name, base_fare_zar FROM pricing_surge_zones WHERE zone_id = 'ZONE_CPT_AIRPORT';

-- if the update looked wrong, we could instead run:
-- ROLLBACK TO SAVEPOINT start_update;

COMMIT;

SELECT *
FROM (
    SELECT 
        sd.driver_id, sd.first_name, sd.platform_affiliation,
        ROUND(AVG(tf.driver_payout_zar), 2) AS driver_avg_earnings,
        CASE 
            WHEN AVG(tf.driver_payout_zar) > 500 THEN 'High Earner'
            WHEN AVG(tf.driver_payout_zar) BETWEEN 300 AND 500 THEN 'Medium Earner'
            ELSE 'Low Earner'
        END AS earner_category
    FROM sa_drivers sd
    INNER JOIN trip_headers th ON sd.driver_id = th.driver_id
    INNER JOIN trip_fare_breakdown tf ON th.trip_id = tf.trip_id
    WHERE th.trip_status = 'COMPLETED'
    GROUP BY sd.driver_id, sd.first_name, sd.platform_affiliation
    HAVING AVG(tf.driver_payout_zar) > (
        SELECT AVG(driver_payout_zar) FROM trip_fare_breakdown
    )
    ORDER BY driver_avg_earnings DESC
) ranked_drivers
LIMIT 20;

SELECT driver_id,
       earnings,
       RANK() OVER (ORDER BY earnings DESC) AS ranking
FROM
(
    SELECT h.driver_id,
           SUM(f.driver_payout_zar) AS earnings
    FROM trip_headers h
    JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
    WHERE h.trip_status = 'COMPLETED'
    GROUP BY h.driver_id
) AS DriverTotals;

SELECT driver_id,
       trip_date,
       driver_payout_zar,
       SUM(driver_payout_zar)
       OVER (
            PARTITION BY driver_id
            ORDER BY trip_date, driver_id
            ROWS UNBOUNDED PRECEDING
       ) AS running_total
FROM
(
    SELECT h.driver_id,
           h.request_timestamp AS trip_date,
           f.driver_payout_zar
    FROM trip_headers h
    JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
    WHERE h.trip_status = 'COMPLETED'
) AS DriverTrips;
