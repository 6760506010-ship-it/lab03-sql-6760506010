-- LAB03 PostgreSQL script executed in Dokploy on 2026-12-31.
-- Database: lab03_6760506010. Run once on a new database.
CREATE SCHEMA IF NOT EXISTS lab03;
SET search_path=lab03;

CREATE TABLE students (
  id int PRIMARY KEY,
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  email text NOT NULL UNIQUE,
  year int NOT NULL CHECK (year BETWEEN 1 AND 8)
);
CREATE TABLE courses (
  id int PRIMARY KEY,
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  credits int NOT NULL CHECK (credits BETWEEN 1 AND 6)
);
CREATE TABLE enrollments (
  id int PRIMARY KEY,
  student_id int NOT NULL REFERENCES students(id) ON DELETE CASCADE,
  course_id int NOT NULL REFERENCES courses(id),
  semester text NOT NULL,
  grade text CHECK (grade IN ('A','B','C','D','F')),
  UNIQUE (student_id,course_id,semester)
);
CREATE TABLE query_bench (
  id int PRIMARY KEY,
  event_code int NOT NULL,
  payload text
);

INSERT INTO students
SELECT g,'S'||g,'Student '||g,'s'||g||'@example.edu',2
FROM generate_series(1,10) g;
INSERT INTO courses
SELECT g,'CPE'||g,'Course '||g,3
FROM generate_series(1,10) g;
INSERT INTO enrollments
SELECT g,(g-1)%10+1,(g-1)%10+1,
       CASE WHEN g<=10 THEN '1/2026' ELSE '2/2026' END,'A'
FROM generate_series(1,20) g;
INSERT INTO query_bench
SELECT g,g,repeat(md5(g::text),10)
FROM generate_series(1,1000) g;
ANALYZE query_bench;

CREATE VIEW enrollment_details AS
SELECT s.code,s.name,c.code AS course,c.name AS course_name,e.semester,e.grade
FROM students s
JOIN enrollments e ON e.student_id=s.id
JOIN courses c ON c.id=e.course_id;

UPDATE students SET code='6760506010',name='Abdulrofar' WHERE id=1;
SELECT (SELECT count(*) FROM students) AS students,
       (SELECT count(*) FROM courses) AS courses,
       (SELECT count(*) FROM enrollments) AS enrollments,
       (SELECT count(*) FROM query_bench) AS benchmark;
