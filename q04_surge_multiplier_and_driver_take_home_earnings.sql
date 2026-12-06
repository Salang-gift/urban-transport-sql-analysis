-- Question 4 — Surge multiplier and driver take-home earnings
-- QUESTION 4
-- What is the relationship between the surge multiplier and driver
-- take-home earnings?

-- 4a. Average take-home at each surge level
SELECT  surge_multiplier,
        COUNT(*)                                          AS trips,
        ROUND(AVG(driver_payout_zar), 2)                  AS avg_driver_payout_zar,
        ROUND(AVG(distance_km), 2)                        AS avg_distance_km,
        ROUND(AVG(driver_payout_zar / distance_km), 2)    AS avg_payout_per_km_zar,
        ROUND(AVG(platform_commission_zar), 2)            AS avg_commission_zar
FROM    vw_completed_trips
GROUP BY surge_multiplier
ORDER BY surge_multiplier;

-- 4b. Surge vs no surge
SELECT  pricing,
        COUNT(*)                          AS trips,
        ROUND(AVG(driver_payout_zar), 2)  AS avg_driver_payout_zar,
        ROUND(AVG(distance_km), 2)        AS avg_distance_km
FROM (
    SELECT  CASE WHEN surge_multiplier > 1 THEN 'Surge (>1.0x)' ELSE 'No surge (1.0x)' END AS pricing,
            driver_payout_zar, distance_km
    FROM    vw_completed_trips
) x
GROUP BY pricing
ORDER BY pricing DESC;

-- 4c. Strength of the relationship (correlation and linear regression)
-- Requires MySQL 8.0.31 or newer. If this errors with
-- "FUNCTION ... CORR does not exist", use the manual fallback below instead.
SELECT  ROUND(CORR(surge_multiplier, driver_payout_zar), 3)                    AS corr_surge_vs_payout,
        ROUND(CORR(surge_multiplier, driver_payout_zar / distance_km), 3)      AS corr_surge_vs_payout_per_km,
        ROUND(CORR(surge_multiplier, driver_payout_zar / duration_minutes), 3) AS corr_surge_vs_payout_per_min,
        ROUND(CORR(surge_multiplier, distance_km), 3)                          AS corr_surge_vs_distance,
        ROUND(REGR_SLOPE(driver_payout_zar, surge_multiplier), 2)              AS zar_gained_per_1x_surge,
        ROUND(REGR_INTERCEPT(driver_payout_zar, surge_multiplier), 2)          AS intercept_zar,
        ROUND(REGR_R2(driver_payout_zar, surge_multiplier), 3)                 AS r_squared
FROM    vw_completed_trips
WHERE   distance_km > 0 AND duration_minutes > 0;

/*  ---- Fallback for MySQL < 8.0.31 (manual Pearson correlation + regression) ----
SELECT  COUNT(*) AS n,
        ROUND((COUNT(*)*SUM(surge_multiplier*driver_payout_zar) - SUM(surge_multiplier)*SUM(driver_payout_zar))
            / SQRT((COUNT(*)*SUM(POW(surge_multiplier,2)) - POW(SUM(surge_multiplier),2))
                 * (COUNT(*)*SUM(POW(driver_payout_zar,2)) - POW(SUM(driver_payout_zar),2))), 3) AS corr_surge_vs_payout,
        ROUND((COUNT(*)*SUM(surge_multiplier*driver_payout_zar) - SUM(surge_multiplier)*SUM(driver_payout_zar))
            / (COUNT(*)*SUM(POW(surge_multiplier,2)) - POW(SUM(surge_multiplier),2)), 2) AS zar_gained_per_1x_surge
FROM    vw_completed_trips
WHERE   distance_km > 0 AND duration_minutes > 0;
*/
