\c analysis
CREATE TABLE char_data_types(
    varchar_column varchar(10),
    char_column char(10),
    text_column text
);

INSERT INTO char_data_types
VALUES
    ('abc', 'abc', 'abc'),
    ('defghi', 'defghi', 'defghi');

-- See how char pads with spaces
SELECT * FROM char_data_types;

CREATE TABLE number_data_types (
    numeric_column numeric(20,5),
    real_column real,
    double_column double precision
);
 
INSERT INTO number_data_types 
VALUES
    (.7, .7, .7),
    (2.13579, 2.13579, 2.13579),
    (2.1357987654, 2.1357987654, 2.1357987654);

SELECT * FROM number_data_types;

SELECT 
    numeric_column * 10000000 AS "Fixed",
    real_column * 10000000 AS "Float"
    
FROM number_data_types
WHERE numeric_column = .7;

CREATE TABLE date_time_types (
    timestamp_column timestamp with time zone,
    interval_column interval
);

INSERT INTO date_time_types
VALUES
    ('2018-12-31 01:00 EST', '2 days'),
    ('2018-12-31 01:00 -8', '1 month'),
    ('2018-12-31 01:00 Australia/Melbourne', '1 century'),
    (now(), '1 week');

SELECT * FROM date_time_types;

-- Interval calculation
SELECT
    timestamp_column,
    interval_column,
    timestamp_column - interval_column AS new_date
FROM date_time_types;

-- =============================================
-- 4. CAST() FUNCTION & SHORTHAND
-- =============================================
-- a) timestamp -> varchar (first 10 chars = date only)
SELECT timestamp_column, CAST(timestamp_column AS varchar(10))
FROM date_time_types;

SELECT numberic_column,
              CAST(numeric_column AS integer)
              CAST(numeric_column AS varchar(6))
FROM number_data_types;

SELECT timestamp_column::varchar(10) FROM date_time_types;

