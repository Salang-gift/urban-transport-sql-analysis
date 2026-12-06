-- Question 7 — Which South African city pays drivers the most?
SELECT 
    z.city,
    COUNT(*) AS number_of_trips,
    ROUND(AVG(f.driver_payout_zar), 2) AS avg_payout_zar
FROM trip_headers h
JOIN trip_fare_breakdown f ON f.trip_id = h.trip_id
JOIN pricing_surge_zones z ON z.zone_id = h.zone_id
WHERE h.trip_status = 'COMPLETED'
GROUP BY z.city
ORDER BY avg_payout_zar DESC;
