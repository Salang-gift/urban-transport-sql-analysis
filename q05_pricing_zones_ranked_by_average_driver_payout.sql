-- Question 5 — Pricing zones ranked by average driver payout
-- QUESTION 5
-- Which pricing zones generate the highest average driver payout per
-- completed trip, and does this vary across the seven cities?

-- 5a. Zone ranking (overall) with the city each zone belongs to
SELECT  RANK() OVER (ORDER BY AVG(driver_payout_zar) DESC)  AS overall_rank,
        zone_name,
        city,
        COUNT(*)                                            AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)                    AS avg_driver_payout_zar
FROM    vw_completed_trips
GROUP BY zone_name, city
ORDER BY overall_rank;

-- 5b. Variation across the seven cities: zone average vs the national average
SELECT  city,
        zone_name,
        COUNT(*)                                                    AS completed_trips,
        ROUND(AVG(driver_payout_zar), 2)                            AS avg_driver_payout_zar,
        RANK() OVER (PARTITION BY city ORDER BY AVG(driver_payout_zar) DESC) AS rank_in_city,
        ROUND(AVG(driver_payout_zar)
              - (SELECT AVG(driver_payout_zar) FROM vw_completed_trips), 2) AS diff_vs_national_avg_zar
FROM    vw_completed_trips
GROUP BY city, zone_name
ORDER BY avg_driver_payout_zar DESC;
