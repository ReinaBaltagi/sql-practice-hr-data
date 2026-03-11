
-- HR Data Analysis — SQL Practice
-- Dataset: IBM HR Analytics Employee Attrition & Performance
-- Author: Reina Baltagi
-- Description: SQL queries covering data exploration, aggregation,
--              joins, subqueries, CTEs and window functions
--              using a real HR dataset of 1470 employees.



-- SECTION 1 — DATA EXPLORATION
-- First look at the dataset: structure, volume, sample rows

-- Preview the first 10 rows to understand the structure
SELECT * FROM hr_data_full LIMIT 10;

-- Count total number of rows in the dataset
SELECT COUNT(*) FROM hr_data_full;

-- Quick sample of 5 rows
SELECT * FROM hr_data_full
LIMIT 5;


-- SECTION 2 — FILTERING AND SORTING
-- Using WHERE to filter rows and ORDER BY to sort results

-- Top 10 highest paid employees in the Sales department
SELECT EmployeeNumber, Department, Age, MonthlyIncome 
FROM hr_data_full
WHERE Department = 'Sales'
ORDER BY MonthlyIncome DESC
LIMIT 10;


-- SECTION 3 — AGGREGATIONS AND GROUP BY
-- Summarizing data by category using aggregate functions

-- Average monthly salary per department
SELECT Department, AVG(MonthlyIncome) AS avg_salary
FROM hr_data_full
GROUP BY Department;

-- Number of employees per department — only departments with more than 100 employees
-- HAVING filters after grouping (unlike WHERE which filters before)
SELECT COUNT(EmployeeNumber) AS Employee_Count, Department
FROM hr_data_full
GROUP BY Department 
HAVING COUNT(EmployeeNumber) > 100 
ORDER BY COUNT(EmployeeNumber) DESC;


-- SECTION 4 — TABLE CREATION AND DATA INSERTION
-- Creating a secondary table to enable JOIN practice

-- Create a departments reference table
CREATE TABLE departments (
    Department VARCHAR(50),
    DepartmentHead VARCHAR(50),
    Budget INT
);

-- Insert department data
INSERT INTO departments VALUES
('Sales', 'John Smith', 500000),
('Research & Development', 'Jane Doe', 800000),
('Human Resources', 'Bob Martin', 200000);


-- SECTION 5 — JOINS
-- Combining hr_data_full with the departments table

-- LEFT JOIN: show employee info with their department head
-- LEFT JOIN keeps all employees even if no match in departments table
SELECT e.EmployeeNumber, e.Department, e.MonthlyIncome, d.DepartmentHead
FROM hr_data_full AS e
LEFT JOIN departments AS d ON e.Department = d.Department 
LIMIT 5;

-- INNER JOIN with GROUP BY: average salary per department with department head
-- INNER JOIN keeps only rows that match in both tables
SELECT e.Department, AVG(e.MonthlyIncome) AS avg_salary, d.DepartmentHead
FROM hr_data_full AS e
INNER JOIN departments AS d ON e.Department = d.department
GROUP BY e.Department, d.DepartmentHead;

-- LEFT JOIN with WHERE filter: employees earning more than 7000 with their department head
SELECT e.Department, e.EmployeeNumber, e.MonthlyIncome, d.DepartmentHead
FROM hr_data_full AS e
LEFT JOIN departments AS d ON e.Department = d.Department
WHERE e.MonthlyIncome > 7000;


-- SECTION 6 — ATTRITION ANALYSIS
-- Combining WHERE, GROUP BY and HAVING to analyze employee turnover

-- Departments with more than 20 employees who left the company
SELECT COUNT(EmployeeNumber) AS Employee_count, Department
FROM hr_data_full
WHERE Attrition = 'Yes'
GROUP BY Department
HAVING Employee_count > 20
ORDER BY Employee_count DESC;


-- SECTION 7 — SUBQUERIES
-- Queries nested inside other queries for multi-step analysis


-- Simple subquery: employees earning above the overall company average
SELECT EmployeeNumber
FROM hr_data_full
WHERE MonthlyIncome > (SELECT AVG(MonthlyIncome) FROM hr_data_full);

-- Correlated subquery: employees earning above their OWN department average
-- The inner query runs once per employee and references the outer query's department
SELECT EmployeeNumber, Department, MonthlyIncome 
FROM hr_data_full AS outer_table
WHERE MonthlyIncome > (
    SELECT AVG(MonthlyIncome) 
    FROM hr_data_full AS inner_table
    WHERE inner_table.Department = outer_table.Department
);

-- Nested subquery: department with the highest average salary
-- Step 1 (innermost): calculate average salary per department
-- Step 2 (middle): find the MAX of those averages
-- Step 3 (outer): return the department matching that maximum
-- Note: ROUND added for floating point precision
SELECT Department, AVG(MonthlyIncome) AS avg_salary
FROM hr_data_full 
GROUP BY Department 
HAVING AVG(MonthlyIncome) = (
    SELECT MAX(average_department)
    FROM (
        SELECT AVG(MonthlyIncome) AS average_department
        FROM hr_data_full
        GROUP BY Department
    ) AS dpt_average
); -- to be verified with ROUND() if returns empty


-- SECTION 8 — CTEs (Common Table Expressions)
-- Named temporary queries defined at the top for better readability
-- Same logic as subqueries but cleaner and reusable

-- CTE: employees earning above the overall company average
-- Company_avg is a temporary table with one row (the overall average)
WITH Company_avg AS (
    SELECT AVG(MonthlyIncome) AS avg_salary
    FROM hr_data_full
)
SELECT EmployeeNumber, Department, MonthlyIncome
FROM hr_data_full, Company_avg
WHERE MonthlyIncome > Company_avg.avg_salary;

-- Chained CTEs: departments where average salary exceeds the overall company average
-- CTE 1: average salary per department
-- CTE 2: overall company average
-- Final SELECT: compare the two
WITH Company_table AS (
    SELECT Department, AVG(MonthlyIncome) AS average_income
    FROM hr_data_full 
    GROUP BY Department
),
Company_average AS (
    SELECT AVG(MonthlyIncome) AS overall_average
    FROM hr_data_full
)
SELECT Department
FROM Company_table, Company_average
WHERE Company_table.average_income > Company_average.overall_average;


-- SECTION 9 — WINDOW FUNCTIONS
-- Aggregations that keep all rows visible (unlike GROUP BY which collapses rows)
-- Syntax: FUNCTION() OVER (PARTITION BY col ORDER BY col)
-- PARTITION BY = reset calculation per group (like GROUP BY but keeps all rows)

-- AVG as window function: each employee's salary + their department average in the same row
SELECT EmployeeNumber, Department, MonthlyIncome, 
    AVG(MonthlyIncome) OVER (PARTITION BY Department) AS avg_per_department
FROM hr_data_full;

-- RANK window function: rank each employee by salary within their department
-- Highest salary = rank 1, resets for each department
SELECT EmployeeNumber, Department, MonthlyIncome, 
    RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC)
FROM hr_data_full;

-- Dual RANK: department rank + overall company rank in the same query
-- PARTITION BY Department = rank within department
-- No PARTITION BY = rank across entire company
SELECT EmployeeNumber, Department, MonthlyIncome, 
    RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS rank_per_dep, 
    RANK() OVER (ORDER BY MonthlyIncome DESC) AS overall_rank
FROM hr_data_full;