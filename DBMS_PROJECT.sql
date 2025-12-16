
CREATE DATABASE employee_management;
USE employee_management;

CREATE TABLE Department (
  Dept_ID INT PRIMARY KEY AUTO_INCREMENT,
  Dept_Name VARCHAR(50) NOT NULL,
  Manager_ID INT
);

CREATE TABLE Employee (
  Emp_ID INT PRIMARY KEY AUTO_INCREMENT,
  Name VARCHAR(100) NOT NULL,
  Gender CHAR(1),
  DOB DATE,
  Dept_ID INT,
  Designation VARCHAR(50),
  Salary DECIMAL(10,2),
  Hire_Date DATE,
  FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Attendance (
  Emp_ID INT,
  Date DATE,
  Status ENUM('Present','Absent','Leave'),
  PRIMARY KEY (Emp_ID, Date),
  FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID)
);

CREATE TABLE Project (
  Project_ID INT PRIMARY KEY AUTO_INCREMENT,
  Project_Name VARCHAR(100),
  Dept_ID INT,
  Start_Date DATE,
  End_Date DATE,
  FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Assignment (
  Emp_ID INT,
  Project_ID INT,
  Role VARCHAR(50),
  PRIMARY KEY (Emp_ID, Project_ID),
  FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID),
  FOREIGN KEY (Project_ID) REFERENCES Project(Project_ID)
);

-- ----------------------------------------------------------
-- 3️⃣ INSERT SAMPLE DATA (DML)
-- ----------------------------------------------------------

INSERT INTO Department (Dept_Name, Manager_ID) VALUES
('HR', NULL),
('IT', NULL),
('Finance', NULL);

INSERT INTO Employee (Name, Gender, DOB, Dept_ID, Designation, Salary, Hire_Date)
VALUES
('Ayush Sonone', 'M', '2003-05-12', 2, 'Developer', 45000, '2023-06-01'),
('Pratik Kolhe', 'M', '2002-11-20', 2, 'Tester', 40000, '2023-07-10'),
('Riya Patil', 'F', '2001-03-15', 1, 'HR Executive', 35000, '2023-01-15'),
('Anjali Deshmukh', 'F', '2000-08-10', 3, 'Accountant', 38000, '2023-02-05');

INSERT INTO Project (Project_Name, Dept_ID, Start_Date, End_Date)
VALUES
('Payroll System', 2, '2023-06-01', NULL),
('Recruitment Portal', 1, '2023-07-01', NULL);

INSERT INTO Assignment (Emp_ID, Project_ID, Role)
VALUES
(1, 1, 'Backend Developer'),
(2, 1, 'Tester'),
(3, 2, 'HR Manager');

-- ----------------------------------------------------------
-- 4️⃣ BASIC SELECT QUERIES
-- ----------------------------------------------------------

-- Show all employees
SELECT * FROM Employee;

-- Show employees with salary > 40000
SELECT Name, Designation, Salary FROM Employee WHERE Salary > 40000;

-- Show employees by department
SELECT Name, Designation, Dept_ID FROM Employee ORDER BY Dept_ID;

-- ----------------------------------------------------------
-- 5️⃣ AGGREGATE FUNCTIONS & GROUP BY
-- ----------------------------------------------------------

SELECT Dept_ID, COUNT(*) AS Total_Employees, AVG(Salary) AS Avg_Salary
FROM Employee
GROUP BY Dept_ID
HAVING Avg_Salary > 35000;

-- ----------------------------------------------------------
-- 6️⃣ JOIN QUERIES
-- ----------------------------------------------------------

-- Employees with their Department Names
SELECT e.Name, e.Designation, d.Dept_Name
FROM Employee e
JOIN Department d ON e.Dept_ID = d.Dept_ID;

-- Employees with their Projects
SELECT e.Name, p.Project_Name, a.Role
FROM Employee e
JOIN Assignment a ON e.Emp_ID = a.Emp_ID
JOIN Project p ON a.Project_ID = p.Project_ID;

-- ----------------------------------------------------------
-- 7️⃣ NESTED QUERY EXAMPLE
-- ----------------------------------------------------------

SELECT Name, Salary
FROM Employee
WHERE Salary > (SELECT AVG(Salary) FROM Employee);

-- ----------------------------------------------------------
-- 8️⃣ VIEW CREATION
-- ----------------------------------------------------------

CREATE VIEW Emp_Details AS
SELECT e.Emp_ID, e.Name, e.Designation, e.Salary, d.Dept_Name
FROM Employee e
JOIN Department d ON e.Dept_ID = d.Dept_ID;

-- View the data
SELECT * FROM Emp_Details;

-- ----------------------------------------------------------
-- 9️⃣ STORED PROCEDURE
-- ----------------------------------------------------------

DELIMITER //
CREATE PROCEDURE GetDeptSalary(IN dep INT)
BEGIN
  SELECT Dept_ID, SUM(Salary) AS Total_Salary
  FROM Employee
  WHERE Dept_ID = dep
  GROUP BY Dept_ID;
END //
DELIMITER ;

-- Execute procedure
CALL GetDeptSalary(2);

-- ----------------------------------------------------------
-- 🔟 FUNCTION
-- ----------------------------------------------------------

DELIMITER //
CREATE FUNCTION GetEmployeeAge(birth DATE)
RETURNS INT
DETERMINISTIC
BEGIN
  RETURN TIMESTAMPDIFF(YEAR, birth, CURDATE());
END //
DELIMITER ;

-- Use the function
SELECT Name, GetEmployeeAge(DOB) AS Age FROM Employee;

-- ----------------------------------------------------------
-- 1️⃣1️⃣ TRIGGER
-- ----------------------------------------------------------

CREATE TABLE Salary_Log (
  Log_ID INT PRIMARY KEY AUTO_INCREMENT,
  Emp_ID INT,
  Old_Salary DECIMAL(10,2),
  New_Salary DECIMAL(10,2),
  Change_Date DATETIME
);

DELIMITER //
CREATE TRIGGER Salary_Update
BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
  IF OLD.Salary <> NEW.Salary THEN
    INSERT INTO Salary_Log(Emp_ID, Old_Salary, New_Salary, Change_Date)
    VALUES (OLD.Emp_ID, OLD.Salary, NEW.Salary, NOW());
  END IF;
END //
DELIMITER ;

-- Test the trigger
UPDATE Employee SET Salary = 48000 WHERE Emp_ID = 1;
SELECT * FROM Salary_Log;

-- ----------------------------------------------------------
-- 1️⃣2️⃣ CURSOR EXAMPLE
-- ----------------------------------------------------------

DELIMITER //
CREATE PROCEDURE Show_Employees()
BEGIN
  DECLARE done INT DEFAULT FALSE;
  DECLARE empName VARCHAR(100);
  DECLARE empCursor CURSOR FOR SELECT Name FROM Employee;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN empCursor;
  read_loop: LOOP
    FETCH empCursor INTO empName;
    IF done THEN
      LEAVE read_loop;
    END IF;
    SELECT empName AS Employee_Name;
  END LOOP;
  CLOSE empCursor;
END //
DELIMITER ;

-- Call the cursor procedure
CALL Show_Employees();

-- ----------------------------------------------------------
-- ✅ END OF PROJECT SCRIPT
-- ----------------------------------------------------------
