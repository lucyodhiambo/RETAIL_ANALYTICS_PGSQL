
/*
Business Insights – Retail Analytics

1. Revenue Performance by Product Category

Finding: The highest-revenue product category generated KSh [amount].

Why it matters: This identifies the category contributing the most to the business's sales revenue.

Recommendation: Prioritise stock availability and marketing for high-performing categories while reviewing the performance of lower-revenue categories.


SELECT
    product_category,
    SUM(quantity * unit_price) AS total_revenue
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_category
ORDER BY total_revenue DESC;






2. Best-Selling Products

Finding: [Product name] recorded the highest quantity sold, with [number] units.

Why it matters: This indicates which products have the strongest customer demand.

Recommendation: Maintain sufficient inventory of popular products and investigate what makes them attractive to customers.


SELECT
    product_name,
    SUM(quantity) AS units_sold
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_name
ORDER BY units_sold DESC
LIMIT 5;



3. Customer Distribution by City

Finding: [City] had the highest number of registered customers, with [number] customers.

Why it matters: Understanding where customers are concentrated helps the business identify its strongest markets.

Recommendation: Focus customer engagement and marketing activities in high-customer-concentration cities while exploring opportunities in less represented locations.



SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;




4. Order Status Performance

Finding: [Number] orders were completed, [number] were pending, and [number] were cancelled.

Why it matters: Order status reveals how effectively the business converts customer orders into completed sales.

Recommendation: Investigate the reasons for cancellations and pending orders, and improve order follow-up and fulfilment processes.


SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;






5. Profitability by Product Category

Finding: [Category] generated the highest gross profit of KSh [amount].

Why it matters: High revenue does not always mean high profitability. Comparing revenue with product costs helps identify the categories that contribute most to profit.

Recommendation: Protect margins in profitable categories and review pricing, purchasing costs, and discounts in lower-profit categories.


SELECT
    product_category,
    SUM(quantity * (unit_price - cost_price)) AS gross_profit
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_category
ORDER BY gross_profit DESC;
*/
