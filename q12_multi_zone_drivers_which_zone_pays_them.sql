-- Question 12 — Multi-zone drivers: which zone pays them best?
-- Q12a: Multi-zone drivers -- average payout per trip, by zone
-- (the multi-zone driver list is computed once, in a CTE, then
--  joined -- not repeated as a dependent subquery per row)
WITH multi_zone_drivers AS (
    SELECT driver_id
    FROM   trip_headers
    WHERE  trip_status = 'COMPLETED'
    GROUP BY driver_id
    HAVING COUNT(DISTINCT zone_id) > 1
)
SELECT  h.zone_id,
        z.zone_name,
        z.city,
        COUNT(DISTINCT h.driver_id)               AS multi_zone_drivers,
        COUNT(*)                                  AS trips,
        ROUND(AVG(f.driver_payout_zar), 2)        AS avg_payout_per_trip
FROM    trip_headers h
JOIN    trip_fare_breakdown f ON f.trip_id = h.trip_id
JOIN    pricing_surge_zones z ON z.zone_id = h.zone_id
JOIN    multi_zone_drivers m  ON m.driver_id = h.driver_id
WHERE   h.trip_status = 'COMPLETED'
GROUP BY h.zone_id, z.zone_name, z.city
ORDER BY avg_payout_per_trip DESC;


-- Q12b: Single best-paying zone for multi-zone drivers
WITH multi_zone_drivers AS (
    SELECT driver_id
    FROM   trip_headers
    WHERE  trip_status = 'COMPLETED'
    GROUP BY driver_id
    HAVING COUNT(DISTINCT zone_id) > 1
)
SELECT  h.zone_id,
        ROUND(AVG(f.driver_payout_zar), 2) AS avg_payout_per_trip
FROM    trip_headers h
JOIN    trip_fare_breakdown f ON f.trip_id = h.trip_id
JOIN    multi_zone_drivers m  ON m.driver_id = h.driver_id
WHERE   h.trip_status = 'COMPLETED'
GROUP BY h.zone_id
ORDER BY avg_payout_per_trip DESC
LIMIT 1;
