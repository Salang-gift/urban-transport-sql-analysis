-- Question 3 — Best hours, days and zones for driver payout
-- =====================================================================
-- Fixed for MySQL 8 (removes all Oracle-only syntax: TO_TIMESTAMP,
-- TRUNC(date,'IW'), TO_CHAR with NLS_DATE_LANGUAGE)
-- =====================================================================

CREATE OR REPLACE VIEW vw_completed_trips AS
SELECT  trip_id, driver_id, zone_id, zone_name, city, ride_category,
        request_ts,
        request_hour,
        CASE
            WHEN request_hour BETWEEN 0  AND 5  THEN '1. Early Morning (00-05)'
            WHEN request_hour BETWEEN 6  AND 9  THEN '2. Morning Peak (06-09)'
            WHEN request_hour BETWEEN 10 AND 15 THEN '3. Midday (10-15)'
            WHEN request_hour BETWEEN 16 AND 19 THEN '4. Evening Peak (16-19)'
            ELSE '5. Night (20-23)'
        END                                                              AS time_window,
        distance_km, duration_minutes, surge_multiplier,
        total_fare_zar, platform_commission_zar, driver_payout_zar
FROM (
    SELECT  h.trip_id, h.driver_id, z.zone_id, z.zone_name, z.city, h.ride_category,
            STR_TO_DATE(h.request_timestamp, '%Y-%m-%d %H:%i:%s')           AS request_ts,
            EXTRACT(HOUR FROM STR_TO_DATE(h.request_timestamp, '%Y-%m-%d %H:%i:%s')) AS request_hour,
            f.distance_km, f.duration_minutes, f.surge_multiplier,
            f.total_fare_zar, f.platform_commission_zar, f.driver_payout_zar
    FROM    trip_headers h
    JOIN    trip_fare_breakdown f ON f.trip_id = h.trip_id
    JOIN    pricing_surge_zones z ON z.zone_id = h.zone_id
    WHERE   h.trip_status = 'COMPLETED'
) base;

-- Expect 33,331 rows
SELECT COUNT(*) AS completed_trips FROM vw_completed_trips;

-- 3A. HOUR OF DAY  (overall)
SELECT  request_hour,
        COUNT(*)                                       AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)               AS avg_driver_payout_zar,
        ROUND(AVG(surge_multiplier), 2)                AS avg_surge,
        RANK() OVER (ORDER BY AVG(driver_payout_zar) DESC) AS rnk
FROM    vw_trip_time
GROUP BY request_hour
ORDER BY request_hour;

-- Hours grouped into the three pay bands the data shows
SELECT  band,
        COUNT(*)                           AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)   AS avg_driver_payout_zar,
        ROUND(AVG(surge_multiplier), 2)    AS avg_surge
FROM (
    SELECT  CASE
                WHEN request_hour IN (7,8,9,16,17,18,19) THEN '1. Peak (07-09, 16-19)'
                WHEN request_hour IN (21,22,23)           THEN '2. Late evening (21-23)'
                ELSE                                           '3. Off-peak (all other hours)'
            END AS band,
            driver_payout_zar, surge_multiplier
    FROM    vw_trip_time
) x
GROUP BY band
ORDER BY band;


-- 3B. DAY OF WEEK  (overall)
SELECT  day_no,
        day_name,
        COUNT(*)                                       AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)               AS avg_driver_payout_zar,
        ROUND(AVG(surge_multiplier), 3)                AS avg_surge,
        ROUND(AVG(distance_km), 2)                     AS avg_distance_km,
        RANK() OVER (ORDER BY AVG(driver_payout_zar) DESC) AS rnk
FROM    vw_trip_time
GROUP BY day_no, day_name
ORDER BY day_no;


-- 3C. DAY x HOUR COMBINATIONS: top 10 (min 30 trips each)
SELECT *
FROM (
    SELECT  RANK() OVER (ORDER BY AVG(driver_payout_zar) DESC) AS rnk,
            day_name,
            request_hour,
            COUNT(*)                                   AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)           AS avg_driver_payout_zar
    FROM    vw_trip_time
    GROUP BY day_no, day_name, request_hour
    HAVING  COUNT(*) >= 30
) ranked
WHERE rnk <= 10
ORDER BY rnk;


-- 3D. DOES IT DIFFER ACROSS CITIES?

--  Best and worst hour in each city
SELECT  city,
        request_hour,
        completed_trips,
        avg_driver_payout_zar,
        CASE WHEN rnk_best = 1 THEN 'BEST HOUR' ELSE 'WORST HOUR' END AS flag
FROM (
    SELECT  city,
            request_hour,
            COUNT(*)                                   AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)           AS avg_driver_payout_zar,
            RANK() OVER (PARTITION BY city ORDER BY AVG(driver_payout_zar) DESC) AS rnk_best,
            RANK() OVER (PARTITION BY city ORDER BY AVG(driver_payout_zar) ASC)  AS rnk_worst
    FROM    vw_trip_time
    GROUP BY city, request_hour
) ranked
WHERE rnk_best = 1 OR rnk_worst = 1
ORDER BY city, rnk_best;

--  Peak vs off-peak payout in each city
SELECT  city,
        ROUND(AVG(CASE WHEN request_hour IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END), 2)  AS avg_payout_peak_hours,
        ROUND(AVG(CASE WHEN request_hour NOT IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END), 2)  AS avg_payout_other_hours,
        ROUND(AVG(CASE WHEN request_hour IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END)
            / AVG(CASE WHEN request_hour NOT IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END), 2)  AS peak_to_other_ratio
FROM    vw_trip_time
GROUP BY city
ORDER BY avg_payout_peak_hours DESC;

-- Average payout by city and day of week (matrix)
SELECT  city,
        ROUND(AVG(CASE WHEN day_no = 1 THEN driver_payout_zar END), 0) AS mon,
        ROUND(AVG(CASE WHEN day_no = 2 THEN driver_payout_zar END), 0) AS tue,
        ROUND(AVG(CASE WHEN day_no = 3 THEN driver_payout_zar END), 0) AS wed,
        ROUND(AVG(CASE WHEN day_no = 4 THEN driver_payout_zar END), 0) AS thu,
        ROUND(AVG(CASE WHEN day_no = 5 THEN driver_payout_zar END), 0) AS fri,
        ROUND(AVG(CASE WHEN day_no = 6 THEN driver_payout_zar END), 0) AS sat,
        ROUND(AVG(CASE WHEN day_no = 7 THEN driver_payout_zar END), 0) AS sun
FROM    vw_trip_time
GROUP BY city
ORDER BY city;

-- Best and worst day in each city
SELECT  city,
        day_name,
        completed_trips,
        avg_driver_payout_zar,
        CASE WHEN rnk_best = 1 THEN 'BEST DAY' ELSE 'WORST DAY' END AS flag
FROM (
    SELECT  city,
            day_name,
            COUNT(*)                                   AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)           AS avg_driver_payout_zar,
            RANK() OVER (PARTITION BY city ORDER BY AVG(driver_payout_zar) DESC) AS rnk_best,
            RANK() OVER (PARTITION BY city ORDER BY AVG(driver_payout_zar) ASC)  AS rnk_worst
    FROM    vw_trip_time
    GROUP BY city, day_no, day_name
) ranked
WHERE rnk_best = 1 OR rnk_worst = 1
ORDER BY city, rnk_best;


-- 3E. DOES IT DIFFER ACROSS PRICING ZONES?

-- Best and worst hour in each zone
SELECT  zone_name,
        city,
        request_hour,
        completed_trips,
        avg_driver_payout_zar,
        CASE WHEN rnk_best = 1 THEN 'BEST HOUR' ELSE 'WORST HOUR' END AS flag
FROM (
    SELECT  zone_name,
            city,
            request_hour,
            COUNT(*)                                   AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)           AS avg_driver_payout_zar,
            RANK() OVER (PARTITION BY zone_name ORDER BY AVG(driver_payout_zar) DESC) AS rnk_best,
            RANK() OVER (PARTITION BY zone_name ORDER BY AVG(driver_payout_zar) ASC)  AS rnk_worst
    FROM    vw_trip_time
    GROUP BY zone_name, city, request_hour
) ranked
WHERE rnk_best = 1 OR rnk_worst = 1
ORDER BY zone_name, rnk_best;

-- Best and worst day in each zone
SELECT  zone_name,
        city,
        day_name,
        completed_trips,
        avg_driver_payout_zar,
        CASE WHEN rnk_best = 1 THEN 'BEST DAY' ELSE 'WORST DAY' END AS flag
FROM (
    SELECT  zone_name,
            city,
            day_name,
            COUNT(*)                                   AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)           AS avg_driver_payout_zar,
            RANK() OVER (PARTITION BY zone_name ORDER BY AVG(driver_payout_zar) DESC) AS rnk_best,
            RANK() OVER (PARTITION BY zone_name ORDER BY AVG(driver_payout_zar) ASC)  AS rnk_worst
    FROM    vw_trip_time
    GROUP BY zone_name, city, day_no, day_name
) ranked
WHERE rnk_best = 1 OR rnk_worst = 1
ORDER BY zone_name, rnk_best;

-- Peak vs off-peak payout in each zone
SELECT  zone_name,
        city,
        ROUND(AVG(CASE WHEN request_hour IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END), 2)  AS avg_payout_peak_hours,
        ROUND(AVG(CASE WHEN request_hour NOT IN (7,8,9,16,17,18,19)
                       THEN driver_payout_zar END), 2)  AS avg_payout_other_hours
FROM    vw_trip_time
GROUP BY zone_name, city
ORDER BY avg_payout_peak_hours DESC;
