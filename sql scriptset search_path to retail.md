***sql scriptset search\_path to retail;***

***--Section A — SQL fundamentals*** 

***-—Q1 Retrieve all customer records.***



***select \* from customers;***



***--Q2 Display customer names, cities, and segments.***

***select  customer\_name, city, customer\_segment***

***from customers;***



***-- Q3 Find customers living in Nairobi.***

***select customer\_name, city*** 

***from customers***

***where city ='Nairobi';***



***-- Q4 Find customers registered after January 1, 2025.***

***select customer\_name, registration\_date*** 

***from customers***

***where registration\_date > '2025-01-01';***



***--Q5 Display all unique customer cities.***

***select distinct(city)*** 

***from customers ;***



***--Q6 Retrieve the 10 most recent orders.***

***select \* from orders;***



***select order\_id, order\_date***

***from orders*** 

***order by order\_date desc***

***limit 10;***



***--Q7 Find orders with unit prices above KSh 10,000.***

***select order\_id, unit\_price***

***from orders***

***where unit\_price > 10000;***



***--Q8 Find customers whose names start with A.***

***select customer\_name***

***from customers*** 

***where customer\_name ilike 'A%';***



***--Q9 Retrieve orders with quantities between 2 and 5.***

***select order\_id, quantity***

***from orders*** 

***where quantity between 2 and 5;***



***--Q10 Find orders paid through M-Pesa.***

***select \****

***from orders*** 

***where payment\_method = 'M-Pesa';***











***--Section B — Aggregation and grouping*** 

***-—Q11  Count all customers.***

***select count(customer\_id) as all\_customers***

***from customers ;***



***--Q12 Count all orders.***

***select count(order\_id) as all\_orders*** 

***from orders;***



***-- Q13 Calculate completed-order revenue.***

***select  sum(quantity \* unit\_price) as total\_revenue***

***from orders***

***where order\_status ='Completed';***



***--Q14  Calculate the average completed-order value.***

***SELECT***

&#x20;   ***AVG(quantity \* unit\_price) AS average\_order\_value***

***FROM orders***

***WHERE order\_status = 'Completed';***



***--Q15 Find the highest and lowest product prices.***



***SELECT***

&#x20;   ***MAX(unit\_price) AS highest\_price,***

&#x20;   ***MIN(unit\_price) AS lowest\_price***

***FROM orders;***



***--Q16 Calculate revenue by product category.***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***SUM(quantity \* unit\_price) AS total\_revenue***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_category***

***ORDER BY total\_revenue DESC;***





***--Q17 Count customers by city.***

***SELECT***

&#x20;   ***city,***

&#x20;   ***COUNT(customer\_id) AS total\_customers***

***FROM customers***

***GROUP BY city***

***ORDER BY total\_customers DESC;***



***--Q18 Calculate quantity sold by product.***

***SELECT***

&#x20;   ***product\_name,***

&#x20;   ***SUM(quantity) AS total\_quantity\_sold***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_name***

***ORDER BY total\_quantity\_sold DESC;***



***--Q19 Find categories generating more than KSh 100,000 in revenue.***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***SUM(quantity \* unit\_price) AS total\_revenue***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_category***

***HAVING SUM(quantity \* unit\_price) > 100000***

***ORDER BY total\_revenue DESC;***



***--Q20 Calculate the percentage of cancelled orders.***

***SELECT***

&#x20;   ***COUNT(\*) FILTER (***

&#x20;       ***WHERE order\_status = 'Cancelled'***

&#x20;   ***) \* 100.0 / COUNT(\*) AS cancelled\_percentage***

***FROM orders;***







***SECTION C***



***--Q21 Display orders with customer names and cities.***

***SELECT***

&#x20;   ***o.order\_id,***

&#x20;   ***o.order\_date,***

&#x20;   ***c.customer\_name,***

&#x20;   ***c.city***

***FROM orders o***

***INNER JOIN customers c***

&#x20;   ***ON o.customer\_id = c.customer\_id;***





***--Q22 Calculate total spending by customer.***

***select c.customer\_name, avg(quantity \* cost\_price) as total\_total***

***from customers c***

***right join orders o on c.customer\_id=o.customer\_id***

***group by customer\_name;***



***--Q23 Identify customers who have never ordered.***

***select c.customer\_name  ,o.order\_id***

***from customers c***

***left join orders o on c.customer\_id= o.customer\_id***

***where order\_id is null;***



***--Q24 Find the 10 highest-spending customers.***

***select c.customer\_name, avg(quantity \* cost\_price) as total\_spending***

***from customers c***

***right join orders o on c.customer\_id=o.customer\_id***

***group by customer\_name***

***order by total\_spending desc***

***limit 10;***



***--Q25Calculate revenue by customer city.***

***select c.city, avg(quantity \* cost\_price) as revenue***

***from customers c***

***right join orders o on c.customer\_id=o.customer\_id***

***group by city;***



***--Q26 Identify customers with more than five orders.***

***seleCt c.customer\_name, count(o.order\_id) as number\_of\_orders***

***from customers c***

***left join orders o on c.customer\_id=o.customer\_id***

***group by c.customer\_name***

***having count(o.order\_id) > 5;***



***--Q27 Calculate average customer spending by segment***

***select c.customer\_segment, avg(o.quantity \* o.cost\_price) as avg\_customer\_spendingseg***

***from customers c***

***left join orders o on c.customer\_id = o.customer\_id***

***group by customer\_segment;***



***--Q28 Identify the most popular category among VIP customers.***

***select o.product\_category, c.customer\_segment***

***from customers c***

***left join orders o on c.customer\_id = o.customer\_id*** 

***where c.customer\_segment ='VIP'***

***group by o.product\_category,c.customer\_segment ;***











***--Section D — Subqueries and CTEs*** 

***-—Q29  Find customers spending above the average total spending per purchasing customer.***

***SELECT***

&#x20;   ***c.customer\_id,***

&#x20;   ***c.customer\_name,***

&#x20;   ***SUM(o.quantity \* o.cost\_price) AS total\_spending***

***FROM customers c***

***INNER JOIN orders o***

&#x20;   ***ON c.customer\_id = o.customer\_id***

***GROUP BY c.customer\_id, c.customer\_name***

***HAVING SUM(o.quantity \* o.cost\_price) >***

***(***

&#x20;   ***SELECT AVG(customer\_total)***

&#x20;   ***FROM (***

&#x20;       ***SELECT***

&#x20;           ***SUM(quantity \* cost\_price) AS customer\_total***

&#x20;       ***FROM orders***

&#x20;       ***GROUP BY customer\_id***

&#x20;   ***) AS spending***

***)***

***ORDER BY total\_spending DESC;***



***--Q30 Find products priced above the overall average unit price.***

***select o.product\_name, o.unit\_price***

***from orders o***

***where unit\_price >(***

&#x09;		***select avg(unit\_price)***

&#x09;		***from orders );***



***--avg price***

***select avg(unit\_price)***

&#x09;		***from orders;***



***--Q31 Use a CTE to identify the three highest-revenue months.***

***WITH monthly\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***DATE\_TRUNC('month', order\_date) AS order\_month,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY DATE\_TRUNC('month', order\_date)***

***)***

***SELECT***

&#x20;   ***order\_month,***

&#x20;   ***revenue***

***FROM monthly\_revenue***

***ORDER BY revenue DESC***

***LIMIT 3;***





***--Q32 Find customers purchasing from at least three categories.***



***SELECT***

&#x20;   ***c.customer\_name,***

&#x20;   ***COUNT(DISTINCT o.product\_category) AS total\_categories***

***FROM customers c***

***JOIN orders o***

&#x20;   ***ON c.customer\_id = o.customer\_id***

***GROUP BY c.customer\_id, c.customer\_name***

***HAVING COUNT(DISTINCT o.product\_category) >= 3;***



***--Q33 Use a CTE to calculate category revenue, cost, profit and profit margin***

***WITH category\_totals AS (***

&#x20;   ***SELECT***

&#x20;       ***product\_category,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue,***

&#x20;       ***SUM(quantity \* cost\_price) AS total\_cost***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY product\_category***

***)***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***revenue,***

&#x20;   ***total\_cost,***

&#x20;   ***revenue - total\_cost AS profit,***

&#x20;   ***ROUND(***

&#x20;       ***(revenue - total\_cost) \* 100.0 / NULLIF(revenue, 0), 2***

&#x20;   ***) AS profit\_margin***

***FROM category\_totals;***





***--Q34 Find customers whose latest completed order is more than 90 days before the latest order date in the dataset***

***WITH latest\_date AS (***

&#x20;   ***SELECT MAX(order\_date) AS dataset\_date***

&#x20;   ***FROM orders***

***),***

***customer\_orders AS (***

&#x20;   ***SELECT***

&#x20;       ***customer\_id,***

&#x20;       ***MAX(order\_date) AS last\_completed\_order***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY customer\_id***

***)***

***SELECT***

&#x20;   ***c.customer\_name,***

&#x20;   ***co.last\_completed\_order***

***FROM customer\_orders co***

***JOIN customers c***

&#x20;   ***ON co.customer\_id = c.customer\_id***

***CROSS JOIN latest\_date ld***

***WHERE co.last\_completed\_order < ld.dataset\_date - INTERVAL '90 days';***











***--Q 35 Rank customers by spending using RANK()***

***WITH customer\_spending AS (***

&#x20;   ***SELECT***

&#x20;       ***customer\_id,***

&#x20;       ***SUM(quantity \* unit\_price) AS total\_spending***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY customer\_id***

***)***

***SELECT***

&#x20;   ***c.customer\_name,***

&#x20;   ***cs.total\_spending,***

&#x20;   ***RANK() OVER (ORDER BY cs.total\_spending DESC) AS spending\_rank***

***FROM customer\_spending cs***

***JOIN customers c ON cs.customer\_id = c.customer\_id;***



***--Q 36 Number each customer's orders by recency using ROW\_NUMBER()***

***SELECT***

&#x20;   ***customer\_id,***

&#x20;   ***order\_id,***

&#x20;   ***order\_date,***

&#x20;   ***ROW\_NUMBER() OVER (***

&#x20;       ***PARTITION BY customer\_id***

&#x20;       ***ORDER BY order\_date DESC***

&#x20;   ***) AS order\_number***

***FROM orders;***



***--Q37 Rank products within categories using DENSE\_RANK()***

***WITH product\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***product\_category,***

&#x20;       ***product\_name,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY product\_category, product\_name***

***)***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***product\_name,***

&#x20;   ***revenue,***

&#x20;   ***DENSE\_RANK() OVER (***

&#x20;       ***PARTITION BY product\_category***

&#x20;       ***ORDER BY revenue DESC***

&#x20;   ***) AS product\_rank***

***FROM product\_revenue;***



***--Q38 Calculate cumulative monthly revenue***

***WITH monthly\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***DATE\_TRUNC('month', order\_date) AS order\_month,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY DATE\_TRUNC('month', order\_date)***

***)***

***SELECT***

&#x20;   ***order\_month,***

&#x20;   ***revenue,***

&#x20;   ***SUM(revenue) OVER (***

&#x20;       ***ORDER BY order\_month***

&#x20;   ***) AS cumulative\_revenue***

***FROM monthly\_revenue;***



***--Q39 Compare monthly revenue using LAG()***

***WITH monthly\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***DATE\_TRUNC('month', order\_date) AS order\_month,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY DATE\_TRUNC('month', order\_date)***

***)***

***SELECT***

&#x20;   ***order\_month,***

&#x20;   ***revenue,***

&#x20;   ***LAG(revenue) OVER (***

&#x20;       ***ORDER BY order\_month***

&#x20;   ***) AS previous\_month\_revenue***

***FROM monthly\_revenue;***



***--Q40 Calculate month-over-month revenue growth (%)***

***WITH monthly\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***DATE\_TRUNC('month', order\_date) AS order\_month,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY DATE\_TRUNC('month', order\_date)***

***),***

***revenue\_comparison AS (***

&#x20;   ***SELECT***

&#x20;       ***order\_month,***

&#x20;       ***revenue,***

&#x20;       ***LAG(revenue) OVER (***

&#x20;           ***ORDER BY order\_month***

&#x20;       ***) AS previous\_revenue***

&#x20;   ***FROM monthly\_revenue***

***)***

***SELECT***

&#x20;   ***order\_month,***

&#x20;   ***revenue,***

&#x20;   ***ROUND(***

&#x20;       ***(revenue - previous\_revenue) \* 100.0 /***

&#x20;       ***NULLIF(previous\_revenue, 0), 2***

&#x20;   ***) AS growth\_percentage***

***FROM revenue\_comparison;***



***--Q41 Divide customers into four spending groups using NTILE(4)***

***WITH customer\_spending AS (***

&#x20;   ***SELECT***

&#x20;       ***customer\_id,***

&#x20;       ***SUM(quantity \* unit\_price) AS total\_spending***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY customer\_id***

***)***

***SELECT***

&#x20;   ***c.customer\_name,***

&#x20;   ***cs.total\_spending,***

&#x20;   ***NTILE(4) OVER (***

&#x20;       ***ORDER BY cs.total\_spending DESC***

&#x20;   ***) AS spending\_group***

***FROM customer\_spending cs***

***JOIN customers c ON cs.customer\_id = c.customer\_id;***





***--Q42 Calculate each category's share of total revenue using window functions***

***WITH category\_revenue AS (***

&#x20;   ***SELECT***

&#x20;       ***product\_category,***

&#x20;       ***SUM(quantity \* unit\_price) AS revenue***

&#x20;   ***FROM orders***

&#x20;   ***WHERE order\_status = 'Completed'***

&#x20;   ***GROUP BY product\_category***

***)***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***revenue,***

&#x20;   ***ROUND(***

&#x20;       ***revenue \* 100.0 / SUM(revenue) OVER (), 2***

&#x20;   ***) AS revenue\_percentage***

***FROM category\_revenue;***











### 

### ***ADVANCED BUSINESS INTELLIGENCE***



***--Q43 Create a monthly\_sales\_summary view, then select from it***



***A VIEW is a saved SQL query that you can access like a table.***

***CREATE OR REPLACE VIEW monthly\_sales\_summary AS***

***SELECT***

&#x20;   ***DATE\_TRUNC('month', order\_date)::DATE AS month,***

&#x20;   ***COUNT(DISTINCT order\_id) AS orders,***

&#x20;   ***SUM(quantity \* unit\_price) AS revenue,***

&#x20;   ***SUM(quantity \* cost\_price) AS cost,***

&#x20;   ***SUM(quantity \* (unit\_price - cost\_price)) AS profit***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY DATE\_TRUNC('month', order\_date);***





***To retrieve the results:***

***SELECT \****

***FROM monthly\_sales\_summary***

***ORDER BY month;***





***--Q44*** 





***--Q45  Segment customers into High, Medium and Low Value***

***These are the total completed-order spending:***

***- High Value: KSh 100,000 or more.***

***- Medium Value: KSh 30,000 to below KSh 100,000.***

***- Low Value: Below KSh 30,000.***



***WITH customer\_spending AS (***

&#x20;   ***SELECT***

&#x20;       ***c.customer\_id,***

&#x20;       ***c.customer\_name,***

&#x20;       ***COALESCE(SUM(o.quantity \* o.unit\_price), 0) AS total\_spending***

&#x20;   ***FROM customers c***

&#x20;   ***LEFT JOIN orders o***

&#x20;       ***ON c.customer\_id = o.customer\_id***

&#x20;       ***AND o.order\_status = 'Completed'***

&#x20;   ***GROUP BY c.customer\_id, c.customer\_name***

***)***

***SELECT***

&#x20;   ***customer\_name,***

&#x20;   ***total\_spending,***

&#x20;   ***CASE***

&#x20;       ***WHEN total\_spending >= 100000 THEN 'High Value'***

&#x20;       ***WHEN total\_spending >= 30000 THEN 'Medium Value'***

&#x20;       ***ELSE 'Low Value'***

&#x20;   ***END AS customer\_segment***

***FROM customer\_spending***

***ORDER BY total\_spending DESC;***





***Why choose these thresholds?***



***Because the thresholds create three distinct spending levels:***

***- High customers contribute substantial revenue and may deserve priority loyalty   benefits.***

***- Medium customers have potential to become high-value customers.***

***- Low customers can be targeted with promotions to encourage more purchases.***

***For a real business report, examine the spending distribution before finalising these thresholds.***







***--Q 46 Produce a management report***

***--Five customers who generate the most revenue. Top five customers by revenue***



***SELECT***

&#x20;   ***c.customer\_name,***

&#x20;   ***SUM(o.quantity \* o.unit\_price) AS total\_revenue***

***FROM customers c***

***JOIN orders o***

&#x20;   ***ON c.customer\_id = o.customer\_id***

***WHERE o.order\_status = 'Completed'***

***GROUP BY c.customer\_id, c.customer\_name***

***ORDER BY total\_revenue DESC***

***LIMIT 5;***







***--Top five products by revenue***

***SELECT***

&#x20;   ***product\_name,***

&#x20;   ***SUM(quantity \* unit\_price) AS total\_revenue***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_name***

***ORDER BY total\_revenue DESC***

***LIMIT 5;***







***--Most profitable product category***

***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***SUM(quantity \* (unit\_price - cost\_price)) AS total\_profit***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_category***

***ORDER BY total\_profit DESC***

***LIMIT 1;***





***-- Lowest-revenue month***



***SELECT***

&#x20;   ***month,***

&#x20;   ***revenue***

***FROM monthly\_sales\_summary***

***ORDER BY revenue ASC***

***LIMIT 1;***



***/\****

### ***Business Insights – Retail Analytics***



***1. Revenue Performance by Product Category***



***Finding: The highest-revenue product category generated KSh \[amount].***



***Why it matters: This identifies the category contributing the most to the business's sales revenue.***



***Recommendation: Prioritise stock availability and marketing for high-performing categories while reviewing the performance of lower-revenue categories.***





***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***SUM(quantity \* unit\_price) AS total\_revenue***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_category***

***ORDER BY total\_revenue DESC;***













***2. Best-Selling Products***



***Finding: \[Product name] recorded the highest quantity sold, with \[number] units.***



***Why it matters: This indicates which products have the strongest customer demand.***



***Recommendation: Maintain sufficient inventory of popular products and investigate what makes them attractive to customers.***





***SELECT***

&#x20;   ***product\_name,***

&#x20;   ***SUM(quantity) AS units\_sold***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_name***

***ORDER BY units\_sold DESC***

***LIMIT 5;***







***3. Customer Distribution by City***



***Finding: \[City] had the highest number of registered customers, with \[number] customers.***



***Why it matters: Understanding where customers are concentrated helps the business identify its strongest markets.***



***Recommendation: Focus customer engagement and marketing activities in high-customer-concentration cities while exploring opportunities in less represented locations.***







***SELECT***

&#x20;   ***city,***

&#x20;   ***COUNT(\*) AS total\_customers***

***FROM customers***

***GROUP BY city***

***ORDER BY total\_customers DESC;***









***4. Order Status Performance***



***Finding: \[Number] orders were completed, \[number] were pending, and \[number] were cancelled.***



***Why it matters: Order status reveals how effectively the business converts customer orders into completed sales.***



***Recommendation: Investigate the reasons for cancellations and pending orders, and improve order follow-up and fulfilment processes.***





***SELECT***

&#x20;   ***order\_status,***

&#x20;   ***COUNT(\*) AS total\_orders***

***FROM orders***

***GROUP BY order\_status***

***ORDER BY total\_orders DESC;***













***5. Profitability by Product Category***



***Finding: \[Category] generated the highest gross profit of KSh \[amount].***



***Why it matters: High revenue does not always mean high profitability. Comparing revenue with product costs helps identify the categories that contribute most to profit.***



***Recommendation: Protect margins in profitable categories and review pricing, purchasing costs, and discounts in lower-profit categories.***





***SELECT***

&#x20;   ***product\_category,***

&#x20;   ***SUM(quantity \* (unit\_price - cost\_price)) AS gross\_profit***

***FROM orders***

***WHERE order\_status = 'Completed'***

***GROUP BY product\_category***

***ORDER BY gross\_profit DESC;***

***\*/***











































