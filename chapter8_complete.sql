\c analysis

-- Clean start
DROP TABLE IF EXISTS pls_fy2014_pupld14a CASCADE;
DROP TABLE IF EXISTS pls_fy2009_pupld09a CASCADE;

-- ============================================================
-- 2014 TABLE (MASTER fixed)
-- ============================================================
CREATE TABLE pls_fy2014_pupld14a (
    STABR varchar(2) NOT NULL,
    FSCSKEY varchar(6) CONSTRAINT fscskey2014_key PRIMARY KEY,
    LIBID varchar(20) NOT NULL,
    LIBNAME varchar(100) NOT NULL,
    OBEREG varchar(2) NOT NULL,
    RSTATUS integer NOT NULL,
    STATSTRU varchar(2) NOT NULL,
    STATNAME varchar(2) NOT NULL,
    STATADDR varchar(2) NOT NULL,
    LONGITUD numeric(9,6),
    LATITUDE numeric(9,6),
    FIPSST varchar(2) NOT NULL,
    FIPSCO varchar(3) NOT NULL,
    ADDRESS varchar(35) NOT NULL,
    CITY varchar(20) NOT NULL,
    ZIP varchar(5) NOT NULL,
    ZIP4 varchar(4) NOT NULL,
    CNTY varchar(20) NOT NULL,
    PHONE varchar(10) NOT NULL,
    C_RELATN varchar(2) NOT NULL,
    C_LEGBAS varchar(2) NOT NULL,
    C_ADMIN varchar(2) NOT NULL,
    GEOCODE varchar(5) NOT NULL,
    LSABOUND varchar(2) NOT NULL,
    STARTDAT varchar(10),
    ENDDATE varchar(10),
    POPU_LSA integer NOT NULL,
    CENTLIB integer NOT NULL,
    BRANLIB integer NOT NULL,
    BKMOB integer NOT NULL,
    MASTER numeric(10,2) NOT NULL,
    LIBRARIA numeric(10,2) NOT NULL,
    TOTSTAFF numeric(10,2) NOT NULL,
    LOCGVT integer NOT NULL,
    STGVT integer NOT NULL,
    FEDGVT integer NOT NULL,
    TOTINCM integer NOT NULL,
    SALARIES integer,
    BENEFIT integer,
    STAFFEXP integer,
    PRMATEXP integer,
    ELMATEXP integer,
    TOTEXPCO integer NOT NULL,
    TOTOPEXP integer NOT NULL,
    LCAP_REV integer NOT NULL,
    SCAP_REV integer NOT NULL,
    FCAP_REV integer NOT NULL,
    CAP_REV integer NOT NULL,
    CAPITAL integer NOT NULL,
    BKVOL integer NOT NULL,
    EBOOK numeric(10,2) NOT NULL,          -- changed to numeric (may contain decimals)
    AUDIO_PH numeric(10,2) NOT NULL,       -- changed to numeric
    AUDIO_DL numeric(10,2) NOT NULL,       -- changed to numeric (the one that errored)
    VIDEO_PH numeric(10,2) NOT NULL,       -- changed to numeric
    VIDEO_DL numeric(10,2) NOT NULL,       -- changed to numeric
    DATABASE numeric(10,2) NOT NULL,       -- changed to numeric (to be safe)
    SUBSCRIP numeric(10,2) NOT NULL,       -- changed to numeric
    HRS_OPEN integer NOT NULL,
    VISITS integer NOT NULL,
    REFERENC integer NOT NULL,
    REGBOR integer NOT NULL,
    TOTCIR integer NOT NULL,
    KIDCIRCL integer NOT NULL,
    ELMATCIR integer NOT NULL,
    LOANTO integer NOT NULL,
    LOANFM integer NOT NULL,
    TOTPRO integer NOT NULL,
    TOTATTEN integer NOT NULL,
    GPTERMS integer NOT NULL,
    PITUSR integer NOT NULL,
    WIFISESS integer NOT NULL,
    YR_SUB integer NOT NULL
);


CREATE INDEX libname2014_idx ON pls_fy2014_pupld14a (LIBNAME);
CREATE INDEX stabr2014_idx ON pls_fy2014_pupld14a (STABR);
CREATE INDEX city2014_idx ON pls_fy2014_pupld14a (CITY);
CREATE INDEX visits2014_idx ON pls_fy2014_pupld14a (VISITS);

-- ============================================================
-- 2009 TABLE (MASTER fixed)
-- ============================================================
CREATE TABLE pls_fy2009_pupld09a (
    STABR varchar(2) NOT NULL,
    FSCSKEY varchar(6) CONSTRAINT fscskey2009_key PRIMARY KEY,
    LIBID varchar(20) NOT NULL,
    LIBNAME varchar(100) NOT NULL,
    ADDRESS varchar(35) NOT NULL,
    CITY varchar(20) NOT NULL,
    ZIP varchar(5) NOT NULL,
    ZIP4 varchar(4) NOT NULL,
    CNTY varchar(20) NOT NULL,
    PHONE varchar(10) NOT NULL,
    C_RELATN varchar(2) NOT NULL,
    C_LEGBAS varchar(2) NOT NULL,
    C_ADMIN varchar(2) NOT NULL,
    GEOCODE varchar(5) NOT NULL,
    LSABOUND varchar(2) NOT NULL,
    STARTDAT varchar(10),
    ENDDATE varchar(10),
    POPU_LSA integer NOT NULL,
    CENTLIB integer NOT NULL,
    BRANLIB integer NOT NULL,
    BKMOB integer NOT NULL,
    MASTER numeric(10,2) NOT NULL,         -- ← changed to numeric
    LIBRARIA numeric(10,2) NOT NULL,
    TOTSTAFF numeric(10,2) NOT NULL,
    LOCGVT integer NOT NULL,
    STGVT integer NOT NULL,
    FEDGVT integer NOT NULL,
    TOTINCM integer NOT NULL,
    SALARIES integer,
    BENEFIT integer,
    STAFFEXP integer,
    PRMATEXP integer,
    ELMATEXP integer,
    TOTEXPCO integer NOT NULL,
    TOTOPEXP integer NOT NULL,
    LCAP_REV integer NOT NULL,
    SCAP_REV integer NOT NULL,
    FCAP_REV integer NOT NULL,
    CAP_REV integer NOT NULL,
    CAPITAL integer NOT NULL,
    BKVOL integer NOT NULL,
    EBOOK integer NOT NULL,
    AUDIO integer NOT NULL,
    VIDEO integer NOT NULL,
    DATABASE integer NOT NULL,
    SUBSCRIP integer NOT NULL,
    HRS_OPEN integer NOT NULL,
    VISITS integer NOT NULL,
    REFERENC integer NOT NULL,
    REGBOR integer NOT NULL,
    TOTCIR integer NOT NULL,
    KIDCIRCL integer NOT NULL,
    LOANTO integer NOT NULL,
    LOANFM integer NOT NULL,
    TOTPRO integer NOT NULL,
    TOTATTEN integer NOT NULL,
    GPTERMS integer NOT NULL,
    PITUSR integer NOT NULL,
    YR_SUB integer NOT NULL,
    OBEREG varchar(2) NOT NULL,
    RSTATUS integer NOT NULL,
    STATSTRU varchar(2) NOT NULL,
    STATNAME varchar(2) NOT NULL,
    STATADDR varchar(2) NOT NULL,
    LONGITUD numeric(9,6),
    LATITUDE numeric(9,6),
    FIPSST varchar(2) NOT NULL,
    FIPSCO varchar(3) NOT NULL
);

CREATE INDEX libname2009_idx ON pls_fy2009_pupld09a (LIBNAME);
CREATE INDEX stabr2009_idx ON pls_fy2009_pupld09a (STABR);
CREATE INDEX city2009_idx ON pls_fy2009_pupld09a (CITY);
CREATE INDEX visits2009_idx ON pls_fy2009_pupld09a (VISITS);

-- ============================================================
-- IMPORT THE DATA
-- ============================================================
\echo 'Importing 2014 library data...'
COPY pls_fy2014_pupld14a FROM '/pls_fy2014_pupld14a.csv'
WITH (FORMAT CSV, HEADER);

\echo 'Importing 2009 library data...'
COPY pls_fy2009_pupld09a FROM '/pls_fy2009_pupld09a.csv'
WITH (FORMAT CSV, HEADER);

-- Verify row counts
SELECT count(*) AS "2014 row count" FROM pls_fy2014_pupld14a;
SELECT count(*) AS "2009 row count" FROM pls_fy2009_pupld09a;

SELECT count(salaries) FROM  pls_fy2014_pupld14a;
SELECT count(DISTINCT libname) FROM  pls_fy2014_pupld14a;

SELECT max(visits), min(visits) FROM  pls_fy2014_pupld14a WHERE visits >= 0 ;
SELECT stabr FROM pls_fy2014_pupld14a GROUP BY stabr ORDER BY stabr LIMIT 20;
SELECT city, stabr
FROM pls_fy2014_pupld14a
GROUP BY city, stabr
ORDER BY city, stabr
LIMIT 30;

SELECT sum(visits) AS visits_2014 FROM pls_fy2014_pupld14a WHERE visits >= 0;
SELECT sum(visits) AS visits_2009 FROM pls_fy2009_pupld09a WHERE visits >= 0;

SELECT sum(pls14.visits) AS  visits_2014,
       sum(pls09.visits) AS visits_2009
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.visits >= 0 AND pls09.visits >= 0;

SELECT pls14.stabr,
       sum(pls14.visits) AS visits_2014,
       sum(pls09.visits) AS visits_2009,
       round( (CAST(sum(pls14.visits) AS decimal(10,1)) - sum(pls09.visits)) /
              sum(pls09.visits) * 100, 2 ) AS pct_change
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.visits >= 0 AND pls09.visits >= 0
GROUP BY pls14.stabr
ORDER BY pct_change DESC;

SELECT pls14.stabr,
       sum(pls14.visits) AS visits_2014,
       sum(pls09.visits) AS visits_2009,
       round( (CAST(sum(pls14.visits) AS decimal(10,1)) - sum(pls09.visits)) /
              sum(pls09.visits) * 100, 2 ) AS pct_change
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.visits >= 0 AND pls09.visits >= 0
GROUP BY pls14.stabr
HAVING sum(pls14.visits) > 50000000
ORDER BY pct_change DESC;

SELECT pls14.stabr,
       sum(pls14.gpterms) AS computers_2014,
       sum(pls09.gpterms) AS computers_2009,
       round( (CAST(sum(pls14.gpterms) AS decimal(10,1)) - sum(pls09.gpterms)) /
              sum(pls09.gpterms) * 100, 2 ) AS pct_change
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.gpterms >= 0 AND pls09.gpterms >= 0
GROUP BY pls14.stabr
ORDER BY pct_change DESC;

SELECT pls14.stabr,
       sum(pls14.gpterms) AS computers_2014,
       sum(pls09.gpterms) AS computers_2009,
       round( (CAST(sum(pls14.gpterms) AS decimal(10,1)) - sum(pls09.gpterms)) /
              sum(pls09.gpterms) * 100, 2 ) AS pct_change
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.gpterms >= 0 AND pls09.gpterms >= 0
GROUP BY pls14.stabr
ORDER BY pct_change DESC;

 SELECT pls14.obereg,
       sum(pls14.visits) AS visits_2014,
       sum(pls09.visits) AS visits_2009,
       round( (CAST(sum(pls14.visits) AS decimal(10,1)) - sum(pls09.visits)) /
              sum(pls09.visits) * 100, 2 ) AS pct_change
FROM pls_fy2014_pupld14a pls14
JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.visits >= 0 AND pls09.visits >= 0
GROUP BY pls14.obereg
ORDER BY pct_change DESC;

SELECT pls14.fscskey, pls14.libname, pls09.fscskey, pls09.libname
FROM pls_fy2014_pupld14a pls14
FULL OUTER JOIN pls_fy2009_pupld09a pls09 ON pls14.fscskey = pls09.fscskey
WHERE pls14.fscskey IS NULL OR pls09.fscskey IS NULL;


            
