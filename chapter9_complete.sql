\c analysis

DROP TABLE IF EXISTS meat_poultry_egg_inspect CASCADE;
DROP INDEX IF EXISTS est_number_key CASCADE;
DROP TABLE IF EXISTS meat_poultry_egg_inspect_backup CASCADE;

CREATE TABLE meat_poultry_egg_inspect (
    est_number varchar(50) CONSTRAINT est_number_key PRIMARY KEY,
    company varchar(100),
    street varchar(100),
    city varchar(30),
    st varchar(2),
    zip varchar(5),
    phone varchar(14),
    grant_date date,
    activities text,
    dbas text
);

\echo 'Importing meat/poultry data...'
COPY meat_poultry_egg_inspect FROM '/MPI_Directory_by_Establishment_Name.csv'
WITH (FORMAT CSV, HEADER, DELIMITER ',');

CREATE INDEX company_idx ON meat_poultry_egg_inspect (company);

SELECT count(*) AS total_rows FROM meat_poultry_egg_inspect;

-- ============================================================
-- INTERVIEWING THE DATA (finding problems)
-- ============================================================

-- Duplicate addresses
\echo '=== Duplicate addresses ==='
SELECT company, street, city, st, count(*) AS address_count
FROM meat_poultry_egg_inspect
GROUP BY company, street, city, st
HAVING count(*) > 1
ORDER BY company, street, city, st;

-- Missing state codes
\echo '=== Rows with missing state ==='
SELECT est_number, company, city, st, zip
FROM meat_poultry_egg_inspect
WHERE st IS NULL;

-- Inconsistent company names (Armour-Eckrich)
\echo '=== Inconsistent company names ==='
SELECT company, count(*) AS locations
FROM meat_poultry_egg_inspect
WHERE company LIKE 'Armour%'
GROUP BY company;

-- ZIP code length distribution
\echo '=== ZIP length distribution ==='
SELECT length(zip), count(*) AS cnt
FROM meat_poultry_egg_inspect
GROUP BY length(zip)
ORDER BY length(zip);

-- States with short ZIPs
\echo '=== States with short ZIPs ==='
SELECT st, count(*) AS short_zip_count
FROM meat_poultry_egg_inspect
WHERE length(zip) < 5
GROUP BY st
ORDER BY st;

-- ============================================================
-- DEMONSTRATE ALTER TABLE (using a temp table)
-- ============================================================
\echo '=== ALTER TABLE demo ==='
CREATE TEMPORARY TABLE alter_demo (id integer, name varchar(50));
ALTER TABLE alter_demo ADD COLUMN score numeric(5,2);
ALTER TABLE alter_demo ALTER COLUMN name SET DATA TYPE varchar(100);
ALTER TABLE alter_demo ALTER COLUMN id SET NOT NULL;
ALTER TABLE alter_demo ALTER COLUMN id DROP NOT NULL;
ALTER TABLE alter_demo DROP COLUMN score;
DROP TABLE alter_demo;

-- ============================================================
-- CREATE BACKUP TABLE & COLUMN COPY
-- ============================================================
\echo '=== Creating backup table ==='
DROP TABLE IF EXISTS meat_poultry_egg_inspect_backup;
CREATE TABLE meat_poultry_egg_inspect_backup AS
SELECT * FROM meat_poultry_egg_inspect;

-- Confirm backup
SELECT (SELECT count(*) FROM meat_poultry_egg_inspect) AS original,
       (SELECT count(*) FROM meat_poultry_egg_inspect_backup) AS backup;

-- Add an in‑table backup column for state
ALTER TABLE meat_poultry_egg_inspect ADD COLUMN st_copy varchar(2);
UPDATE meat_poultry_egg_inspect SET st_copy = st;

-- ============================================================
-- FIX 1: Fill missing state codes
-- ============================================================
\echo '=== Filling missing states ==='
UPDATE meat_poultry_egg_inspect SET st = 'MN'
WHERE est_number = 'V18677A';

UPDATE meat_poultry_egg_inspect SET st = 'AL'
WHERE est_number = 'M45319+P45319';

UPDATE meat_poultry_egg_inspect SET st = 'WI'
WHERE est_number = 'M263A+P263A+V263A';

-- Verify no NULLs remain
SELECT count(*) AS null_st_remaining FROM meat_poultry_egg_inspect WHERE st IS NULL;

-- ============================================================
-- FIX 2: Standardise Armour-Eckrich company names
-- ============================================================
\echo '=== Standardizing Armour-Eckrich ==='
ALTER TABLE meat_poultry_egg_inspect ADD COLUMN company_standard varchar(100);
UPDATE meat_poultry_egg_inspect SET company_standard = company;

UPDATE meat_poultry_egg_inspect
SET company_standard = 'Armour-Eckrich Meats'
WHERE company LIKE 'Armour%';

SELECT company, company_standard
FROM meat_poultry_egg_inspect
WHERE company LIKE 'Armour%';

-- ============================================================
-- FIX 3: Repair ZIP codes
-- ============================================================
\echo '=== Repairing ZIP codes ==='
ALTER TABLE meat_poultry_egg_inspect ADD COLUMN zip_copy varchar(5);
UPDATE meat_poultry_egg_inspect SET zip_copy = zip;

-- Fix two-digit missing zeros (PR, VI)
UPDATE meat_poultry_egg_inspect
SET zip = '00' || zip
WHERE st IN ('PR','VI') AND length(zip) = 3;

-- Fix one-digit missing zeros (New England states)
UPDATE meat_poultry_egg_inspect
SET zip = '0' || zip
WHERE st IN ('CT','MA','ME','NH','NJ','RI','VT') AND length(zip) = 4;

-- Verify all ZIPs now length 5
SELECT length(zip), count(*) AS cnt
FROM meat_poultry_egg_inspect
GROUP BY length(zip);

-- ============================================================
-- UPDATE ACROSS TABLES (state_regions)
-- ============================================================
\echo '=== Cross-table update demo ==='
DROP TABLE IF EXISTS state_regions;
CREATE TABLE state_regions (
    st varchar(2) CONSTRAINT st_key PRIMARY KEY,
    region varchar(20) NOT NULL
);

INSERT INTO state_regions VALUES
  ('CT','New England'),('ME','New England'),('MA','New England'),
  ('NH','New England'),('RI','New England'),('VT','New England');

ALTER TABLE meat_poultry_egg_inspect ADD COLUMN inspection_date date;

UPDATE meat_poultry_egg_inspect inspect
SET inspection_date = '2019-12-01'
WHERE EXISTS (
    SELECT region
    FROM state_regions sr
    WHERE inspect.st = sr.st AND sr.region = 'New England'
);

SELECT st, inspection_date
FROM meat_poultry_egg_inspect
WHERE st IN ('CT','ME','MA','NH','RI','VT')
GROUP BY st, inspection_date;

-- ============================================================
-- DELETING DATA
-- ============================================================
\echo '=== Deleting rows (PR/VI) ==='
DELETE FROM meat_poultry_egg_inspect
WHERE st IN ('PR','VI');

ALTER TABLE meat_poultry_egg_inspect DROP COLUMN zip_copy;

-- ============================================================
-- TRANSACTION BLOCK
-- ============================================================
\echo '=== Transaction block demo ==='
START TRANSACTION;
UPDATE meat_poultry_egg_inspect
SET company = 'AGRO Merchantss Oakland LLC'
WHERE company = 'AGRO Merchants Oakland, LLC';
SELECT company FROM meat_poultry_egg_inspect WHERE company LIKE 'AGRO%' ORDER BY company;
ROLLBACK;
SELECT company FROM meat_poultry_egg_inspect WHERE company LIKE 'AGRO%' ORDER BY company;

-- ============================================================
-- IMPROVING PERFORMANCE (bulk copy + rename)
-- ============================================================
\echo '=== Efficient table copy with new column ==='
DROP TABLE IF EXISTS meat_poultry_egg_inspect_backup;
CREATE TABLE meat_poultry_egg_inspect_backup AS
SELECT *, '2018-02-07'::date AS reviewed_date
FROM meat_poultry_egg_inspect;

ALTER TABLE meat_poultry_egg_inspect RENAME TO meat_poultry_egg_inspect_temp;
ALTER TABLE meat_poultry_egg_inspect_backup RENAME TO meat_poultry_egg_inspect;
ALTER TABLE meat_poultry_egg_inspect_temp RENAME TO meat_poultry_egg_inspect_backup;

-- ============================================================
-- TRY IT YOURSELF (Meat vs Poultry processing)
-- ============================================================
\echo '=== Try It Yourself: boolean columns ==='
ALTER TABLE meat_poultry_egg_inspect ADD COLUMN meat_processing boolean;
ALTER TABLE meat_poultry_egg_inspect ADD COLUMN poultry_processing boolean;

UPDATE meat_poultry_egg_inspect
SET meat_processing = TRUE
WHERE activities ILIKE '%Meat Processing%';

UPDATE meat_poultry_egg_inspect
SET poultry_processing = TRUE
WHERE activities ILIKE '%Poultry Processing%';

SELECT
    count(*) FILTER (WHERE meat_processing) AS meat_plants,
    count(*) FILTER (WHERE poultry_processing) AS poultry_plants
FROM meat_poultry_egg_inspect;

SELECT count(*) AS both_activities
FROM meat_poultry_egg_inspect
WHERE meat_processing AND poultry_processing;

\echo 'Chapter 9 complete.'