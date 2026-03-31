-- Q1 — Employee Directory with Departments
SELECT e.name, d.name AS department_name, e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.name ASC, e.salary DESC;

-- Q2 — Department Salary Analysis
SELECT d.name, SUM(e.salary) AS total_expenditure
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.name
HAVING SUM(e.salary) > 150000;

-- Q3 — Highest-Paid Employee per Department
WITH RankedEmployees AS (
    SELECT e.name, d.name AS dept_name, e.salary,
           RANK() OVER(PARTITION BY e.dept_id ORDER BY e.salary DESC) as rnk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT name, dept_name, salary, rnk
FROM RankedEmployees
WHERE rnk = 1;

-- Q4 — Project Staffing Overview
SELECT p.name, COUNT(pa.emp_id) AS employee_count, COALESCE(SUM(pa.hours_allocated), 0) AS total_hours
FROM projects p
LEFT JOIN project_assignments pa ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name;

-- Q5 — Above-Average Departments
WITH CompanyAvg AS (
    SELECT AVG(salary) as avg_sal FROM employees
),
DeptAvg AS (
    SELECT d.name, AVG(e.salary) as dept_avg_sal
    FROM departments d
    JOIN employees e ON d.dept_id = e.dept_id
    GROUP BY d.name
)
SELECT da.name, da.dept_avg_sal, (SELECT avg_sal FROM CompanyAvg) as company_avg
FROM DeptAvg da
WHERE da.dept_avg_sal > (SELECT avg_sal FROM CompanyAvg);

-- Q6 — Running Salary Total
SELECT e.name, e.salary, d.name as dept_name,
       SUM(e.salary) OVER(PARTITION BY e.dept_id ORDER BY e.hire_date) as running_total
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

-- Q7 — Unassigned Employees
SELECT e.name
FROM employees e
LEFT JOIN project_assignments pa ON e.emp_id = pa.emp_id
WHERE pa.assignment_id IS NULL;

-- Q8 — Hiring Trends
SELECT EXTRACT(YEAR FROM hire_date) as year, 
       EXTRACT(MONTH FROM hire_date) as month, 
       COUNT(*) as hire_count
FROM employees
GROUP BY year, month
ORDER BY year, month;

-- Q9 — Schema Design: Employee Certifications
CREATE TABLE certifications (
    certification_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    issuing_org VARCHAR(255),
    level VARCHAR(50)
);

CREATE TABLE employee_certifications (
    id SERIAL PRIMARY KEY,
    emp_id INT REFERENCES employees(emp_id),
    certification_id INT REFERENCES certifications(certification_id),
    certification_date DATE NOT NULL
);

-- Seed Certifications
INSERT INTO certifications (name, issuing_org, level) VALUES 
('AWS Certified Solutions Architect', 'Amazon', 'Intermediate'),
('Professional Scrum Master', 'Scrum.org', 'Advanced'),
('Google Data Analytics', 'Google', 'Beginner');

-- Seed Employee Certifications (Ensure emp_ids exist)
INSERT INTO employee_certifications (emp_id, certification_id, certification_date) VALUES 
(1, 1, '2025-01-15'),
(2, 2, '2025-02-10'),
(3, 3, '2025-03-05'),
(4, 1, '2025-01-20'),
(5, 2, '2025-02-15');

-- Final Query for Q9
SELECT e.name as employee_name, c.name as certification_name, c.issuing_org, ec.certification_date
FROM employees e
JOIN employee_certifications ec ON e.emp_id = ec.emp_id
JOIN certifications c ON ec.certification_id = c.certification_id;