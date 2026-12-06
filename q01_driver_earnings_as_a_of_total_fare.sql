-- Question 1 — Driver earnings as a % of total fare, by ride category
SELECT 
    th.ride_category,
    COUNT(th.trip_id) AS total_completed_trips,
    ROUND(SUM(tf.total_fare_zar), 2) AS total_fare_zar,
    ROUND(SUM(tf.driver_payout_zar), 2) AS total_driver_payout_zar,
    ROUND(
        (SUM(tf.driver_payout_zar) / NULLIF(SUM(tf.total_fare_zar), 0)) * 100, 
        2
    ) AS driver_earnings_percentage
FROM trip_headers th
INNER JOIN trip_fare_breakdown tf 
    ON th.trip_id = tf.trip_id
WHERE th.trip_status = 'COMPLETED'
GROUP BY th.ride_category
ORDER BY driver_earnings_percentage DESC;
