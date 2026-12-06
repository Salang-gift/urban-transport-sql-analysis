-- Question 2 — Platform and ride-category differences in driver earnings, by city
SELECT 
    pz.city,
    sd.platform_affiliation,
    th.ride_category,
    COUNT(th.trip_id) AS completed_trips,
    ROUND(AVG(tf.driver_payout_zar), 2) AS avg_driver_earnings_zar,
    RANK() OVER (
        PARTITION BY pz.city, th.ride_category 
        ORDER BY AVG(tf.driver_payout_zar) DESC
    ) AS earnings_rank
FROM trip_headers th
INNER JOIN trip_fare_breakdown tf 
    ON th.trip_id = tf.trip_id
INNER JOIN sa_drivers sd 
    ON th.driver_id = sd.driver_id
INNER JOIN pricing_surge_zones pz 
    ON th.zone_id = pz.zone_id
WHERE th.trip_status = 'COMPLETED'
GROUP BY 
    pz.city, 
    sd.platform_affiliation, 
    th.ride_category
HAVING COUNT(th.trip_id) >= 5 
ORDER BY 
    pz.city ASC, 
    th.ride_category ASC, 
    avg_driver_earnings_zar DESC;
