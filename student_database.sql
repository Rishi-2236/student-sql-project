-- student_database.sql
-- Single-file Student Database Management System
-- Works in MySQL. Save as student_database.sql and run in MySQL client or in tools like phpMyAdmin/HeidiSQL/Workbench.
-- NOTE: If you already have a database named student_management, adjust or remove the DROP statement.

-- -------------------------------
-- 0. Clean up existing database (optional)
-- -------------------------------
DROP DATABASE IF EXISTS student_management;
CREATE DATABASE student_management;
USE student_management;

-- -------------------------------
-- 1. Tables
-- -------------------------------

-- Students table
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT,
    department VARCHAR(50),
    email VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Courses table
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT DEFAULT 3,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Enrollments table (many-to-many: students <-> courses)
CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    grade CHAR(2),
    enrolled_on DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
    UNIQUE (student_id, course_id)
);

-- -------------------------------
-- 2. Sample data (inserts)
-- -------------------------------
INSERT INTO students (name, age, department, email) VALUES
('Riya Sharma', 20, 'Computer Science', 'riya.sharma@example.com'),
('Amit Patel', 21, 'Mechanical', 'amit.patel@example.com'),
('Sneha Das', 19, 'Electronics', 'sneha.das@example.com'),
('Rahul Verma', 22, 'Computer Science', 'rahul.verma@example.com'),
('Priya Nair', 20, 'Civil', 'priya.nair@example.com');

INSERT INTO courses (course_name, credits) VALUES
('Database Management', 4),
('Java Programming', 3),
('Physics', 4),
('Discrete Mathematics', 3),
('Web Development', 3);

-- Enroll students in courses
INSERT INTO enrollments (student_id, course_id, grade) VALUES
(1, 1, 'A'),
(1, 2, 'B'),
(2, 3, 'A'),
(3, 1, 'B'),
(4, 1, 'A'),
(4, 4, 'A'),
(5, 5, 'B');

-- -------------------------------
-- 3. Useful views & helper objects
-- -------------------------------

-- View: Student course summary (student + enrolled courses + grade)
CREATE OR REPLACE VIEW student_course_view AS
SELECT s.student_id, s.name AS student_name, s.department, c.course_id, c.course_name, e.grade, e.enrolled_on
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id;

-- -------------------------------
-- 4. Example queries (you can run these to explore)
-- -------------------------------

-- 4.1: See all students
SELECT * FROM students;

-- 4.2: See all courses
SELECT * FROM courses;

-- 4.3: See all enrollments with student & course names
SELECT e.enrollment_id, s.name AS student, c.course_name, e.grade, e.enrolled_on
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY s.student_id, c.course_id;

-- 4.4: Use the view
SELECT * FROM student_course_view ORDER BY student_id;

-- 4.5: Count students per department
SELECT department, COUNT(*) AS total_students
FROM students
GROUP BY department;

-- 4.6: Average age of students
SELECT AVG(age) AS avg_age FROM students;

-- 4.7: Top performing students (any 'A' grade)
SELECT DISTINCT s.student_id, s.name, s.email
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
WHERE e.grade = 'A';

-- 4.8: Courses with enrollment counts
SELECT c.course_id, c.course_name, COUNT(e.enrollment_id) AS enrolled_students
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
ORDER BY enrolled_students DESC;

-- 4.9: Student transcript (grades for a specific student — change student_id)
SELECT s.student_id, s.name, c.course_name, e.grade
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE s.student_id = 1;

-- 4.10: Add a new student (example)
-- INSERT INTO students (name, age, department, email) VALUES ('New Student', 18, 'IT', 'new@student.com');

-- 4.11: Enroll a student in a course (example)
-- INSERT INTO enrollments (student_id, course_id, grade) VALUES (6, 2, NULL);

-- -------------------------------
-- 5. Transactions example (atomic enroll + optional grade)
-- -------------------------------
-- START TRANSACTION;
-- INSERT INTO students (name, age, department, email) VALUES ('Transaction Student', 23, 'CS', 'tx@student.com');
-- SET @new_student_id = LAST_INSERT_ID();
-- INSERT INTO enrollments (student_id, course_id, grade) VALUES (@new_student_id, 1, 'B');
-- COMMIT;

-- -------------------------------
-- 6. Cleanup examples
-- -------------------------------
-- To drop the view:
-- DROP VIEW IF EXISTS student_course_view;
-- To drop the whole DB (be careful):
-- DROP DATABASE IF EXISTS student_management;

-- End of file
