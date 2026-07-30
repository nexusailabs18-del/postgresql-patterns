\c analysis

DROP TABLE IF EXISTS natural_key_example CASCADE;
DROP TABLE IF EXISTS natural_key_composite_example CASCADE;
DROP TABLE IF EXISTS surrogate_key_example CASCADE;
DROP TABLE IF EXISTS registrations CASCADE;
DROP TABLE IF EXISTS licenses CASCADE;
DROP TABLE IF EXISTS check_constraint_example CASCADE;
DROP TABLE IF EXISTS unique_constraint_example CASCADE;
DROP TABLE IF EXISTS not_null_example CASCADE;
DROP TABLE IF EXISTS index_demo CASCADE;
DROP TABLE IF EXISTS songs CASCADE;
DROP TABLE IF EXISTS albums CASCADE;



-- Clean start
DROP TABLE IF EXISTS natural_key_example, natural_key_composite_example,
    surrogate_key_example, registrations, licenses,
    check_constraint_example, unique_constraint_example,
    not_null_example, index_demo, songs, albums CASCADE;

-- 1. Natural key (column constraint)
CREATE TABLE natural_key_example (
    license_id varchar(10) CONSTRAINT license_key PRIMARY KEY,
    first_name varchar(50),
    last_name varchar(50)
);
INSERT INTO natural_key_example VALUES ('T229901', 'Lynn', 'Malero');

-- 2. Natural key (table constraint)
DROP TABLE IF EXISTS natural_key_example;
CREATE TABLE natural_key_example (
    license_id varchar(10),
    first_name varchar(50),
    last_name varchar(50),
    CONSTRAINT license_key PRIMARY KEY (license_id)
);

-- 3. Composite primary key
CREATE TABLE natural_key_composite_example (
    student_id varchar(10),
    school_day date,
    present boolean,
    CONSTRAINT student_key PRIMARY KEY (student_id, school_day)
);
INSERT INTO natural_key_composite_example VALUES
    ('775', '2017-01-22', TRUE),
    ('775', '2017-01-23', TRUE);

-- 4. Surrogate key
CREATE TABLE surrogate_key_example (
    order_number bigserial,
    product_name varchar(50),
    order_date date,
    CONSTRAINT order_key PRIMARY KEY (order_number)
);
INSERT INTO surrogate_key_example (product_name, order_date) VALUES
    ('Beachball Polish', '2015-03-17'),
    ('Wrinkle De-Atomizer', '2017-05-22'),
    ('Flux Capacitor', '1985-10-26');
SELECT * FROM surrogate_key_example;

-- 5. Foreign key with CASCADE
CREATE TABLE licenses (
    license_id varchar(10),
    first_name varchar(50),
    last_name varchar(50),
    CONSTRAINT licenses_key PRIMARY KEY (license_id)
);
CREATE TABLE registrations (
    registration_id varchar(10),
    registration_date date,
    license_id varchar(10) REFERENCES licenses(license_id) ON DELETE CASCADE,
    CONSTRAINT registration_key PRIMARY KEY (registration_id, license_id)
);
INSERT INTO licenses VALUES ('T229901', 'Lynn', 'Malero');
INSERT INTO registrations VALUES ('A203391', '2017-03-17', 'T229901');
DELETE FROM licenses WHERE license_id = 'T229901';
SELECT * FROM registrations;   -- should be empty

-- 6. CHECK constraint
CREATE TABLE check_constraint_example (
    user_id bigserial,
    user_role varchar(50),
    salary integer,
    CONSTRAINT user_id_key PRIMARY KEY (user_id),
    CONSTRAINT check_role_in_list CHECK (user_role IN ('Admin', 'Staff')),
    CONSTRAINT check_salary_not_zero CHECK (salary > 0)
);
INSERT INTO check_constraint_example (user_role, salary) VALUES ('Admin', 50000);
INSERT INTO check_constraint_example (user_role, salary) VALUES ('Staff', 30000);

-- 7. UNIQUE constraint
CREATE TABLE unique_constraint_example (
    contact_id bigserial CONSTRAINT contact_id_key PRIMARY KEY,
    first_name varchar(50),
    last_name varchar(50),
    email varchar(200),
    CONSTRAINT email_unique UNIQUE (email)
);
INSERT INTO unique_constraint_example (first_name, last_name, email) VALUES
    ('Samantha', 'Lee', 'slee@example.org'),
    ('Betty', 'Diaz', 'bdiaz@example.org');

-- 8. NOT NULL
CREATE TABLE not_null_example (
    student_id bigserial,
    first_name varchar(50) NOT NULL,
    last_name varchar(50) NOT NULL,
    CONSTRAINT student_id_key PRIMARY KEY (student_id)
);
ALTER TABLE not_null_example DROP CONSTRAINT student_id_key;
ALTER TABLE not_null_example ADD CONSTRAINT student_id_key PRIMARY KEY (student_id);
ALTER TABLE not_null_example ALTER COLUMN first_name DROP NOT NULL;
ALTER TABLE not_null_example ALTER COLUMN first_name SET NOT NULL;

-- 9. Index demo
CREATE TABLE index_demo (
    id bigserial PRIMARY KEY,
    street varchar(50)
);
INSERT INTO index_demo (street) SELECT 'SELECT_' || generate_series(1,100000);
EXPLAIN ANALYZE SELECT * FROM index_demo WHERE street = 'SELECT_77777';
CREATE INDEX  idx_street ON index_demo (street);
EXPLAIN ANALYZE SELECT * FROM index_demo WHERE street = 'SELECT_77777';
DROP TABLE index_demo;

-- 10. Albums & Songs (with extra indexes)
CREATE TABLE albums (
    album_id bigserial,
    album_catalog_code varchar(100) NOT NULL,
    album_title text NOT NULL,
    album_artist text NOT NULL,
    album_release_date date,
    album_genre varchar(40),
    album_description text,
    CONSTRAINT albums_key PRIMARY KEY (album_id),
    CONSTRAINT code_unique UNIQUE (album_catalog_code)
);
CREATE TABLE songs (
    song_id bigserial,
    song_title text NOT NULL,
    song_artist text NOT NULL,
    album_id bigint REFERENCES albums (album_id) ON DELETE CASCADE,
    CONSTRAINT songs_key PRIMARY KEY (song_id)
);
CREATE INDEX idx_album_genre ON albums (album_genre);
CREATE INDEX idx_song_title ON songs (song_title);
CREATE INDEX idx_songs_album_id ON songs (album_id);

INSERT INTO albums (album_catalog_code, album_title, album_artist, album_release_date, album_genre) VALUES
    ('LP-001', 'Abbey Road', 'The Beatles', '1969-09-26', 'Rock'),
    ('LP-002', 'Thriller', 'Michael Jackson', '1982-11-30', 'Pop'),
    ('LP-003', 'Kind of Blue', 'Miles Davis', '1959-08-17', 'Jazz');
INSERT INTO songs (song_title, song_artist, album_id) VALUES
    ('Come Together', 'The Beatles', 1),
    ('Something', 'The Beatles', 1),
    ('Here Comes the Sun', 'The Beatles', 1),
    ('Thriller', 'Michael Jackson', 2),
    ('Beat It', 'Michael Jackson', 2),
    ('So What', 'Miles Davis', 3),
    ('Freddie Freeloader', 'Miles Davis', 3);

-- Demonstrate constraints and cascade
SELECT a.album_title, a.album_artist, s.song_title, s.song_artist
FROM albums a JOIN songs s ON a.album_id = s.album_id
ORDER BY a.album_title, s.song_title;

-- Unique violation (will error)
INSERT INTO albums (album_catalog_code, album_title, album_artist)
VALUES ('LP-001', 'Duplicate Code Test', 'Test Artist');

-- Foreign key violation (will error)
INSERT INTO songs (song_title, song_artist, album_id)
VALUES ('Ghost Song', 'Unknown Artist', 999);

-- Cascade delete
SELECT count(*) AS songs_before_delete FROM songs WHERE album_id = 1;
DELETE FROM albums WHERE album_id = 1;
SELECT count(*) AS songs_after_delete FROM songs WHERE album_id = 1;

-- Index usage
EXPLAIN ANALYZE SELECT * FROM albums WHERE album_genre = 'Jazz';
EXPLAIN ANALYZE SELECT * FROM songs WHERE song_title = 'Beat It';
EXPLAIN ANALYZE SELECT a.album_title, s.song_title
FROM albums a JOIN songs s ON a.album_id = s.album_id
WHERE a.album_genre = 'Rock';

\echo 'Chapter 7 clean script completed.'