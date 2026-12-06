-- Question 13 — Dominant ride category vs. average payout per trip
WITH driver_category_counts AS (
    SELECT driver_id, ride_category, COUNT(*) AS trips_in_category,
           RANK() OVER (PARTITION BY driver_id ORDER BY COUNT(*) DESC) AS category_rank
    FROM trip_headers
    WHERE trip_status = 'COMPLETED'
    GROUP BY driver_id, ride_category
),
driver_dominant_category AS (
    SELECT driver_id, ride_category AS dominant_category
    FROM driver_category_counts
    WHERE category_rank = 1
)
SELECT
    d.dominant_category,
    COUNT(DISTINCT d.driver_id)             AS num_drivers,
    ROUND(AVG(fb.driver_payout_zar), 2)     AS avg_payout_per_trip,
    ROUND(SUM(fb.driver_payout_zar), 2)     AS total_payout_zar
FROM driver_dominant_category d
JOIN trip_headers th   ON th.driver_id = d.driver_id AND th.trip_status = 'COMPLETED'
JOIN trip_fare_breakdown fb ON fb.trip_id = th.trip_id
GROUP BY d.dominant_category
ORDER BY avg_payout_per_trip DESC;
