set search_path to retail;

-- Q1 Retrieve all customer records.
select * from customers;

-- Q2 Display customer names, cities, and segments.
select customer_name, city, customer_segment
from customers;

-- Q3 Find customers living in Nairobi.
select customer_id, customer_name, city
from customers
where city = 'Nairobi';

-- Q4 Find customers registered after January 1, 2025.
select customer_id, customer_name, registration_date
from customers
where registration_date > '2025-01-01'
order by registration_date;

-- Q5 Display all unique customer cities.
select distinct city
from customers
order by city;

-- Q6 Retrieve the 10 most recent orders.
select *
from orders
order by order_date desc, order_id desc
limit 10;

-- Q7 Find orders with unit prices above KSh 10,000.
select order_id, product_name, unit_price
from orders
where unit_price > 10000;

-- Q8 Find customers whose names start with A.
select customer_id, customer_name
from customers
where customer_name ilike 'A%';

-- Q9 Retrieve orders with quantities between 2 and 5.
select order_id, product_name, quantity
from orders
where quantity between 2 and 5;

-- Q10 Find orders paid through M-Pesa.
select *
from orders
where payment_method = 'M-Pesa';



-- Q11 Count all customers.
select count(*) as total_customers
from customers;

-- Q12 Count all orders (every status).
select count(*) as total_orders
from orders;

-- Q13 Calculate completed-order revenue.
select round(sum(quantity * unit_price * (1 - discount / 100.0)), 2) as completed_revenue
from orders
where order_status = 'Completed';

-- Q14 Calculate the average completed-order value.
select round(avg(quantity * unit_price * (1 - discount / 100.0)), 2) as avg_completed_order_value
from orders
where order_status = 'Completed';

-- Q15 Find the highest and lowest product prices.
select max(unit_price) as highest_price,
       min(unit_price) as lowest_price
from orders;

-- Q16 Calculate revenue by product category.
select product_category,
       round(sum(quantity * unit_price * (1 - discount / 100.0)), 2) as revenue
from orders
where order_status = 'Completed'
group by product_category
order by revenue desc;

-- Q17 Count customers by city.
select city, count(*) as total_customers
from customers
group by city
order by total_customers desc;

-- Q18 Calculate quantity sold by product (Completed orders).
select product_name, sum(quantity) as units_sold
from orders
where order_status = 'Completed'
group by product_name
order by units_sold desc;

-- Q19 Find categories generating more than KSh 100,000 in revenue.
select product_category,
       round(sum(quantity * unit_price * (1 - discount / 100.0)), 2) as revenue
from orders
where order_status = 'Completed'
group by product_category
having sum(quantity * unit_price * (1 - discount / 100.0)) > 100000
order by revenue desc;

-- Q20 Calculate the percentage of cancelled orders (all orders in the denominator).
select round(count(*) filter (where order_status = 'Cancelled') * 100.0 / count(*), 2) as cancelled_pct
from orders;



-- Q21 Display orders with customer names and cities.
select o.order_id, o.order_date, c.customer_name, c.city,
       o.product_name, o.order_status
from orders o
inner join customers c on c.customer_id = o.customer_id
order by o.order_id;

-- Q22 Calculate total spending by customer (Completed orders).
select c.customer_id, c.customer_name,
       round(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 2) as total_spending
from customers c
inner join orders o on o.customer_id = c.customer_id
where o.order_status = 'Completed'
group by c.customer_id, c.customer_name
order by total_spending desc;

-- Q23 Identify customers who have never ordered.
select c.customer_id, c.customer_name, c.city, c.customer_segment
from customers c
left join orders o on o.customer_id = c.customer_id
where o.order_id is null
order by c.customer_id;

-- Q24 Find the 10 highest-spending customers.
select c.customer_id, c.customer_name, c.customer_segment,
       round(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 2) as total_spending
from customers c
inner join orders o on o.customer_id = c.customer_id
where o.order_status = 'Completed'
group by c.customer_id, c.customer_name, c.customer_segment
order by total_spending desc
limit 10;

-- Q25 Calculate revenue by customer city.
select c.city,
       round(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 2) as revenue
from customers c
inner join orders o on o.customer_id = c.customer_id
where o.order_status = 'Completed'
group by c.city
order by revenue desc;

-- Q26 Identify customers with more than five orders (every status).
select c.customer_id, c.customer_name, count(o.order_id) as order_count
from customers c
left join orders o on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name
having count(o.order_id) > 5
order by order_count desc;

-- Q27 Calculate average customer spending by segment.
-- Step 1: total completed spending per customer (0 if none). Step 2: average per segment.
with customer_spending as (
    select c.customer_id, c.customer_segment,
           coalesce(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 0) as spend
    from customers c
    left join orders o
           on o.customer_id = c.customer_id and o.order_status = 'Completed'
    group by c.customer_id, c.customer_segment
)
select customer_segment,
       count(*) as customers,
       round(avg(spend), 2) as avg_customer_spending
from customer_spending
group by customer_segment
order by avg_customer_spending desc;

-- Q28 Identify the most popular category among VIP customers (by number of orders).
select o.product_category, count(*) as vip_orders
from orders o
inner join customers c on c.customer_id = o.customer_id
where c.customer_segment = 'VIP'
group by o.product_category
order by vip_orders desc
limit 1;



-- Q29 Customers spending above the average total spending per purchasing customer.
with customer_total as (
    select customer_id,
           sum(quantity * unit_price * (1 - discount / 100.0)) as total_spending
    from orders
    where order_status = 'Completed'
    group by customer_id
)
select c.customer_id, c.customer_name, round(ct.total_spending, 2) as total_spending
from customer_total ct
inner join customers c on c.customer_id = ct.customer_id
where ct.total_spending > (select avg(total_spending) from customer_total)
order by ct.total_spending desc;

-- Q30 Products priced above the overall average unit price.
select distinct product_name, unit_price
from orders
where unit_price > (select avg(unit_price) from orders)
order by unit_price desc;

-- Q31 Use a CTE to identify the three highest-revenue months.
with monthly_revenue as (
    select date_trunc('month', order_date)::date as month,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by date_trunc('month', order_date)
)
select month, round(revenue, 2) as revenue
from monthly_revenue
order by revenue desc
limit 3;

-- Q32 Customers purchasing from at least three categories (Completed orders).
select c.customer_id, c.customer_name,
       count(distinct o.product_category) as categories_bought
from customers c
inner join orders o on o.customer_id = c.customer_id
where o.order_status = 'Completed'
group by c.customer_id, c.customer_name
having count(distinct o.product_category) >= 3
order by categories_bought desc, c.customer_id;

-- Q33 Use a CTE to calculate category revenue, cost, profit and profit margin.
with category_totals as (
    select product_category,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue,
           sum(quantity * cost_price) as cost
    from orders
    where order_status = 'Completed'
    group by product_category
)
select product_category,
       round(revenue, 2) as revenue,
       round(cost, 2) as cost,
       round(revenue - cost, 2) as profit,
       round((revenue - cost) / nullif(revenue, 0) * 100, 2) as profit_margin_pct
from category_totals
order by profit desc;

-- Q34 Customers whose latest completed order is more than 90 days before
--     the latest order date in the dataset.
with dataset_end as (
    select max(order_date) as last_date from orders
),
last_completed as (
    select customer_id, max(order_date) as last_completed_order
    from orders
    where order_status = 'Completed'
    group by customer_id
)
select c.customer_id, c.customer_name, lc.last_completed_order,
       d.last_date - lc.last_completed_order as days_since_last_order
from last_completed lc
inner join customers c on c.customer_id = lc.customer_id
cross join dataset_end d
where d.last_date - lc.last_completed_order > 90
order by days_since_last_order desc;


-- Q35 Rank customers by spending using RANK().
with customer_spending as (
    select customer_id,
           sum(quantity * unit_price * (1 - discount / 100.0)) as total_spending
    from orders
    where order_status = 'Completed'
    group by customer_id
)
select c.customer_name,
       round(cs.total_spending, 2) as total_spending,
       rank() over (order by cs.total_spending desc) as spending_rank
from customer_spending cs
inner join customers c on c.customer_id = cs.customer_id
order by spending_rank;

-- Q36 Number each customer's orders by recency using ROW_NUMBER() (1 = most recent).
select customer_id, order_id, order_date,
       row_number() over (
           partition by customer_id
           order by order_date desc, order_id desc
       ) as order_recency
from orders
order by customer_id, order_recency;

-- Q37 Rank products within categories using DENSE_RANK().
with product_revenue as (
    select product_category, product_name,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by product_category, product_name
)
select product_category, product_name,
       round(revenue, 2) as revenue,
       dense_rank() over (partition by product_category order by revenue desc) as rank_in_category
from product_revenue
order by product_category, rank_in_category;

-- Q38 Calculate cumulative monthly revenue.
with monthly_revenue as (
    select date_trunc('month', order_date)::date as month,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by date_trunc('month', order_date)
)
select month,
       round(revenue, 2) as revenue,
       round(sum(revenue) over (order by month), 2) as cumulative_revenue
from monthly_revenue
order by month;

-- Q39 Compare monthly revenue using LAG().
with monthly_revenue as (
    select date_trunc('month', order_date)::date as month,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by date_trunc('month', order_date)
)
select month,
       round(revenue, 2) as revenue,
       round(lag(revenue) over (order by month), 2) as previous_month_revenue
from monthly_revenue
order by month;

-- Q40 Calculate month-over-month revenue growth (%).
with monthly_revenue as (
    select date_trunc('month', order_date)::date as month,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by date_trunc('month', order_date)
),
with_prev as (
    select month, revenue,
           lag(revenue) over (order by month) as previous_revenue
    from monthly_revenue
)
select month,
       round(revenue, 2) as revenue,
       round((revenue - previous_revenue) / nullif(previous_revenue, 0) * 100, 2) as growth_pct
from with_prev
order by month;

-- Q41 Divide customers into four spending groups using NTILE(4) (1 = highest spenders).
with customer_spending as (
    select customer_id,
           sum(quantity * unit_price * (1 - discount / 100.0)) as total_spending
    from orders
    where order_status = 'Completed'
    group by customer_id
)
select c.customer_name,
       round(cs.total_spending, 2) as total_spending,
       ntile(4) over (order by cs.total_spending desc) as spending_group
from customer_spending cs
inner join customers c on c.customer_id = cs.customer_id
order by cs.total_spending desc;

-- Q42 Calculate each category's share of total revenue using window functions.
with category_revenue as (
    select product_category,
           sum(quantity * unit_price * (1 - discount / 100.0)) as revenue
    from orders
    where order_status = 'Completed'
    group by product_category
)
select product_category,
       round(revenue, 2) as revenue,
       round(revenue * 100.0 / sum(revenue) over (), 2) as revenue_share_pct
from category_revenue
order by revenue desc;



-- Q43 Create a monthly_sales_summary view, then select from it.
create or replace view monthly_sales_summary as
select date_trunc('month', order_date)::date as month,
       count(*) as orders,
       sum(quantity * unit_price * (1 - discount / 100.0)) as revenue,
       sum(quantity * cost_price) as cost,
       sum(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price) as profit
from orders
where order_status = 'Completed'
group by date_trunc('month', order_date);

select month, orders,
       round(revenue, 2) as revenue,
       round(cost, 2) as cost,
       round(profit, 2) as profit
from monthly_sales_summary
order by month;

-- Q44 PL/pgSQL function: completed-order revenue for a customer (0 if none / unknown ID).
create or replace function get_customer_revenue(p_customer_id integer)
returns numeric as $$
declare
    v_revenue numeric;
begin
    select coalesce(sum(quantity * unit_price * (1 - discount / 100.0)), 0)
    into v_revenue
    from orders
    where customer_id = p_customer_id
      and order_status = 'Completed';
    return round(v_revenue, 2);
end;
$$ language plpgsql;

-- An existing customer (customer 33, Brian Chebet)
select get_customer_revenue(33) as revenue_customer_33;
-- An ID that does not exist (must return 0)
select get_customer_revenue(9999) as revenue_customer_9999;

-- Q45 Segment customers into High, Medium and Low Value.
-- Thresholds were chosen from the spending distribution of the 132 buyers
-- (25th percentile ~ KSh 35,000; 75th percentile ~ KSh 255,000):
--   High   : KSh 250,000 or more       (roughly the top quarter of buyers)
--   Medium : KSh 35,000 to < 250,000   (the middle half)
--   Low    : below KSh 35,000          (bottom quarter, incl. customers who never bought)
with customer_spending as (
    select c.customer_id, c.customer_name,
           coalesce(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 0) as total_spending
    from customers c
    left join orders o
           on o.customer_id = c.customer_id and o.order_status = 'Completed'
    group by c.customer_id, c.customer_name
)
select customer_id, customer_name,
       round(total_spending, 2) as total_spending,
       case when total_spending >= 250000 then 'High Value'
            when total_spending >= 35000  then 'Medium Value'
            else 'Low Value' end as value_tier
from customer_spending
order by total_spending desc;

-- Q45 (summary): customers and revenue per tier.
with customer_spending as (
    select c.customer_id,
           coalesce(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 0) as total_spending
    from customers c
    left join orders o
           on o.customer_id = c.customer_id and o.order_status = 'Completed'
    group by c.customer_id
),
tiers as (
    select total_spending,
           case when total_spending >= 250000 then 'High Value'
                when total_spending >= 35000  then 'Medium Value'
                else 'Low Value' end as value_tier
    from customer_spending
)
select value_tier,
       count(*) as customers,
       round(sum(total_spending), 0) as revenue,
       round(sum(total_spending) * 100.0 / sum(sum(total_spending)) over (), 1) as revenue_share_pct
from tiers
group by value_tier
order by min(total_spending) desc;

-- Q46 Management report.
-- 46a Top five customers by revenue
select c.customer_name,
       round(sum(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 2) as revenue
from customers c
inner join orders o on o.customer_id = c.customer_id
where o.order_status = 'Completed'
group by c.customer_id, c.customer_name
order by revenue desc
limit 5;

-- 46b Top five products by revenue
select product_name,
       round(sum(quantity * unit_price * (1 - discount / 100.0)), 2) as revenue
from orders
where order_status = 'Completed'
group by product_name
order by revenue desc
limit 5;

-- 46c Most profitable category
select product_category,
       round(sum(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price), 2) as profit
from orders
where order_status = 'Completed'
group by product_category
order by profit desc
limit 1;

-- 46d Lowest-revenue month
select month, round(revenue, 2) as revenue
from monthly_sales_summary
order by revenue asc
limit 1;
