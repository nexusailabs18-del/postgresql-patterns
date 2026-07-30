\c analysis 
\echo '============================================'
\echo 'Chapter 5: Basic Math and Stats with SQL'
\echo '============================================'

-- ------------------------------------------------------------
-- 1. Basic Math Operators (calculator-like queries)
-- ------------------------------------------------------------
\echo '1. Addition, Subtraction, Multiplication'

SELECT 2+2 AS addition;
SELECT 9-1 AS subtraction;
SELECT 3 * 4 AS multiplication;

\echo '2. Division and Modulo'

-- Integer division returns only the quotient
SELECT 11 / 6 AS integer_division;
-- Modulo returns the remainder
SELECT 11 % 6 AS modulo;
-- Decimal division: add .0 or CAST
SELECT 11.0 / 6 AS decimal_division;
SELECT CAST(11 AS numeric(3,1)) / 6 AS cast_division;


\echo '3. Exponents, Roots, and Factorials'

SELECT 3 ^ 4 AS exponentiation;    -- 3^4 = 81
SELECT |/ 10 AS square_root;       -- square root of 10
SELECT sqrt(10) AS sqrt_function;  -- same, using function
SELECT ||/ 10 AS cube_root;        -- cube root of 10

-- ------------------------------------------------------------
-- 4. Order of Operations
-- ------------------------------------------------------------
\echo '4. Order of Operations'

-- Multiplication before addition
SELECT 7 + 8 * 9 AS no_parens;     -- 79
-- Parentheses override
SELECT (7 + 8) * 9 AS with_parens; -- 135

-- Exponent before subtraction
SELECT 3 ^ 3 - 1 AS no_parens_exp;   -- 26
SELECT 3 ^ (3 - 1) AS with_parens_exp; -- 9


SELECT NAME AS county_name,
       STUSAB AS state,
       P0010003 AS "White Alone",
       P0010004 AS "Black Alone",
       P0010003 + P0010004 AS "Total White and Black"
FROM us_counties_2010
LIMIT 5;

SELECT NAME,
       STUSAB AS "st",
       P0010001 AS "Total",
       (P0010003 + P0010004 + P0010005 + P0010006 + P0010007 + P0010008 + P0010009) AS "All Races",
       (P0010003 + P0010004 + P0010005 + P0010006 + P0010007 + P0010008 + P0010009) - P0010001 AS "Difference"
FROM us_counties_2010
ORDER BY "Difference" DESC
LIMIT 5;

SELECT count(*) FROM us_counties_2010 WHERE (P0010003+P0010004+P0010005+P0010006+P0010007+P0010008+P0010009) - P0010001 <> 0;

SELECT NAME,
       STUSAB AS "st",
       (CAST(P0010006 AS numeric(8,1)) / P0010001) * 100 AS "pct_asian"
FROM us_counties_2010
ORDER BY "pct_asian" DESC
LIMIT 5;

SELECT NAME,
       STUSAB AS "st",
       (CAST(P0010009 AS numeric(8,1)) / P0010001) * 100 AS "pct_two_or_more"
FROM us_counties_2010
ORDER BY "pct_two_or_more" DESC
LIMIT 5;

DROP TABLE IF EXISTS percent_change;

CREATE TABLE percent_change (
     department varchar(20),
    spend_2014 numeric(10,2),
    spend_2017 numeric(10,2)
);

INSERT INTO percent_change
VALUES
    ('Building', 250000, 289000),
    ('Assessor', 178556, 179500),
    ('Library', 87777, 90001),
    ('Clerk', 451980, 650000),
    ('Police', 250000, 223000),
    ('Recreation', 199000, 195000);

SELECT department,
       spend_2014,
       spend_2017,
       round( (spend_2017 - spend_2014) / spend_2014 * 100, 1 ) AS "pct_change"
FROM percent_change;

SELECT sum(P0010001) AS "County Sum",
       round(avg(P0010001), 0) AS "County Average"
FROM us_counties_2010;

-- ------------------------------------------------------------
-- Median with percentile_cont()
-- ------------------------------------------------------------
SELECT sum(P0010001) AS "County Sum",
       round(avg(P0010001), 0) AS "County Average",
       percentile_cont(.5) WITHIN GROUP (ORDER BY P0010001) AS "County Median"
FROM us_counties_2010;

-- ------------------------------------------------------------
-- Quartiles with array and unnest()
-- ------------------------------------------------------------
SELECT unnest(
         percentile_cont(array[.25, .5, .75])
         WITHIN GROUP (ORDER BY P0010001)
       ) AS "quartile"
FROM us_counties_2010;

-- ------------------------------------------------------------
-- Mode
-- ------------------------------------------------------------
SELECT mode() WITHIN GROUP (ORDER BY P0010001) AS "County Mode"
FROM us_counties_2010;

\echo 'Exercise 1: Area of circle with radius 5'
SELECT pi()  * 5 ^ 2 AS area;

\echo 'Exercise 2: NY county with highest American Indian/Alaska Native Alone %'
SELECT NAME,
          (CAST(P0010005 AS numeric(8,1)) / P0010001) * 100 AS pct_american_indian
FROM us_counties_2010 
WHERE STUSAB = 'NY'
ORDER BY pct_american_indian DESC
LIMIT 1;

\echo 'Exercise 3: Median county population in CA vs NY'
SELECT STUSAB,
       percentile_cont(.5) WITHIN GROUP (ORDER BY P0010001) AS median_pop
FROM us_counties_2010
WHERE STUSAB IN ('CA', 'NY')
GROUP BY STUSAB;

\echo 'Chapter 5 completed.'


