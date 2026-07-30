CREATE DATABASE zoo;
\c zoo
CREATE TABLE animals (
    specification bigserial,
    animal_name varchar(20),
    legs varchar(1),
    ears varchar(1),
    sound varchar(10)
);
INSERT INTO animals (animal_name, legs, ears, sound)
VALUES
    ('Lion', '4', '2', 'Roar'),
    ('Elephant', '4', '2', 'Trumpet'),
    ('Kangaroo', '2', '2', 'Chirp'),
    ('Snake', '0', '0', 'Hiss'),
    ('Frog', '4', '2', 'Croak');
SELECT * FROM animals;