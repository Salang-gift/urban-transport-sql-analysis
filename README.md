<h1 align="center">🚖 Urban Transport: Driver Earnings & Platform Commission</h1>

<h3 align="center">MySQL database and SQL analysis of 50,000 Uber/Bolt trips across 7 South African cities</h3>

<p align="center"><i>CMPG321 group project (Group 6, KodeX), North-West University</i></p>

<p align="center">
  <img src="https://img.shields.io/badge/MYSQL%208.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL"/>
  <img src="https://img.shields.io/badge/SQL-336791?style=for-the-badge&logo=postgresql&logoColor=white" alt="SQL"/>
  <img src="https://img.shields.io/badge/WINDOW%20FUNCTIONS-0A66C2?style=for-the-badge" alt="Window functions"/>
  <img src="https://img.shields.io/badge/CTEs-F2C811?style=for-the-badge&logoColor=black" alt="CTEs"/>
  <img src="https://img.shields.io/badge/DATABASE%20DESIGN-E97627?style=for-the-badge" alt="Database design"/>
</p>

---

## 📌 Overview

Ride-hailing drivers pay a commission on every trip, but how much they actually take home depends on when, where and how far they drive. This project builds a relational database from Uber/Bolt trip data and uses SQL to answer **15 research questions** about driver earnings, platform commission and payout optimisation.

| | |
|---|---|
| **Trips** | 50,000 (33,331 completed) |
| **Drivers / Riders** | 800 / 1,200 |
| **Cities** | Johannesburg, Pretoria, Vanderbijlpark, Cape Town, Durban, Gqeberha, Potchefstroom |
| **Period** | March 2025 to March 2026 |
| **Database** | MySQL 8.0 (7 tables) |

---

## 🔑 Key Findings

Based on the 33,331 completed trips:

- 💵 The average trip costs the rider **R462.91**. The driver keeps **R363.53 (78.5%)** and the platform keeps **R99.39**.
- 📏 **Distance and surge matter most.** Payout rises with trip distance (r = 0.75) and with surge pricing, from **R288.64 at 1.0x to R656.62 at 2.4x**.
- ⏰ **Commute peaks pay best.** Peak hours average **R517.36** per trip against **R288.60** off-peak.
- 📍 **Location matters.** Cape Town pays **R448.00** per trip against **R305.24** in Potchefstroom. The best pricing zone (V&A Waterfront, R459.27) pays about 50% more than the lowest (NWU Campus).
- 🚗 **Platform choice has a small effect.** Commission is fixed at 20% (Bolt), 22% (Dual-Platform) or 25% (Uber). Bolt drivers earn **R377.56** per trip against **R351.25** for Uber drivers, on almost identical fares.
- 🎁 **Tips and tolls pass to the driver untouched.** Tips add about 4.4% to driver earnings.
- 🗂️ Ride category, day of week and a driver's main category have only small effects.

---

## ❓ Research Questions

| # | Question | Query |
|---|----------|-------|
| 1 | How much of each fare do drivers keep, by ride category? | [q01](queries/q01_driver_earnings_as_a_of_total_fare.sql) |
| 2 | How do Uber, Bolt and dual-platform driver earnings differ across cities and ride categories? | [q02](queries/q02_platform_and_ride_category_differences_in_driver.sql) |
| 3 | Which hours, days and zones give the highest driver payout? | [q03](queries/q03_best_hours_days_and_zones_for_driver.sql) |
| 4 | How does surge pricing affect driver take-home earnings? | [q04](queries/q04_surge_multiplier_and_driver_take_home_earnings.sql) |
| 5 | Which pricing zones pay drivers the most? | [q05](queries/q05_pricing_zones_ranked_by_average_driver_payout.sql) |
| 6 | Which city, ride category and time window combination pays best? | [q06](queries/q06_best_city_ride_category_time_window_combinations.sql) |
| 7 | Which city pays drivers the most per trip? | [q07](queries/q07_which_south_african_city_pays_drivers_the.sql) |
| 8 | How do tips affect driver earnings? | [q08](queries/q08_effect_of_tips_on_driver_earnings.sql) |
| 9 | How do toll charges affect net payout? | [q09](queries/q09_effect_of_toll_charges_on_net_driver.sql) |
| 10 | How much of the fare does the platform keep as commission? | [q10](queries/q10_platform_commission_retained_vs_the_driver_s.sql) |
| 11 | Does trip distance affect driver earnings? | [q11](queries/q11_effect_of_trip_distance_on_driver_earnings.sql) |
| 12 | For drivers working in several zones, which zone pays best? | [q12](queries/q12_multi_zone_drivers_which_zone_pays_them.sql) |
| 13 | Do single-category drivers earn more than multi-category drivers? | [q13](queries/q13_dominant_ride_category_vs_average_payout_per.sql) |
| 14 | How do cancellation rates relate to payout, by zone density? | [q14](queries/q14_driver_cancellation_rate_vs_payout_by_zone.sql) |
| 15 | At what commission level does trip volume change, by city? | [q15](queries/q15_commission_bracket_vs_completed_trip_volume_by.sql) |

> Questions 13, 14 and 15 were reframed to the closest question the data supports, because the data has no exclusive-category drivers, no trip-offer events and no commission changes over time.

---

## 🗄️ Database Design

- **7 tables**, one per source CSV: `sa_riders`, `sa_drivers`, `vehicles`, `pricing_surge_zones`, `trip_headers`, `trip_fare_breakdown`, `trip_reviews`
- Natural primary keys from the source data, and foreign keys linking trips to riders, drivers and pricing zones
- `UNIQUE` constraints to enforce 1:1 relationships (one vehicle per driver, one fare record and one review per trip)
- `CHECK` constraints that reproduce the data ranges: commission 20% to 25%, ratings 1 to 5, surge ≥ 1.0, all amounts ≥ 0
- Indexes on foreign keys and trip status to speed up joins
- Data-quality checks: payout = fare minus commission (within R0.02), and cancellation reasons present only on cancelled trips

---

## 🧠 SQL Techniques Used

Multi-table `INNER JOIN`s · `GROUP BY` and `HAVING` · conditional aggregation with `CASE` · scalar subqueries · CTEs (including CTEs built on CTEs) · views · window functions `RANK()` and `NTILE()` · running totals with `ROWS UNBOUNDED PRECEDING` · transactions with `SAVEPOINT`

---

## 📂 Repository Contents

```
├── schema.sql          # CREATE TABLE statements, constraints and indexes
├── queries/            # One SQL file per research question (q01 to q15)
│   └── q16_additional_sql_techniques.sql
└── README.md
```

---

## 🚀 How to Run

1. Install MySQL 8.0 and MySQL Workbench.
2. Run `schema.sql` to create the tables.
3. Load the seven source CSV files in this order: riders, drivers, pricing zones, vehicles, trip headers, then fare breakdown and reviews. *(The data files are not included in this repo.)*
4. Run `queries/q03_best_hours_days_and_zones_for_driver.sql` **first**, because it creates the views that questions 4, 5 and 6 use.
5. Run any other query file on its own.

---

## ⚠️ Limitations

- The data is a 13-month snapshot, so
