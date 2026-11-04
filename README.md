# Retail Analytics Project

## 1. Project Overview

The Retail Analytics Project uses PostgreSQL to analyse retail business data and generate insights that can support business decision-making.
The project focuses on customer behaviour, sales performance, product performance, revenue generation, and order management.
Using SQL, the project demonstrates how relational data can be queried, transformed, summarised, and analysed to answer important business questions.

## 2. Project Objectives

The main objectives are to:
- Analyse total sales revenue from completed orders.
- Identify the best-performing products and product categories.
- Understand customer distribution across different cities.
- Evaluate order statuses, including completed, pending, and cancelled orders.
- Calculate gross profit and identify profitable product categories.
- Use SQL functions to automate repetitive calculations.
- Generate business insights and recommendations from the data.

## 3. Technologies Used

 Technology    Purpose 
 PostgreSQL - Relational database management and SQL analysis 
 DBeaver    - Database management and SQL query execution 
 SQL        - Data retrieval, filtering, aggregation, and analysis 
 PL/pgSQL   - Creating database functions 
 GitHub     - Project version control and documentation 

## 4. Database Structure

The project uses a PostgreSQL database named:
retail_analytics
The main tables include:

### Customers

Stores customer information.

Important columns include:

- customer_id
- customer_name
- gender
- city
- registration_date
- customer_segment

### Orders

Stores customer order information.

Columns used in the analysis include:

- order_id
- customer_id
- order_date
- product_category
- product_name
- quantity
- unit_price
- cost_price
- order_status

The customer_id column connects the customers and orders tables.

## 5. Project Setup

### Prerequisites

Before running the project, ensure you have:

1. PostgreSQL installed.
2. DBeaver installed.
3. The retail database SQL scripts.
4. Access to the project repository.

### Step 1: Clone the repository

Open your terminal and run:

bash
git clone YOUR_GITHUB_REPOSITORY_URL


Navigate into the project directory:

bash
cd retail-analytics


### Step 2: Create the database

Open PostgreSQL or DBeaver and execute:

sql
CREATE DATABASE retail_analytics;

### Step 3: Connect to the database

In DBeaver:

1. Create a PostgreSQL connection.
2. Enter your PostgreSQL host and port.
3. Select retail_analytics as the database.
4. Enter your username and password.
5. Test the connection.

### Step 4: Create tables and insert data

Open the SQL scripts provided in the repository.

Execute the table creation scripts first, followed by the data insertion scripts.

Ensure that the customers and orders tables contain the required records before running the analysis queries.

## 6. How to Run the SQL Queries

1. Open DBeaver.
2. Connect to the retail_analytics database.
3. Open a new SQL Editor.
4. Open the relevant .sql file from the project.
5. Highlight the query you want to execute.
6. Click **Execute SQL Statement** or press Ctrl + Enter.
7. View the results in the results panel.

## 7. SQL Concepts Applied

The project demonstrates the following SQL concepts:

 SQL Concept  Application 
 SELECT     - Retrieving data from database tables 
 
 WHERE      - Filtering records using conditions 


 ORDER BY   -Sorting query results 
 
 GROUP BY   - Summarising data into groups 
 
 HAVING     - Filtering aggregated results 
 
 Aggregate Functions - Calculating SUM, COUNT, AVG, MIN and MAX 
 
 INNER JOIN  - Combining customer and order information 
 
 Subqueries  - Using queries within other queries 
 
 CTEs        - Organising complex queries into reusable query sections 
 
 Window Functions  - Ranking and analysing records while retaining individual rows 
 
 PL/pgSQL Functions  - Automating calculations, such as completed-order revenue per customer 

## 8. Business Analysis

The project investigates important retail business questions, including:

- Which product categories generate the highest revenue?
- Which products have the highest sales quantities?
- Which cities have the largest customer populations?
- What proportion of orders are completed, pending, or cancelled?
- Which product categories generate the highest gross profit?
- How much revenue does each customer generate from completed orders?

The analysis results are documented in insights.md, which contains business insights, their significance, and recommendations.

## 9. Expected Outcomes

By completing this project, the analysis demonstrates how PostgreSQL can be used to:

- Extract meaningful information from relational databases.
- Evaluate customer and product performance.
- Measure revenue and gross profit.
- Identify order management patterns.
- Develop data-driven business recommendations.
- Apply intermediate and advanced SQL techniques to practical business scenarios.
