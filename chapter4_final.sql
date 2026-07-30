\c analysis

-- Drop existing tables if you want a fresh start
DROP TABLE IF EXISTS us_counties_2010;
DROP TABLE IF EXISTS supervisor_salaries;

-- Create the full census table (as provided in the book)
CREATE TABLE us_counties_2010 (
    NAME varchar(90),
    STUSAB varchar(2),
    SUMLEV varchar(3),
    REGION smallint,
    DIVISION smallint,
    STATE varchar(2),
    COUNTY varchar(3),
    AREALAND bigint,
    AREAWATR bigint,
    POP100 integer,
    HU100 integer,
    INTPTLAT numeric(10,7),
    INTPTLON numeric(10,7),
    P0010001 integer,
    P0010002 integer,
    P0010003 integer,
    P0010004 integer,
    P0010005 integer,
    P0010006 integer,
    P0010007 integer,
    P0010008 integer,
    P0010009 integer,
    P0010010 integer,
    P0010011 integer,
    P0010012 integer,
    P0010013 integer,
    P0010014 integer,
    P0010015 integer,
    P0010016 integer,
    P0010017 integer,
    P0010018 integer,
    P0010019 integer,
    P0010020 integer,
    P0010021 integer,
    P0010022 integer,
    P0010023 integer,
    P0010024 integer,
    P0010025 integer,
    P0010026 integer,
    P0010047 integer,
    P0010063 integer,
    P0010070 integer,
    P0020001 integer,
    P0020002 integer,
    P0020003 integer,
    P0020004 integer,
    P0020005 integer,
    P0020006 integer,
    P0020007 integer,
    P0020008 integer,
    P0020009 integer,
    P0020010 integer,
    P0020011 integer,
    P0020012 integer,
    P0020028 integer,
    P0020049 integer,
    P0020065 integer,
    P0020072 integer,
    P0030001 integer,
    P0030002 integer,
    P0030003 integer,
    P0030004 integer,
    P0030005 integer,
    P0030006 integer,
    P0030007 integer,
    P0030008 integer,
    P0030009 integer,
    P0030010 integer,
    P0030026 integer,
    P0030047 integer,
    P0030063 integer,
    P0030070 integer,
    P0040001 integer,
    P0040002 integer,
    P0040003 integer,
    P0040004 integer,
    P0040005 integer,
    P0040006 integer,
    P0040007 integer,
    P0040008 integer,
    P0040009 integer,
    P0040010 integer,
    P0040011 integer,
    P0040012 integer,
    P0040028 integer,
    P0040049 integer,
    P0040065 integer,
    P0040072 integer,
    H0010001 integer,
    H0010002 integer,
    H0010003 integer
);

-- Create supervisor salaries table
CREATE TABLE supervisor_salaries (
    town varchar(30),
    county varchar(30),
    supervisor varchar(30),
    start_date date,
    salary money,
    benefits money
);


\echo  'Importing census data...'
COPY us_counties_2010 FROM '/us_counties_2010.csv'
WITH (FORMAT CSV, HEADER);

SELECT count(*) AS census_row_count FROM us_counties_2010;

\echo 'Importing supervisor data...'
COPY supervisor_salaries (town, supervisor, salary)
FROM '/supervisor_salaries.csv'
WITH (FORMAT CSV, HEADER);

SELECT * FROM supervisor_salaries;

\echo 'Filling county column using temporary table...'
DELETE FROM supervisor_salaries;

CREATE  TEMPORARY TABLE supervisor_salaries_temp (LIKE supervisor_salaries);
COPY supervisor_salaries_temp (town, supervisor, salary)
FROM '/supervisor_salaries.csv'
WITH (FORMAT CSV, HEADER);

INSERT INTO supervisor_salaries (town, county, supervisor, salary)
SELECT town, 'Some County', supervisor, salary
FROM supervisor_salaries_temp;

DROP TABLE supervisor_salaries_temp;

SELECT * FROM supervisor_salaries;

-- Export top 20 housing counties
COPY (
    SELECT NAME, STUSAB, HU100
    FROM us_counties_2010
    ORDER BY HU100 DESC
    LIMIT 20
) TO '/tmp/top20_housing.csv'
WITH (FORMAT CSV, HEADER);



