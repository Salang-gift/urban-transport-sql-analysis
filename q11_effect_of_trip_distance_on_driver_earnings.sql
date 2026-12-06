-- Question 11 — Effect of trip distance on driver earnings
-- ---- Indexes (run once; speeds up every query below) ----
CREATE INDEX idx_th_status     ON trip_headers(trip_status);
CREATE INDEX idx_th_driver     ON trip_headers(driver_id);
CREATE INDEX idx_th_zone       ON trip_headers(zone_id);
CREATE INDEX idx_th_status_drv ON trip_headers(trip_status, driver_id);
CREATE INDEX idx_tfb_trip      ON trip_fare_breakdown(trip_id);
-- Num 11a: Driver payout by distance band

SELECT  CASE WHEN f.distance_km <  5 THEN '1) 0-<5 km'
             WHEN f.distance_km < 10 THEN '2) 5-<10 km'
             WHEN f.distance_km < 20 THEN '3) 10-<20 km'
             WHEN f.distance_km < 30 THEN '4) 20-<30 km'
             ELSE                         '5) 30+ km' END      AS distance_band,
        COUNT(*)                                               AS trips,
        ROUND(AVG(f.distance_km), 2)                           AS avg_distance_km,
        ROUND(AVG(f.driver_payout_zar), 2)                     AS avg_payout_zar,
        ROUND(AVG(f.driver_payout_zar / f.distance_km), 2)     AS avg_payout_per_km
FROM    trip_headers h
JOIN    trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE   h.trip_status = 'COMPLETED'
  AND   f.distance_km > 0
GROUP BY distance_band
ORDER BY distance_band;



-- Num 11b: Pearson correlation and linear regression (payout = intercept + slope * km)

SELECT  COUNT(*) AS n,
        ROUND((COUNT(*) * SUM(f.distance_km * f.driver_payout_zar)
               - SUM(f.distance_km) * SUM(f.driver_payout_zar))
              / SQRT((COUNT(*) * SUM(POW(f.distance_km, 2)) - POW(SUM(f.distance_km), 2))
                   * (COUNT(*) * SUM(POW(f.driver_payout_zar, 2)) - POW(SUM(f.driver_payout_zar), 2))),
              4) AS pearson_r,
        ROUND((COUNT(*) * SUM(f.distance_km * f.driver_payout_zar)
               - SUM(f.distance_km) * SUM(f.driver_payout_zar))
              / (COUNT(*) * SUM(POW(f.distance_km, 2)) - POW(SUM(f.distance_km), 2)),
              2) AS slope_zar_per_km,
        ROUND(AVG(f.driver_payout_zar)
              - ((COUNT(*) * SUM(f.distance_km * f.driver_payout_zar)
                  - SUM(f.distance_km) * SUM(f.driver_payout_zar))
                 / (COUNT(*) * SUM(POW(f.distance_km, 2)) - POW(SUM(f.distance_km), 2)))
                * AVG(f.distance_km),
              2) AS intercept_zar
FROM    trip_headers h
JOIN    trip_fare_breakdown f ON f.trip_id = h.trip_id
WHERE   h.trip_status = 'COMPLETED';
