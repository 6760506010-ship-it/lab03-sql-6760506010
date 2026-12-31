-- LAB03 evidence commands. Run sections separately in psql.
SET search_path=lab03;

-- Three independent constraint violations, confirmed in Dokploy psql.
INSERT INTO enrollments VALUES (21,999,1,'1/2026','A');
INSERT INTO students VALUES (11,'S2','Duplicate','u11@example.edu',2);
INSERT INTO students VALUES (11,'S11','Bad','u11@example.edu',9);

-- CRUD on a temporary row.
INSERT INTO students VALUES (11,'S11','Temporary','u11@example.edu',2);
SELECT * FROM students WHERE id=11;
UPDATE students SET name='Updated' WHERE id=11;
SELECT * FROM students WHERE id=11;
DELETE FROM students WHERE id=11;
SELECT * FROM students WHERE id=11;

-- Transaction: observe value inside transaction and after rollback.
SELECT code,name FROM students WHERE id=1;
BEGIN;
UPDATE students SET name='Changed' WHERE id=1;
SELECT code,name FROM students WHERE id=1;
ROLLBACK;
SELECT code,name FROM students WHERE id=1;

-- One committed transaction.
BEGIN;
INSERT INTO students VALUES (12,'S12','Committed','u12@example.edu',2);
COMMIT;
SELECT * FROM students WHERE id=12;
DELETE FROM students WHERE id=12;

-- Three-table INNER JOIN and LEFT JOIN.
SELECT s.code,s.name,c.code AS course,e.grade
FROM students s JOIN enrollments e ON e.student_id=s.id
JOIN courses c ON c.id=e.course_id ORDER BY s.id LIMIT 3;
INSERT INTO students VALUES (13,'S13','No Enrollment','u13@example.edu',2);
SELECT s.code,c.code AS course,e.grade
FROM students s LEFT JOIN enrollments e ON e.student_id=s.id
LEFT JOIN courses c ON c.id=e.course_id WHERE s.id=13;
DELETE FROM students WHERE id=13;

-- GROUP BY / HAVING, CTE, VIEW.
SELECT student_id,count(*) AS n FROM enrollments
GROUP BY student_id HAVING count(*)>=2 ORDER BY student_id LIMIT 1;
WITH t AS (SELECT course_id,count(*) AS n FROM enrollments GROUP BY course_id)
SELECT * FROM t WHERE n>=2 ORDER BY course_id LIMIT 2;
SELECT code,course,grade FROM enrollment_details
WHERE code='6760506010' LIMIT 1;

-- Take the first EXPLAIN before creating the index.
EXPLAIN ANALYZE SELECT * FROM query_bench WHERE event_code=777;
CREATE INDEX idx_query_bench_event_code ON query_bench(event_code);
ANALYZE query_bench;
EXPLAIN ANALYZE SELECT * FROM query_bench WHERE event_code=777;
EXPLAIN ANALYZE SELECT * FROM query_bench WHERE event_code+0=777;
