<div align="center">

<h1><b>🛒 Retail Sales Analysis using SQL Server</b></h1>

</div>
📑 Table of Contents

1. [Project Overview](#-project-overview)
2. [Objectives](#-objectives)
3. [Dataset](#-dataset)
4. [Tools and Technologies](#-tools-and-technologies)
5. [Project Workflow](#-project-workflow)
6. [Database Setup](#-database-setup)
7. [Data Cleaning](#-data-cleaning)
8. [Business Problems and Solutions](#-business-problems-and-solutions)
9. [Key Findings](#-key-findings)
10. [SQL Skills Demonstrated](#-sql-skills-demonstrated)
11. [How to Run This Project](#-how-to-run-this-project)
12. [Repository Structure](#-repository-structure)
13. [Author](#-author)

---

## 📌 Project Overview

This project analyzes retail sales transactions using **Microsoft SQL Server** and **SSMS**. It covers the full workflow of a data analyst: importing raw data, cleaning it, exploring it, and answering real business questions with SQL.

The project is based on a PostgreSQL tutorial, and every query was **rewritten in T-SQL** (SQL Server syntax). This also shows the practical differences between SQL dialects.

---

## 🎯 Objectives

- Import a CSV dataset into SQL Server and build a clean table.
- Detect and remove records with missing sales values.
- Explore sales by date, category, gender and customer.
- Identify the best selling month in each year.
- Find the top customers by total spend.
- Analyze order volume across Morning, Afternoon and Evening shifts.

---

## 📂 Dataset

| Detail | Value |
|---|---|
| Source | Retail sales dataset (CSV) |
| Total records | 2,000 |
| Records after cleaning | **1,997** |
| Table name | `dbo.Retail_Sales` |
| Database | `Sql_Project1` |

### Column Description

| Column | Data Type | Description |
|---|---|---|
| `transactions_id` | INT (PK) | Unique ID of each transaction |
| `sale_date` | DATE | Date of the sale |
| `sale_time` | TIME | Time of the sale |
| `customer_id` | INT | Unique ID of the customer |
| `gender` | VARCHAR(7) | Gender of the customer |
| `age` | INT | Age of the customer |
| `category` | VARCHAR(30) | Product category (Clothing, Beauty, Electronics) |
| `quantity` | INT | Number of units sold |
| `price_per_unit` | INT | Price of one unit |
| `cogs` | FLOAT | Cost of goods sold |
| `total_sale` | INT | Total sale amount |

---

## 🛠 Tools and Technologies

- **Database:** Microsoft SQL Server (Express)
- **IDE:** SQL Server Management Studio (SSMS)
- **Language:** T-SQL
- **Version control:** Git and GitHub

---

## 🔄 Project Workflow

```
 CSV File  →  Import to SQL Server  →  Data Cleaning  →  Analysis  →  Insights
```

1. **Import:** loaded the CSV with SSMS (Import Flat File into a staging table, then moved the rows into `Retail_Sales`).
2. **Clean:** checked every column for `NULL` values and removed incomplete sales records.
3. **Analyze:** wrote queries for sales, customers, categories and time patterns.
4. **Report:** documented the findings in this README.

---

## 🗄 Database Setup

```sql
-- Create and select the database
CREATE DATABASE Sql_Project1;
GO
USE Sql_Project1;
GO

-- Create the table
CREATE TABLE Retail_Sales (
    transactions_id INT PRIMARY KEY,
    sale_date       DATE,
    sale_time       TIME,
    customer_id     INT,
    gender          VARCHAR(7),
    age             INT,
    category        VARCHAR(30),
    quantity        INT,
    price_per_unit  INT,
    cogs            FLOAT,
    total_sale      INT
);
```

---

## 🧹 Data Cleaning

### 1. Check the row count
```sql
SELECT COUNT(*) FROM Retail_Sales;
```

### 2. Find rows with NULL values
```sql
SELECT *
FROM Retail_Sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
```

### 3. Delete incomplete sales records
```sql
DELETE FROM Retail_Sales
WHERE quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
```

> 📝 **Note:** Missing values in `age` were intentionally kept. They do not affect sales analysis. Only the **3 rows** with missing sales values were removed, leaving **1,997 records**.

---

## 💡 Business Problems and Solutions

### Q1. Retrieve all sales made on 2022-11-05
```sql
SELECT *
FROM Retail_Sales
WHERE sale_date = '2022-11-05';
```

### Q2. Retrieve all Clothing transactions in November 2022 where quantity is more than 10
```sql
SELECT *
FROM Retail_Sales
WHERE category = 'Clothing'
  AND sale_date >= '2022-11-01'
  AND sale_date <  '2022-12-01'
  AND quantity > 10;
```
> 💡 Uses a date range instead of `FORMAT()` so SQL Server can use an index on `sale_date`.

### Q3. Calculate the average sale for each month and find the best selling month in each year
```sql
WITH monthly AS (
    SELECT
        YEAR(sale_date)  AS [Year],
        MONTH(sale_date) AS [Month],
        AVG(CAST(total_sale AS DECIMAL(10,2))) AS Avg_Sale,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY AVG(CAST(total_sale AS DECIMAL(10,2))) DESC
        ) AS rnk
    FROM Retail_Sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
)
SELECT [Year], [Month], Avg_Sale
FROM monthly
WHERE rnk = 1
ORDER BY [Year];
```

### Q4. Find the top 5 customers based on the highest total sales
```sql
SELECT TOP 5
    customer_id,
    SUM(total_sale) AS Total_sales
FROM Retail_Sales
GROUP BY customer_id
ORDER BY Total_sales DESC;
```

### Q5. Find the number of orders in each shift (Morning < 12, Afternoon 12 to 17, Evening > 17)
```sql
WITH hourly AS (
    SELECT
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS Shifts
    FROM Retail_Sales
)
SELECT Shifts, COUNT(*) AS Total_orders
FROM hourly
GROUP BY Shifts;
```

**Output**

| Shifts | Total_orders |
|---|---|
| Evening | 1062 |
| Morning | 558 |
| Afternoon | 377 |

---

## 📊 Key Findings

- 🌙 **Evening is the busiest shift** with 1,062 orders, which is about **53%** of all orders. Morning has 558 and Afternoon has 377.
- 🧼 **Data quality was high.** Only 3 of 2,000 records (0.15%) had to be removed.
- 🏆 **A small group of customers drives a large share of revenue**, as shown by the top 5 customers query.
- 📅 **Best selling months differ by year**, which suggests seasonality worth planning stock around.

> 💬 *Add your own numbers here from your query results, such as the top customer ID and the best month for each year.*

---

## 🧠 SQL Skills Demonstrated

| Skill | Where it is used |
|---|---|
| Data import and staging tables | Loading the CSV into SQL Server |
| Data cleaning with `NULL` checks | Removing incomplete records |
| Filtering with `WHERE`, `AND`, `OR` | Q1, Q2 |
| Aggregate functions (`SUM`, `AVG`, `COUNT`) | Q3, Q4, Q5 |
| `GROUP BY` | Q3, Q4, Q5 |
| Date functions (`YEAR`, `MONTH`, `DATEPART`) | Q3, Q5 |
| `CASE WHEN` logic | Q5 |
| Window functions (`RANK() OVER`) | Q3 |
| CTEs (`WITH`) | Q3, Q5 |
| `TOP` and `ORDER BY` | Q4 |
| Type casting (`CAST`) | Q3 |

### 🔁 PostgreSQL to SQL Server Cheat Sheet

| PostgreSQL | SQL Server (T-SQL) |
|---|---|
| `LIMIT 5` | `SELECT TOP 5` |
| `TO_CHAR(date, 'yyyy-mm')` | `FORMAT(date, 'yyyy-MM')` |
| `EXTRACT(YEAR FROM date)` | `YEAR(date)` |
| `EXTRACT(HOUR FROM time)` | `DATEPART(HOUR, time)` |
| `GROUP BY alias` | Repeat the expression, or use a CTE |

---

## ▶ How to Run This Project

1. **Install** SQL Server Express and SSMS.
2. **Clone or download** this repository.
3. Open SSMS and **create the database** and table using the setup script above.
4. **Import** the CSV: right-click the database → **Tasks → Import Flat File**, and load it into a staging table. Then insert the rows into `Retail_Sales`.
5. Open `SQL_Retail_Sales.sql` in SSMS.
6. Select a query and press **F5** to run it.

---

## 📁 Repository Structure

```
Retail_Sales_analysis/
│
├── SQL_Retail_Sales.sql    # All queries (setup, cleaning, analysis)
├── retail_sales.csv        # Dataset
└── README.md               # Project documentation
```

---

## 🙋 Author

**Praveen R**

Aspiring Data Analyst | SQL | Power BI | Excel

[![GitHub](https://img.shields.io/badge/GitHub-07praveenr-181717?style=flat&logo=github)](https://github.com/07praveenr)

---

<div align="center">

⭐ If you found this project helpful, please give it a star! ⭐

</div>
