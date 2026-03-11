# HR Data Analysis — SQL Practice Project

## Overview

This project contains a series of SQL queries written for exploratory and analytical purposes using the **IBM HR Analytics Employee Attrition & Performance** dataset from Kaggle.

The dataset contains **1,470 employee records** across **35 variables** including salary, department, job level, attrition status, overtime, and performance ratings.

The goal of this project is to demonstrate practical SQL skills applied to a real-world HR dataset — from basic data exploration to advanced analytical techniques.

---

## Dataset

**Source:** [IBM HR Analytics Employee Attrition & Performance — Kaggle](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset)

**Main table:** `hr_data_full`
- 1,470 rows
- 35 columns
- Key fields: EmployeeNumber, Department, MonthlyIncome, Attrition, JobLevel, OverTime, Age, YearsAtCompany

**Secondary table:** `departments` (created manually)
- 3 rows: Sales, Research & Development, Human Resources
- Fields: Department, DepartmentHead, Budget

---

## Skills Demonstrated

| Concept | Description |
|---|---|
| Data Exploration | SELECT, LIMIT, COUNT |
| Filtering & Sorting | WHERE, ORDER BY |
| Aggregations | AVG, COUNT, GROUP BY, HAVING |
| Joins | LEFT JOIN, INNER JOIN with aliases |
| Subqueries | Simple, correlated, and nested subqueries |
| CTEs | Single and chained Common Table Expressions |
| Window Functions | AVG OVER, RANK with PARTITION BY |

---

## Project Structure

```
hr_sql_analysis.sql
│
├── Section 1 — Data Exploration
├── Section 2 — Filtering and Sorting
├── Section 3 — Aggregations and GROUP BY
├── Section 4 — Table Creation and Data Insertion
├── Section 5 — Joins (LEFT JOIN, INNER JOIN)
├── Section 6 — Attrition Analysis
├── Section 7 — Subqueries (simple, correlated, nested)
├── Section 8 — CTEs (single and chained)
└── Section 9 — Window Functions (AVG, RANK, dual ranking)
```

---

## Key Analytical Questions Answered

- Which departments have the highest average salary?
- Which employees earn above the overall company average?
- Which employees earn above their **own department's** average?
- Which department has the highest average salary overall?
- Which departments have the highest attrition rate?
- How does each employee's salary rank within their department and across the company?
- Which departments have above-average salaries compared to the company average?

---

## Notable SQL Patterns

**Correlated Subquery** — comparing each employee against their own department average:
```sql
SELECT EmployeeNumber, Department, MonthlyIncome 
FROM hr_data_full AS outer_table
WHERE MonthlyIncome > (
    SELECT AVG(MonthlyIncome) 
    FROM hr_data_full AS inner_table
    WHERE inner_table.Department = outer_table.Department
);
```

**Chained CTEs** — multi-step analysis with named temporary queries:
```sql
WITH dept_avg AS (
    SELECT Department, AVG(MonthlyIncome) AS average_income
    FROM hr_data_full 
    GROUP BY Department
),
company_avg AS (
    SELECT AVG(MonthlyIncome) AS overall_average
    FROM hr_data_full
)
SELECT Department
FROM dept_avg, company_avg
WHERE dept_avg.average_income > company_avg.overall_average;
```

**Dual Window Function** — department rank and overall rank in one query:
```sql
SELECT EmployeeNumber, Department, MonthlyIncome,
    RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS rank_per_dep,
    RANK() OVER (ORDER BY MonthlyIncome DESC) AS overall_rank
FROM hr_data_full;
```

---

## Tools Used

- **MySQL Workbench** — query execution and database management
- **Dataset** — IBM HR Analytics (Kaggle)

---

## Author

**Reina Baltagi**
Master 2 Big Data & Business Intelligence — Sorbonne Paris Nord



