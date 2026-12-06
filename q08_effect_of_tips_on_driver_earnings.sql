-- Question 8 — Effect of tips on driver earnings
-- Q8a: Compare average payout for trips WITH a tip vs trips with NO tip
SELECT 
    CASE 
        WHEN f.tip_zar > 0 THEN 'Tipped'
        ELSE 'No tip'
    END AS tip_group,
    COUNT(*) AS number_of_trips,
    ROUND(AVG(f.driver_payout_zar), 2) AS avg_payout_zar,
    ROUND(AVG(f.tip_zar), 2) AS avg_tip_zar
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY tip_group;

-- Q8b: Total tips earned, by ride category
SELECT 
    h.ride_category,
    COUNT(*) AS number_of_trips,
    ROUND(SUM(f.tip_zar), 2) AS total_tips_zar,
    ROUND(AVG(f.tip_zar), 2) AS avg_tip_zar
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY h.ride_category
ORDER BY total_tips_zar DESC;

-- Q8c: What percentage of a driver's total earnings comes from tips?
SELECT 
    h.driver_id,
    ROUND(SUM(f.driver_payout_zar), 2) AS total_earnings_zar,
    ROUND(SUM(f.tip_zar), 2) AS total_tips_zar,
    ROUND(100.0 * SUM(f.tip_zar) / SUM(f.driver_payout_zar), 2) AS tip_percentage
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY h.driver_id
ORDER BY tip_percentage DESC;
