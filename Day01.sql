CREATE DATABASE IF NOT EXISTS edu_pro;
USE edu_pro;

DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS teachers;

CREATE TABLE teachers (
    teacher_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL CHECK (salary > 0)
);

CREATE TABLE courses (
    course_id VARCHAR(5) PRIMARY KEY NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    teacher_id VARCHAR(5),
    credits INT NOT NULL CHECK (credits > 0),
    tuition_fee DECIMAL(10,2) NOT NULL CHECK (tuition_fee > 0),
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL
);

CREATE TABLE enrollments (
    enrollment_id VARCHAR(5) PRIMARY KEY NOT NULL,
    student_id VARCHAR(5) NOT NULL,
    course_id VARCHAR(5) NOT NULL,
    date DATE NOT NULL,
    score DECIMAL(4,2) NULL CHECK (score >= 0 AND score <= 10),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

INSERT INTO teachers (teacher_id, full_name, salary) VALUES
('T001', 'Nguyen Van An', 15000000),
('T002', 'Tran Thi Bich', 18000000),
('T003', 'Le Quoc Hung', 20000000);

INSERT INTO courses (course_id, course_name, teacher_id, credits, tuition_fee) VALUES
('C001', 'IT Fundamentals', 'T001', 3, 2500000),
('C002', 'Advanced IT', 'T001', 4, 3200000),
('C003', 'Database Systems', 'T002', 3, 2800000),
('C004', 'Web Development', 'T002', 4, 3500000),
('C005', 'Business English', 'T003', 2, 2200000),
('C006', 'Graphic Design', NULL, 3, 2700000);

INSERT INTO students (student_id, full_name, date_of_birth, gender) VALUES
('SV001', 'Pham Minh Tuan', '2003-05-12', 'Male'),
('SV002', 'Nguyen Thu Ha', '2004-08-21', 'Female'),
('SV003', 'Le Hoang Nam', '2002-11-30', 'Male'),
('SV004', 'Tran Ngoc Anh', '2003-03-15', 'Female'),
('SV005', 'Vu Thanh Dat', '2004-07-19', 'Male'),
('SV006', 'Do Mai Linh', '2003-09-25', 'Female'),
('SV007', 'Bui Gia Huy', '2002-12-10', 'Male'),
('SV008', 'Phan Kim Ngan', '2004-04-05', 'Female'),
('SV009', 'Dang Quoc Bao', '2003-06-17', 'Male'),
('SV010', 'Hoang Yen Nhi', '2004-10-28', 'Female');

INSERT INTO enrollments (enrollment_id, student_id, course_id, date, score) VALUES
('E001', 'SV001', 'C001', '2026-04-01', 8.5),
('E002', 'SV002', 'C001', '2026-04-02', 7.8),
('E003', 'SV003', 'C002', '2026-04-03', 9.0),
('E004', 'SV004', 'C002', '2026-04-04', 6.5),
('E005', 'SV005', 'C003', '2026-04-05', 8.0),
('E006', 'SV006', 'C003', '2026-04-06', 7.2),
('E007', 'SV007', 'C004', '2026-04-07', 9.3),
('E008', 'SV008', 'C004', '2026-04-08', 8.7),
('E009', 'SV009', 'C005', '2026-04-09', 7.9),
('E010', 'SV010', 'C005', '2026-04-10', 8.1),
('E011', 'SV001', 'C006', '2026-04-11', 6.8),
('E012', 'SV002', 'C006', '2026-04-12', 7.4),
('E013', 'SV003', 'C003', '2026-04-13', 8.9),
('E014', 'SV004', 'C001', '2026-04-14', NULL),
('E015', 'SV005', 'C002', '2026-04-15', NULL);

UPDATE teachers t
JOIN courses c
ON t.teacher_id = c.teacher_id
SET t.salary = t.salary * 1.10
WHERE c.course_name LIKE '%IT%';

SELECT
    c.course_id,
    c.course_name,
    c.teacher_id,
    t.full_name AS teacher_name
FROM courses c
LEFT JOIN teachers t
ON c.teacher_id = t.teacher_id;

SELECT
    student_id,
    full_name,
    date_of_birth,
    gender
FROM students
WHERE YEAR(date_of_birth) = 2005;

SELECT
    s.student_id,
    s.full_name,
    c.course_id,
    c.course_name,
    e.score
FROM enrollments e
JOIN students s
ON e.student_id = s.student_id
JOIN courses c
ON e.course_id = c.course_id
WHERE c.course_name = 'Web Development'
ORDER BY e.score DESC;

SELECT
    s.student_id,
    s.full_name,
    c.course_id,
    c.course_name,
    t.teacher_id,
    t.full_name AS teacher_name
FROM enrollments e
JOIN students s
ON e.student_id = s.student_id
JOIN courses c
ON e.course_id = c.course_id
LEFT JOIN teachers t
ON c.teacher_id = t.teacher_id;

SELECT
    t.teacher_id,
    t.full_name,
    COUNT(c.course_id) AS total_courses
FROM teachers t
LEFT JOIN courses c
ON t.teacher_id = c.teacher_id
GROUP BY t.teacher_id, t.full_name;

SELECT
    c.course_id,
    c.course_name,
    c.tuition_fee * COUNT(e.student_id) AS total_revenue
FROM courses c
LEFT JOIN enrollments e
ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name, c.tuition_fee;

SELECT
    s.student_id,
    s.full_name,
    COUNT(e.course_id) AS total_courses
FROM students s
JOIN enrollments e
ON s.student_id = e.student_id
GROUP BY s.student_id, s.full_name
HAVING COUNT(e.course_id) >= 3;

SELECT
    c.course_id,
    c.course_name,
    AVG(e.score) AS average_score
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
WHERE e.score IS NOT NULL
GROUP BY c.course_id, c.course_name
HAVING AVG(e.score) < 5.0;

SELECT
    student_id,
    full_name,
    date_of_birth,
    gender
FROM students
WHERE date_of_birth > (
    SELECT date_of_birth
    FROM students
    WHERE student_id = 'SV001'
);

SELECT
    s.student_id,
    s.full_name,
    e.score
FROM enrollments e
JOIN students s
ON e.student_id = s.student_id
JOIN courses c
ON e.course_id = c.course_id
WHERE c.course_name = 'Business English'
AND e.score = (
    SELECT MAX(e2.score)
    FROM enrollments e2
    JOIN courses c2
    ON e2.course_id = c2.course_id
    WHERE c2.course_name = 'Business English'
);

SELECT
    s.student_id,
    s.full_name,
    s.date_of_birth,
    s.gender
FROM students s
LEFT JOIN enrollments e
ON s.student_id = e.student_id
WHERE e.student_id IS NULL;

DELETE FROM enrollments
WHERE course_id = (
    SELECT course_id
    FROM courses
    WHERE course_name = 'Philosophy'
);

DELETE FROM courses
WHERE course_name = 'Philosophy';