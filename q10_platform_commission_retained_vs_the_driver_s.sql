-- Question 10 — Platform commission retained vs. the driver’s final payout
-- Q10a: Nominal commission rate per platform vs the rate actually
-- retained once tips and tolls (which the platform does not take a cut
-- of) are taken into account
SELECT 
    sd.platform_affiliation,
    ROUND(AVG(sd.platform_commission_pct) * 100, 1) AS nominal_commission_pct,
    COUNT(*) AS number_of_trips,
    ROUND(SUM(tf.platform_commission_zar) / SUM(tf.total_fare_zar) * 100, 2) AS effective_commission_pct,
    ROUND(AVG(tf.platform_commission_zar), 2) AS avg_commission_zar,
    ROUND(AVG(tf.driver_payout_zar), 2) AS avg_driver_payout_zar
FROM trip_headers th
JOIN trip_fare_breakdown tf ON tf.trip_id = th.trip_id
JOIN sa_drivers sd ON sd.driver_id = th.driver_id
WHERE th.trip_status = 'COMPLETED'
GROUP BY sd.platform_affiliation
ORDER BY nominal_commission_pct;

-- Q10b: Effective commission rate by ride category (does the platform
-- treat every ride category the same way?)
SELECT 
    th.ride_category,
    sd.platform_affiliation,
    ROUND(SUM(tf.platform_commission_zar) / SUM(tf.total_fare_zar) * 100, 2) AS effective_commission_pct
FROM trip_headers th
JOIN trip_fare_breakdown tf ON tf.trip_id = th.trip_id
JOIN sa_drivers sd ON sd.driver_id = th.driver_id
WHERE th.trip_status = 'COMPLETED'
GROUP BY th.ride_category, sd.platform_affiliation
ORDER BY th.ride_category, sd.platform_affiliation;
