sql scriptset search_path to retail;
--Section A — SQL fundamentals
-—Q1 Retrieve all customer records.

select * from customers;

--Q2 Display customer names, cities, and segments.
select  customer_name, city, customer_segment
from customers;

-- Q3 Find customers living in Nairobi.
select customer_name, city
from customers
where city ='Nairobi';

-- Q4 Find customers registered after January 1, 2025.
select customer_name, registration_date
from customers
where registration_date > '2025-01-01';

--Q5 Display all unique customer cities.
select distinct(city)
from customers ;

--Q6 Retrieve the 10 most recent orders.
select * from orders;

select order_id, order_date
from orders
order by order_date desc
limit 10;

--Q7 Find orders with unit prices above KSh 10,000.
select order_id, unit_price
from orders
where unit_price > 10000;

--Q8 Find customers whose names start with A.
select customer_name
from customers
where customer_name ilike 'A%';

--Q9 Retrieve orders with quantities between 2 and 5.
select order_id, quantity
from orders
where quantity between 2 and 5;

--Q10 Find orders paid through M-Pesa.
select *
from orders
where payment_method = 'M-Pesa';





--Section B — Aggregation and grouping
-—Q11  Count all customers.
select count(customer_id) as all_customers
from customers ;

--Q12 Count all orders.
select count(order_id) as all_orders
from orders;

-- Q13 Calculate completed-order revenue.
select  sum(quantity * unit_price) as total_revenue
from orders
where order_status ='Completed';

--Q14  Calculate the average completed-order value.
SELECT
    AVG(quantity * unit_price) AS average_order_value
FROM orders
WHERE order_status = 'Completed';

--Q15 Find the highest and lowest product prices.

SELECT
    MAX(unit_price) AS highest_price,
    MIN(unit_price) AS lowest_price
FROM orders;

--Q16 Calculate revenue by product category.
SELECT
    product_category,
    SUM(quantity * unit_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_category
ORDER BY total_revenue DESC;


--Q17 Count customers by city.
SELECT
    city,
    COUNT(customer_id) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;

--Q18 Calculate quantity sold by product.
SELECT
    product_name,
    SUM(quantity) AS total_quantity_sold
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_name
ORDER BY total_quantity_sold DESC;

--Q19 Find categories generating more than KSh 100,000 in revenue.
SELECT
    product_category,
    SUM(quantity * unit_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_category
HAVING SUM(quantity * unit_price) > 100000
ORDER BY total_revenue DESC;

--Q20 Calculate the percentage of cancelled orders.
SELECT
    COUNT(*) FILTER (
        WHERE order_status = 'Cancelled'
    ) * 100.0 / COUNT(*) AS cancelled_percentage
FROM orders;



SECTION C

--Q21 Display orders with customer names and cities.
SELECT
    o.order_id,
    o.order_date,
    c.customer_name,
    c.city
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id;


--Q22 Calculate total spending by customer.
select c.customer_name, avg(quantity * cost_price) as total_total
from customers c
right join orders o on c.customer_id=o.customer_id
group by customer_name;

--Q23 Identify customers who have never ordered.
select c.customer_name  ,o.order_id
from customers c
left join orders o on c.customer_id= o.customer_id
where order_id is null;

--Q24 Find the 10 highest-spending customers.
select c.customer_name, avg(quantity * cost_price) as total_spending
from customers c
right join orders o on c.customer_id=o.customer_id
group by customer_name
order by total_spending desc
limit 10;

--Q25Calculate revenue by customer city.
select c.city, avg(quantity * cost_price) as revenue
from customers c
right join orders o on c.customer_id=o.customer_id
group by city;

--Q26 Identify customers with more than five orders.
seleCt c.customer_name, count(o.order_id) as number_of_orders
from customers c
left join orders o on c.customer_id=o.customer_id
group by c.customer_name
having count(o.order_id) > 5;

--Q27 Calculate average customer spending by segment
select c.customer_segment, avg(o.quantity * o.cost_price) as avg_customer_spendingseg
from customers c
left join orders o on c.customer_id = o.customer_id
group by customer_segment;

--Q28 Identify the most popular category among VIP customers.
select o.product_category, c.customer_segment
from customers c
left join orders o on c.customer_id = o.customer_id
where c.customer_segment ='VIP'
group by o.product_category,c.customer_segment ;





--Section D — Subqueries and CTEs
-—Q29  Find customers spending above the average total spending per purchasing customer.
SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.quantity * o.cost_price) AS total_spending
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.quantity * o.cost_price) >
(
    SELECT AVG(customer_total)
    FROM (
        SELECT
            SUM(quantity * cost_price) AS customer_total
        FROM orders
        GROUP BY customer_id
    ) AS spending
)
ORDER BY total_spending DESC;

--Q30 Find products priced above the overall average unit price.
select o.product_name, o.unit_price
from orders o
where unit_price >(
			select avg(unit_price)
			from orders );

--avg price
select avg(unit_price)
			from orders;

--Q31 Use a CTE to identify the three highest-revenue months.
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS order_month,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    order_month,
    revenue
FROM monthly_revenue
ORDER BY revenue DESC
LIMIT 3;


--Q32 Find customers purchasing from at least three categories.

SELECT
    c.customer_name,
    COUNT(DISTINCT o.product_category) AS total_categories
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT o.product_category) >= 3;

--Q33 Use a CTE to calculate category revenue, cost, profit and profit margin
WITH category_totals AS (
    SELECT
        product_category,
        SUM(quantity * unit_price) AS revenue,
        SUM(quantity * cost_price) AS total_cost
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY product_category
)
SELECT
    product_category,
    revenue,
    total_cost,
    revenue - total_cost AS profit,
    ROUND(
        (revenue - total_cost) * 100.0 / NULLIF(revenue, 0), 2
    ) AS profit_margin
FROM category_totals;


--Q34 Find customers whose latest completed order is more than 90 days before the latest order date in the dataset
WITH latest_date AS (
    SELECT MAX(order_date) AS dataset_date
    FROM orders
),
customer_orders AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_completed_order
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    co.last_completed_order
FROM customer_orders co
JOIN customers c
    ON co.customer_id = c.customer_id
CROSS JOIN latest_date ld
WHERE co.last_completed_order < ld.dataset_date - INTERVAL '90 days';





--Q 35 Rank customers by spending using RANK()
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(quantity * unit_price) AS total_spending
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    cs.total_spending,
    RANK() OVER (ORDER BY cs.total_spending DESC) AS spending_rank
FROM customer_spending cs
JOIN customers c ON cs.customer_id = c.customer_id;

--Q 36 Number each customer's orders by recency using ROW_NUMBER()
SELECT
    customer_id,
    order_id,
    order_date,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date DESC
    ) AS order_number
FROM orders;

--Q37 Rank products within categories using DENSE_RANK()
WITH product_revenue AS (
    SELECT
        product_category,
        product_name,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY product_category, product_name
)
SELECT
    product_category,
    product_name,
    revenue,
    DENSE_RANK() OVER (
        PARTITION BY product_category
        ORDER BY revenue DESC
    ) AS product_rank
FROM product_revenue;

--Q38 Calculate cumulative monthly revenue
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS order_month,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    order_month,
    revenue,
    SUM(revenue) OVER (
        ORDER BY order_month
    ) AS cumulative_revenue
FROM monthly_revenue;

--Q39 Compare monthly revenue using LAG()
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS order_month,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    order_month,
    revenue,
    LAG(revenue) OVER (
        ORDER BY order_month
    ) AS previous_month_revenue
FROM monthly_revenue;

--Q40 Calculate month-over-month revenue growth (%)
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS order_month,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY DATE_TRUNC('month', order_date)
),
revenue_comparison AS (
    SELECT
        order_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY order_month
        ) AS previous_revenue
    FROM monthly_revenue
)
SELECT
    order_month,
    revenue,
    ROUND(
        (revenue - previous_revenue) * 100.0 /
        NULLIF(previous_revenue, 0), 2
    ) AS growth_percentage
FROM revenue_comparison;

--Q41 Divide customers into four spending groups using NTILE(4)
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(quantity * unit_price) AS total_spending
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    cs.total_spending,
    NTILE(4) OVER (
        ORDER BY cs.total_spending DESC
    ) AS spending_group
FROM customer_spending cs
JOIN customers c ON cs.customer_id = c.customer_id;


--Q42 Calculate each category's share of total revenue using window functions
WITH category_revenue AS (
    SELECT
        product_category,
        SUM(quantity * unit_price) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY product_category
)
SELECT
    product_category,
    revenue,
    ROUND(
        revenue * 100.0 / SUM(revenue) OVER (), 2
    ) AS revenue_percentage
FROM category_revenue;






ADVANCED BUSINESS INTELLIGENCE

--Q43 Create a monthly_sales_summary view, then select from it

A VIEW is a saved SQL query that you can access like a table.
CREATE OR REPLACE VIEW monthly_sales_summary AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(DISTINCT order_id) AS orders,
    SUM(quantity * unit_price) AS revenue,
    SUM(quantity * cost_price) AS cost,
    SUM(quantity * (unit_price - cost_price)) AS profit
FROM orders
WHERE order_status = 'Completed'
GROUP BY DATE_TRUNC('month', order_date);


To retrieve the results:
SELECT *
FROM monthly_sales_summary
ORDER BY month;


--Q44


--Q45  Segment customers into High, Medium and Low Value
These are the total completed-order spending:
- High Value: KSh 100,000 or more.
- Medium Value: KSh 30,000 to below KSh 100,000.
- Low Value: Below KSh 30,000.

WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COALESCE(SUM(o.quantity * o.unit_price), 0) AS total_spending
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
        AND o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_name
)
SELECT
    customer_name,
    total_spending,
    CASE
        WHEN total_spending >= 100000 THEN 'High Value'
        WHEN total_spending >= 30000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_spending
ORDER BY total_spending DESC;


Why choose these thresholds?

Because the thresholds create three distinct spending levels:
- High customers contribute substantial revenue and may deserve priority loyalty   benefits.
- Medium customers have potential to become high-value customers.
- Low customers can be targeted with promotions to encourage more purchases.
For a real business report, examine the spending distribution before finalising these thresholds.



--Q 46 Produce a management report
--Five customers who generate the most revenue. Top five customers by revenue

SELECT
    c.customer_name,
    SUM(o.quantity * o.unit_price) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC
LIMIT 5;



--Top five products by revenue
SELECT
    product_name,
    SUM(quantity * unit_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_name
ORDER BY total_revenue DESC
LIMIT 5;



--Most profitable product category
SELECT
    product_category,
    SUM(quantity * (unit_price - cost_price)) AS total_profit
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_category
ORDER BY total_profit DESC
LIMIT 1;


-- Lowest-revenue month

SELECT
    month,
    revenue
FROM monthly_sales_summary
ORDER BY revenue ASC
LIMIT 1;
