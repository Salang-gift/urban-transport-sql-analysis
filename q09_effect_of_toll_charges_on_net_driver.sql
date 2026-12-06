-- Question 9 — Effect of toll charges on net driver payout
-- Q9a: Trips with a toll charge vs trips without
SELECT 
    CASE WHEN f.tolls_zar > 0 THEN 'Toll trip' ELSE 'No toll' END AS toll_group,
    COUNT(*) AS number_of_trips,
    ROUND(AVG(f.driver_payout_zar), 2) AS avg_payout_zar,
    ROUND(AVG(f.tolls_zar), 2) AS avg_toll_zar
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY toll_group;

-- Q9b: Does the platform take its commission out of the toll amount too?
-- (compares the commission rate against the fare with tolls/tips removed,
--  and against the raw total fare, for toll trips only)
SELECT 
    ROUND(AVG(f.platform_commission_zar / (f.total_fare_zar - f.tip_zar - f.tolls_zar)) * 100, 2)
        AS commission_pct_excl_tip_and_toll,
    ROUND(AVG(f.platform_commission_zar / f.total_fare_zar) * 100, 2)
        AS commission_pct_of_full_fare
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE h.trip_status = 'COMPLETED' AND f.tolls_zar > 0;

-- Q9c: Which pricing zones actually have toll trips?
SELECT 
    z.zone_name,
    z.city,
    COUNT(*) AS number_of_trips,
    SUM(CASE WHEN f.tolls_zar > 0 THEN 1 ELSE 0 END) AS toll_trips,
    ROUND(100.0 * SUM(CASE WHEN f.tolls_zar > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS toll_trip_pct
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
JOIN pricing_surge_zones z ON z.zone_id = h.zone_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY z.zone_name, z.city
ORDER BY toll_trip_pct DESC;
