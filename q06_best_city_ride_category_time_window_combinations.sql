-- Question 6 — Best city × ride-category × time-window combinations
-- QUESTION 6
-- Which combination of city, ride category and time window yields the
-- highest average driver payout per completed trip?
SELECT *
FROM (
    SELECT  RANK() OVER (ORDER BY AVG(driver_payout_zar) DESC)  AS rnk,
            city,
            ride_category,
            time_window,
            COUNT(*)                                            AS completed_trips,
            ROUND(AVG(driver_payout_zar), 2)                    AS avg_driver_payout_zar
    FROM    vw_completed_trips
    GROUP BY city, ride_category, time_window
    HAVING  COUNT(*) >= 30
) ranked
WHERE rnk <= 10
ORDER BY rnk;

-- 6b. Supporting view: which time window pays best overall
SELECT  time_window,
        COUNT(*)                          AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)  AS avg_driver_payout_zar,
        ROUND(AVG(surge_multiplier), 2)   AS avg_surge
FROM    vw_completed_trips
GROUP BY time_window
ORDER BY time_window;
