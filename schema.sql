-- =====================================================================
-- Urban Transport (Uber/Bolt South Africa) -- MySQL 8.0 DDL
-- Matches FinalERD.drawio: 7 tables, one per source CSV file.
-- =====================================================================

CREATE TABLE sa_riders (
    rider_id                VARCHAR(13)  PRIMARY KEY,
    first_name               VARCHAR(50)  NOT NULL,
    last_name                VARCHAR(50)  NOT NULL,
    mobile_number             VARCHAR(15)  NOT NULL UNIQUE,
    home_city                 VARCHAR(30)  NOT NULL,
    province                  VARCHAR(20)  NOT NULL,
    preferred_payment         VARCHAR(20)  NOT NULL,
    account_created_date      DATE         NOT NULL
);

CREATE TABLE sa_drivers (
    driver_id                VARCHAR(10)  PRIMARY KEY,
    first_name                VARCHAR(50)  NOT NULL,
    last_name                 VARCHAR(50)  NOT NULL,
    operating_city             VARCHAR(30)  NOT NULL,
    platform_affiliation       VARCHAR(25)  NOT NULL,
    platform_commission_pct    DECIMAL(4,2) NOT NULL CHECK (platform_commission_pct BETWEEN 0.20 AND 0.25),
    driver_rating              DECIMAL(3,2) NOT NULL CHECK (driver_rating BETWEEN 1 AND 5),
    total_lifetime_trips       INT          NOT NULL CHECK (total_lifetime_trips >= 0),
    onboarding_date            DATE         NOT NULL
);

CREATE TABLE vehicles (
    vehicle_id               VARCHAR(10)  PRIMARY KEY,
    driver_id                 VARCHAR(10)  NOT NULL UNIQUE,   -- UNIQUE enforces the 1:1 with sa_drivers
    make                      VARCHAR(20)  NOT NULL,
    model                     VARCHAR(30)  NOT NULL,
    year                      SMALLINT     NOT NULL CHECK (year BETWEEN 2000 AND 2030),
    license_plate              VARCHAR(15)  NOT NULL UNIQUE,
    category_type              VARCHAR(35)  NOT NULL,
    CONSTRAINT fk_vehicles_driver FOREIGN KEY (driver_id) REFERENCES sa_drivers(driver_id)
);

CREATE TABLE pricing_surge_zones (
    zone_id                  VARCHAR(30)  PRIMARY KEY,
    zone_name                 VARCHAR(60)  NOT NULL,
    city                       VARCHAR(30)  NOT NULL,
    base_fare_zar              DECIMAL(6,2) NOT NULL CHECK (base_fare_zar > 0),
    per_km_rate_zar            DECIMAL(6,2) NOT NULL CHECK (per_km_rate_zar > 0),
    per_min_rate_zar           DECIMAL(6,2) NOT NULL CHECK (per_min_rate_zar > 0)
);

CREATE TABLE trip_headers (
    trip_id                  VARCHAR(18)  PRIMARY KEY,
    rider_id                  VARCHAR(13)  NOT NULL,
    driver_id                  VARCHAR(10)  NOT NULL,
    zone_id                    VARCHAR(30)  NOT NULL,
    ride_category               VARCHAR(35)  NOT NULL,
    request_timestamp            DATETIME     NOT NULL,
    trip_status                 VARCHAR(20)  NOT NULL,
    cancellation_reason          VARCHAR(20),               -- NULL for completed trips
    CONSTRAINT fk_trip_rider   FOREIGN KEY (rider_id)  REFERENCES sa_riders(rider_id),
    CONSTRAINT fk_trip_driver  FOREIGN KEY (driver_id) REFERENCES sa_drivers(driver_id),
    CONSTRAINT fk_trip_zone    FOREIGN KEY (zone_id)   REFERENCES pricing_surge_zones(zone_id)
);

CREATE TABLE trip_fare_breakdown (
    trip_id                  VARCHAR(18)  PRIMARY KEY,
    distance_km                DECIMAL(6,2) NOT NULL CHECK (distance_km >= 0),
    duration_minutes            SMALLINT     NOT NULL CHECK (duration_minutes >= 0),
    surge_multiplier             DECIMAL(3,2) NOT NULL CHECK (surge_multiplier >= 1.0),
    base_fare_zar               DECIMAL(6,2) NOT NULL CHECK (base_fare_zar >= 0),
    tolls_zar                   DECIMAL(6,2) NOT NULL DEFAULT 0 CHECK (tolls_zar >= 0),
    tip_zar                     DECIMAL(6,2) NOT NULL DEFAULT 0 CHECK (tip_zar >= 0),
    total_fare_zar               DECIMAL(8,2) NOT NULL CHECK (total_fare_zar >= 0),
    platform_commission_zar       DECIMAL(8,2) NOT NULL CHECK (platform_commission_zar >= 0),
    driver_payout_zar             DECIMAL(8,2) NOT NULL CHECK (driver_payout_zar >= 0),
    payment_method               VARCHAR(20)  NOT NULL,
    CONSTRAINT fk_fare_trip FOREIGN KEY (trip_id) REFERENCES trip_headers(trip_id) ON DELETE CASCADE
);

CREATE TABLE trip_reviews (
    review_id                VARCHAR(12)  PRIMARY KEY,
    trip_id                    VARCHAR(18)  NOT NULL UNIQUE,  -- UNIQUE enforces the 1:1 with trip_headers
    rider_rating_of_driver       TINYINT      NOT NULL CHECK (rider_rating_of_driver BETWEEN 1 AND 5),
    driver_rating_of_rider       TINYINT      NOT NULL CHECK (driver_rating_of_rider BETWEEN 1 AND 5),
    feedback_comment             VARCHAR(255),
    CONSTRAINT fk_review_trip FOREIGN KEY (trip_id) REFERENCES trip_headers(trip_id) ON DELETE CASCADE
);

-- Indexes on every foreign key (MySQL does not index them automatically
-- the way it does primary keys), covering every JOIN/WHERE used in Section 6.
CREATE INDEX idx_th_driver ON trip_headers(driver_id);
CREATE INDEX idx_th_rider  ON trip_headers(rider_id);
CREATE INDEX idx_th_zone   ON trip_headers(zone_id);
CREATE INDEX idx_th_status ON trip_headers(trip_status);
CREATE INDEX idx_veh_driver ON vehicles(driver_id);
CREATE INDEX idx_rev_trip  ON trip_reviews(trip_id);
