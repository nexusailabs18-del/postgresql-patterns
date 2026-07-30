CREATE DATABASE analysis;
\c analysis
CREATE TABLE teachers (
    id bigserial,
    first_name varchar(25),
    last_name varchar(50),
    school varchar(50),
    hire_date date,
    salary numeric
);
INSERT INTO teachers (first_name,last_name,school,hire_date,salary)
VALUES
 ('Janet', 'Smith', 'F.D. Roosevelt HS', '2011-10-30', 36200),
    ('Lee', 'Reynolds', 'F.D. Roosevelt HS', '1993-05-22', 65000),
    ('Samuel', 'Cole', 'Myers Middle School', '2005-08-01', 43500),
    ('Samantha', 'Bush', 'Myers Middle School', '2011-10-30', 36200),
    ('Betty', 'Diaz', 'Myers Middle School', '2005-08-30', 43500),
    ('Kathleen', 'Roush', 'F.D. Roosevelt HS', '2010-10-22', 38500);
SELECT  last_name, school, hire_date
FROM teachers
WHERE school = 'Myers Middle School';
SELECT DISTINCT school FROM teachers;
SELECT DISTINCT school, salary FROM teachers;

SELECT first_name,last_name,salary
FROM teachers 
ORDER BY salary DESC;

SELECT last_name, school, hire_date
FROM teachers
ORDER BY school ASC, hire_date DESC;

SELECT last_name, school, hire_date
FROM teachers
WHERE school = 'Myers Middle School';

-- 8. WHERE not equal
SELECT school FROM teachers
WHERE school != 'F.D. Roosevelt HS';

-- 9. WHERE less than date
SELECT first_name, last_name, hire_date
FROM teachers
WHERE hire_date < '2000-01-01';

-- 10. WHERE greater than or equal
SELECT first_name, last_name, salary
FROM teachers
WHERE salary >= 43500;

-- 11. WHERE BETWEEN
SELECT first_name, last_name, school, salary
FROM teachers
WHERE salary BETWEEN 40000 AND 65000;

-- 12. LIKE (case‑sensitive) – likely empty
SELECT first_name FROM teachers
WHERE first_name LIKE 'sam%';

-- 13. ILIKE (case‑insensitive)
SELECT first_name FROM teachers
WHERE first_name ILIKE 'sam%';

-- 14. AND
SELECT * FROM teachers
WHERE school = 'Myers Middle School' AND salary < 40000;

-- 15. OR
SELECT * FROM teachers
WHERE last_name = 'Cole' OR last_name = 'Bush';

-- 16. AND with OR and parentheses
SELECT * FROM teachers
WHERE school = 'F.D. Roosevelt HS'
  AND (salary < 38000 OR salary > 40000);

-- 17. Full combination: WHERE + LIKE + ORDER BY
SELECT first_name, last_name, school, hire_date, salary
FROM teachers
WHERE school LIKE '%Roos%'
ORDER BY hire_date DESC;
