\c analysis

-- ============================================================
-- Chapter 10: Statistical Functions in SQL
-- ============================================================

-- ------------------------------------------------------------
-- 1. Census ACS 2011‑2015 stats table
-- ------------------------------------------------------------
DROP TABLE IF EXISTS acs_2011_2015_stats CASCADE;

CREATE TABLE acs_2011_2015_stats (
    geoid varchar(14) CONSTRAINT geoid_key PRIMARY KEY,
    county varchar(50) NOT NULL,
    st varchar(20) NOT NULL,
    pct_travel_60_min numeric(5,3) NOT NULL,
    pct_bachelors_higher numeric(5,3) NOT NULL,
    pct_masters_higher numeric(5,3) NOT NULL,
    median_hh_income integer,
    CHECK (pct_masters_higher <= pct_bachelors_higher)
);

\echo 'Importing ACS 2011‑2015 stats data...'
-- Make sure acs_2011_2015_stats.csv is inside the container (e.g., at /acs_2011_2015_stats.csv)
COPY acs_2011_2015_stats FROM '/acs_2011_2015_stats.csv'
WITH (FORMAT CSV, HEADER, DELIMITER ',');

SELECT count(*) AS acs_row_count FROM acs_2011_2015_stats;   -- expected 3142

-- ------------------------------------------------------------
-- 2. Correlation: corr(Y, X)
-- ------------------------------------------------------------
\echo '=== Correlation: education vs income ==='
SELECT corr(median_hh_income, pct_bachelors_higher) AS bachelors_income_r
FROM acs_2011_2015_stats;

-- Multiple correlations, rounded
\echo '=== Multiple correlations ==='
SELECT
    round(corr(median_hh_income, pct_bachelors_higher)::numeric, 2) AS bachelors_income_r,
    round(corr(pct_travel_60_min, median_hh_income)::numeric, 2) AS income_travel_r,
    round(corr(pct_travel_60_min, pct_bachelors_higher)::numeric, 2) AS bachelors_travel_r
FROM acs_2011_2015_stats;

