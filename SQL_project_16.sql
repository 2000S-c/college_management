CREATE DATABASE college_erp;
USE college_erp;

CREATE TABLE department (
 dept_id INT PRIMARY KEY AUTO_INCREMENT,
 dept_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE student (
 student_id INT PRIMARY KEY AUTO_INCREMENT,
 name VARCHAR(100),
 email VARCHAR(100) UNIQUE,
 phone VARCHAR(15),
 gender ENUM('Male','Female','Other'),
 dob DATE,
 dept_id INT,
 admission_date DATE DEFAULT (CURRENT_DATE),
 FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

CREATE TABLE faculty (
 faculty_id INT PRIMARY KEY AUTO_INCREMENT,
 name VARCHAR(100),
 email VARCHAR(100),
 salary DECIMAL(10,2),
 dept_id INT,
 FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);


CREATE TABLE course (
 course_id INT PRIMARY KEY AUTO_INCREMENT,
 course_name VARCHAR(100),
 credits INT,
 dept_id INT,
 faculty_id INT,
 FOREIGN KEY (dept_id) REFERENCES department(dept_id),
 FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
);

CREATE TABLE enrollment (
 enroll_id INT PRIMARY KEY AUTO_INCREMENT,
 student_id INT,
 course_id INT,
 enroll_date DATE DEFAULT (CURRENT_DATE),
 UNIQUE(student_id, course_id),
 FOREIGN KEY (student_id) REFERENCES student(student_id),
 FOREIGN KEY (course_id) REFERENCES course(course_id)
);

CREATE TABLE attendance (
 attendance_id INT PRIMARY KEY AUTO_INCREMENT,
 student_id INT,
 course_id INT,
 date DATE,
 status ENUM('Present','Absent'),
 FOREIGN KEY (student_id) REFERENCES student(student_id),
 FOREIGN KEY (course_id) REFERENCES course(course_id)
);

CREATE TABLE marks (
 marks_id INT PRIMARY KEY AUTO_INCREMENT,
 student_id INT,
 course_id INT,
 marks INT CHECK (marks BETWEEN 0 AND 100),
 FOREIGN KEY (student_id) REFERENCES student(student_id),
 FOREIGN KEY (course_id) REFERENCES course(course_id)
);

CREATE TABLE fees (
 fee_id INT PRIMARY KEY AUTO_INCREMENT,
 student_id INT,
 total_fee DECIMAL(10,2),
 paid_amount DECIMAL(10,2),
 FOREIGN KEY (student_id) REFERENCES student(student_id)
);

INSERT INTO department (dept_name)
VALUES ('Computer Science'), ('Mechanical'), ('Civil');

INSERT INTO student (name,email,phone,gender,dob,dept_id)
VALUES
('Rahul Sharma','rahul@gmail.com','9876543210','Male','2002-05-10',1),
('Anita Verma','anita@gmail.com','9876543211','Female','2003-03-12',2);

INSERT INTO faculty (name,email,salary,dept_id)
VALUES
('Dr Singh','singh@gmail.com',80000,1),
('Prof Kumar','kumar@gmail.com',75000,2);

INSERT INTO course (course_name,credits,dept_id,faculty_id)
VALUES
('Database Systems',4,1,1),
('Thermodynamics',3,2,2);

INSERT INTO enrollment (student_id,course_id)
VALUES (1,1),(2,2);

INSERT INTO attendance (student_id,course_id,date,status)
VALUES
(1,1,'2026-04-20','Present'),
(1,1,'2026-04-21','Absent'),
(2,2,'2026-04-20','Present');

INSERT INTO marks (student_id,course_id,marks)
VALUES
(1,1,88),
(2,2,76);
INSERT INTO fees (student_id,total_fee,paid_amount)
VALUES
(1,50000,40000),
(2,45000,45000);


select * from student;

-- Student with Department
SELECT s.name, d.dept_name
FROM student s
JOIN department d ON s.dept_id=d.dept_id;

-- Attendance %
SELECT s.name,
ROUND(SUM(a.status='Present')*100/COUNT(*),2) AS attendance_percentage
FROM attendance a
JOIN student s ON a.student_id=s.student_id
GROUP BY s.name;

-- Grade Query
SELECT s.name,m.marks,
CASE
WHEN m.marks>=90 THEN 'A+'
WHEN m.marks>=75 THEN 'A'
WHEN m.marks>=60 THEN 'B'
WHEN m.marks>=50 THEN 'C'
ELSE 'F'
END AS grade
FROM marks m
JOIN student s ON m.student_id=s.student_id;
-- Fee Due
SELECT s.name,
(total_fee-paid_amount) AS due_amount
FROM fees f
JOIN student s ON f.student_id=s.student_id;
-- Topper
SELECT s.name,m.marks
FROM marks m
JOIN student s ON m.student_id=s.student_id
ORDER BY m.marks DESC
LIMIT 1;
-- Step 5: Create View
CREATE VIEW report_card AS
SELECT s.name,c.course_name,m.marks
FROM marks m
JOIN student s ON m.student_id=s.student_id
JOIN course c ON m.course_id=c.course_id;
SELECT * FROM report_card;
Step 6: Stored Procedure
DELIMITER //
CREATE PROCEDURE GetStudentReport(IN sid INT)
BEGIN
SELECT * FROM report_card
WHERE name=(SELECT name FROM student WHERE student_id=sid);
END //
DELIMITER ;


CALL GetStudentReport(1);


