\c analysis

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id integer,
    dept varchar(100),
    city varchar(100),
    CONSTRAINT dept_key PRIMARY KEY (dept_id),
    CONSTRAINT dept_city_unique UNIQUE (dept, city)
);

CREATE TABLE employees (
    emp_id integer,
    first_name varchar(100),
    last_name varchar(100),
    salary integer,
    dept_id integer REFERENCES departments (dept_id),
    CONSTRAINT emp_key PRIMARY KEY (emp_id),
    CONSTRAINT emp_dept_unique UNIQUE (emp_id, dept_id)
);

INSERT INTO departments (dept_id, dept, city)
VALUES
    (102, 'Tax', 'Atlanta'),
    (111, 'IT', 'Boston');

INSERT INTO employees (emp_id, first_name, last_name, salary, dept_id)
VALUES
    (1, 'Nancy', 'Jones', 62500, 102),
    (2, 'Lee', 'Smith', 59300, 102),
    (3, 'Soo', 'Nguyen', 83000, 111),
    (4, 'Janet', 'King', 95000, 111);

-- Simple JOIN
SELECT * FROM employees JOIN departments
ON employees.dept_id = departments.dept_id;

-- ------------------------------------------------------------
-- 2. Schools tables for join types
-- ------------------------------------------------------------
DROP TABLE IF EXISTS schools_left;
DROP TABLE IF EXISTS schools_right;

CREATE TABLE schools_left (
    id integer CONSTRAINT left_id_key PRIMARY KEY,
    left_school varchar(30)
);

CREATE TABLE schools_right (
    id integer CONSTRAINT right_id_key PRIMARY KEY,
    right_school varchar(30)
);

INSERT INTO schools_left (id, left_school)
VALUES
    (1, 'Oak Street School'),
    (2, 'Roosevelt High School'),
    (5, 'Washington Middle School'),
    (6, 'Jefferson High School');

INSERT INTO schools_right (id, right_school)
VALUES
    (1, 'Oak Street School'),
    (2, 'Roosevelt High School'),
    (3, 'Morrison Elementary'),
    (4, 'Chase Magnet Academy'),
    (6, 'Jefferson High School');


-- INNER JOIN
SELECT * FROM schools_left JOIN schools_right
ON schools_left.id = schools_right.id;

-- LEFT JOIN
SELECT * FROM schools_left LEFT JOIN schools_right
ON schools_left.id = schools_right.id;

-- RIGHT JOIN
SELECT * FROM schools_left RIGHT JOIN schools_right
ON schools_left.id = schools_right.id;

-- FULL OUTER JOIN
SELECT * FROM schools_left FULL OUTER JOIN schools_right
ON schools_left.id = schools_right.id;

-- CROSS JOIN
SELECT * FROM schools_left CROSS JOIN schools_right;

-- LEFT JOIN with aliases
SELECT sl.id, sl.left_school, sr.right_school
FROM schools_left sl LEFT JOIN schools_right sr
ON sl.id = sr.id;

-- Find missing match (IS NULL)
SELECT *
FROM schools_left LEFT JOIN schools_right
ON schools_left.id = schools_right.id
WHERE schools_right.id IS NULL;

-- ------------------------------------------------------------
-- 3. Create view for 2010 data with friendly names
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW us_counties_2010_book AS
SELECT
    NAME AS geo_name,
    STUSAB AS state_us_abbreviation,
    STATE AS state_fips,
    COUNTY AS county_fips,
    P0010001 AS p0010001,
    P0010002 AS p0010002,
    P0010003 AS p0010003,
    P0010004 AS p0010004,
    P0010005 AS p0010005,
    P0010006 AS p0010006,
    P0010007 AS p0010007,
    P0010008 AS p0010008,
    P0010009 AS p0010009
FROM us_counties_2010;


DROP TABLE IF EXISTS us_counties_2000;
CREATE TABLE us_counties_2000 (
     geo_name varchar(90),
     state_us_abbreviation varchar(2),
     state_fips varchar(2),
     county_fips varchar(3),
     p0010001 integer,
     p0010002 integer,
     p0010003 integer,
     p0010004 integer,
     p0010005 integer,
     p0010006 integer,
     p0010007 integer,
     p0010008 integer,
     p0010009 integer,
     p0010010 integer,
     p0020002 integer,
     p0020003 integer
 );
\echo 'Importing 2000 census data...'
COPY us_counties_2000 FROM '/us_counties_2000.csv'
WITH (FORMAT CSV, HEADER);

SELECT count(*) AS count_2000 FROM us_counties_2000;

-- ------------------------------------------------------------
-- 5. Population change 2010 vs 2000 (top 10 growth)
-- ------------------------------------------------------------
SELECT
    c2010.geo_name,
    c2010.state_us_abbreviation AS state,
    c2010.p0010001 AS pop_2010,
    c2000.p0010001 AS pop_2000,
    c2010.p0010001 - c2000.p0010001 AS raw_change,
    round(
        (CAST(c2010.p0010001 AS numeric(8,1)) - c2000.p0010001)
        / c2000.p0010001 * 100, 1
    ) AS pct_change
FROM us_counties_2010_book c2010
INNER JOIN us_counties_2000 c2000
    ON c2010.state_fips = c2000.state_fips
    AND c2010.county_fips = c2000.county_fips
    AND c2010.p0010001 <> c2000.p0010001
ORDER BY pct_change DESC
LIMIT 10;

-- ------------------------------------------------------------
-- 6. Counties missing in one table
-- ------------------------------------------------------------
-- Counties in 2010 but not in 2000
SELECT c2010.geo_name, c2010.state_us_abbreviation
FROM us_counties_2010_book c2010
LEFT JOIN us_counties_2000 c2000
    ON c2010.state_fips = c2000.state_fips
    AND c2010.county_fips = c2000.county_fips
WHERE c2000.state_fips IS NULL;

-- Counties in 2000 but not in 2010
SELECT c2000.geo_name, c2000.state_us_abbreviation
FROM us_counties_2000 c2000
LEFT JOIN us_counties_2010_book c2010
    ON c2000.state_fips = c2010.state_fips
    AND c2000.county_fips = c2010.county_fips
WHERE c2010.state_fips IS NULL;

-- ------------------------------------------------------------
-- 7. Exercises
-- ------------------------------------------------------------
-- Exercise 2: Median of the percent change
SELECT
    percentile_cont(.5) WITHIN GROUP (ORDER BY
        round(
            (CAST(c2010.p0010001 AS numeric(8,1)) - c2000.p0010001)
            / c2000.p0010001 * 100, 1
        )
    ) AS median_pct_change
FROM us_counties_2010_book c2010
INNER JOIN us_counties_2000 c2000
    ON c2010.state_fips = c2000.state_fips
    AND c2010.county_fips = c2000.county_fips
    AND c2010.p0010001 <> c2000.p0010001;


SELECT
    c2010.geo_name,
    c2010.state_us_abbreviation,
    round(
        (CAST(c2010.p0010001 AS numeric(8,1)) - c2000.p0010001)
        / c2000.p0010001 * 100, 1
    ) AS pct_change
FROM us_counties_2010_book c2010
INNER JOIN us_counties_2000 c2000
    ON c2010.state_fips = c2000.state_fips
    AND c2010.county_fips = c2000.county_fips
ORDER BY pct_change ASC
LIMIT 5;

\echo 'Chapter 6 script completed.'