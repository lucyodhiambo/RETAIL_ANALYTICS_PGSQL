# Business Insights with Source Questions and SQL

**Rules applied in every query:** Completed orders only; revenue = `quantity * unit_price * (1 - discount/100.0)`; cost = `quantity * cost_price`; profit = revenue − cost; "today" = the latest `order_date` in the data (2026-09-30).

**Setup used by Insights 3 and 4:** the `monthly_sales_summary` view from **Q43**.

```sql
-- Q43: monthly_sales_summary view
CREATE OR REPLACE VIEW monthly_sales_summary AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(*) AS orders,
    SUM(quantity * unit_price * (1 - discount / 100.0)) AS revenue,
    SUM(quantity * cost_price) AS cost,
    SUM(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price) AS profit
FROM orders
WHERE order_status = 'Completed'
GROUP BY DATE_TRUNC('month', order_date);
```

---

## Insight 1: Discounts are eroding profit

**Source:** Extra analysis built on the revenue and profit rules used in **Q13** and **Q33**. It is not one of the 46 numbered questions.

**Script 1a: total discount given vs total profit**

```sql
SELECT
    ROUND(SUM(quantity * unit_price)
        - SUM(quantity * unit_price * (1 - discount / 100.0)), 0) AS discount_given,
    ROUND((SUM(quantity * unit_price)
        - SUM(quantity * unit_price * (1 - discount / 100.0))) * 100.0
        / SUM(quantity * unit_price), 2) AS pct_of_gross_sales,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0)
        - quantity * cost_price), 0) AS total_profit
FROM orders
WHERE order_status = 'Completed';
```

| discount_given | pct_of_gross_sales | total_profit |
|---|---|---|
| 1,522,246 | 5.93 | 2,890,922 |

**Script 1b: margin by discount band**

```sql
SELECT
    CASE WHEN discount = 0  THEN '0%'
         WHEN discount <= 10 THEN '1-10%'
         WHEN discount <= 20 THEN '11-20%'
         ELSE '21%+' END AS discount_band,
    COUNT(*) AS orders,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0)), 0) AS revenue,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price) * 100.0
        / NULLIF(SUM(quantity * unit_price * (1 - discount / 100.0)), 0), 1) AS margin_pct
FROM orders
WHERE order_status = 'Completed'
GROUP BY 1
ORDER BY MIN(discount);
```

| discount_band | orders | revenue | margin_pct |
|---|---|---|---|
| 0% | 306 | 11,373,328 | 17.5 |
| 1-10% | 231 | 9,659,704 | 9.6 |
| 11-20% | 86 | 2,749,223 | 0.7 |
| 21%+ | 11 | 373,117 | -12.0 |

---

## Insight 2: Big-ticket items drive sales volume, not profit

**Source:** **Q33** (category revenue, cost, profit and margin), plus extra analysis at product level (related to **Q37** and **Q46**).

**Script 2a: Q33, category revenue, cost, profit and margin**

```sql
WITH category_totals AS (
    SELECT
        product_category,
        SUM(quantity * unit_price * (1 - discount / 100.0)) AS revenue,
        SUM(quantity * cost_price) AS cost
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY product_category
)
SELECT
    product_category,
    ROUND(revenue, 0) AS revenue,
    ROUND(cost, 0) AS cost,
    ROUND(revenue - cost, 0) AS profit,
    ROUND((revenue - cost) * 100.0 / NULLIF(revenue, 0), 1) AS margin_pct
FROM category_totals
ORDER BY revenue DESC;
```

| product_category | revenue | cost | profit | margin_pct |
|---|---|---|---|---|
| Mobile Phones | 6,942,061 | 6,213,300 | 728,761 | 10.5 |
| Computing | 6,596,222 | 5,896,200 | 700,022 | 10.6 |
| Electronics | 5,515,359 | 4,968,000 | 547,359 | 9.9 |
| Home Appliances | 4,024,234 | 3,566,200 | 458,034 | 11.4 |
| Accessories | 1,077,496 | 620,750 | 456,746 | 42.4 |

**Script 2b: margin by product (extra analysis)**

```sql
SELECT
    product_name,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0)), 0) AS revenue,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price), 0) AS profit,
    ROUND(SUM(quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price) * 100.0
        / NULLIF(SUM(quantity * unit_price * (1 - discount / 100.0)), 0), 1) AS margin_pct
FROM orders
WHERE order_status = 'Completed'
GROUP BY product_name
ORDER BY margin_pct;
```

Lowest margins: Hotpoint Refrigerator 4.0%, Samsung 55in TV 4.6%, Hisense 43in TV 5.3%, iPhone 13 6.2%. Highest: Oraimo Earbuds 50.7%, Anker 20W Charger 50.6%, Logitech Wireless Mouse 47.4%.

**Script 2c: share of revenue and profit**

```sql
SELECT
    ROUND(SUM(CASE WHEN product_name IN ('iPhone 13','Hotpoint Refrigerator',
          'Samsung 55in Smart TV','Hisense 43in Smart TV') THEN revenue END) * 100.0 / SUM(revenue), 1) AS big4_revenue_share,
    ROUND(SUM(CASE WHEN product_name IN ('iPhone 13','Hotpoint Refrigerator',
          'Samsung 55in Smart TV','Hisense 43in Smart TV') THEN profit END) * 100.0 / SUM(profit), 1) AS big4_profit_share,
    ROUND(SUM(CASE WHEN product_category = 'Accessories' THEN revenue END) * 100.0 / SUM(revenue), 1) AS accessories_revenue_share,
    ROUND(SUM(CASE WHEN product_category = 'Accessories' THEN profit END) * 100.0 / SUM(profit), 1) AS accessories_profit_share
FROM (
    SELECT product_name, product_category,
           quantity * unit_price * (1 - discount / 100.0) AS revenue,
           quantity * unit_price * (1 - discount / 100.0) - quantity * cost_price AS profit
    FROM orders
    WHERE order_status = 'Completed'
) t;
```

| big4_revenue_share | big4_profit_share | accessories_revenue_share | accessories_profit_share |
|---|---|---|---|
| 40.0 | 17.4 | 4.5 | 15.8 |

---

## Insight 3: Sales are growing strongly, with a seasonal peak

**Source:** **Q40** (month-over-month growth), **Q31** (three highest-revenue months) and **Q43** (the view), plus a year-over-year comparison.

**Script 3a: Q40, month-over-month revenue growth**

```sql
WITH revenue_comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_sales_summary
)
SELECT
    month,
    ROUND(revenue, 0) AS revenue,
    ROUND((revenue - previous_revenue) * 100.0 / NULLIF(previous_revenue, 0), 1) AS growth_pct
FROM revenue_comparison
ORDER BY month;
```

Key rows: Dec 2025 revenue 2,027,121 (+59.7%); Jan 2026 revenue 322,433 (**-84.1%**), the lowest month in the data.

**Script 3b: Q31, three highest-revenue months**

```sql
SELECT month, ROUND(revenue, 0) AS revenue
FROM monthly_sales_summary
ORDER BY revenue DESC
LIMIT 3;
```

| month | revenue |
|---|---|
| 2026-08-01 | 2,242,034 |
| 2026-09-01 | 2,092,445 |
| 2026-06-01 | 2,038,372 |

**Script 3c: yearly and Q3 comparison**

```sql
SELECT EXTRACT(YEAR FROM month) AS year, ROUND(SUM(revenue), 0) AS revenue
FROM monthly_sales_summary
GROUP BY 1
ORDER BY 1;

SELECT
    ROUND(SUM(revenue) FILTER (WHERE month BETWEEN '2025-07-01' AND '2025-09-01'), 0) AS q3_2025,
    ROUND(SUM(revenue) FILTER (WHERE month BETWEEN '2026-07-01' AND '2026-09-01'), 0) AS q3_2026,
    ROUND(SUM(revenue) FILTER (WHERE month BETWEEN '2026-07-01' AND '2026-09-01') * 100.0
        / SUM(revenue) FILTER (WHERE month BETWEEN '2025-07-01' AND '2025-09-01') - 100, 0) AS growth_pct
FROM monthly_sales_summary;
```

| year | revenue |
|---|---|
| 2025 (12 months) | 11,323,287 |
| 2026 (Jan–Sep only) | 12,832,085 |

| q3_2025 | q3_2026 | growth_pct |
|---|---|---|
| 3,260,096 | 5,862,271 | 80 |

---

## Insight 4: Revenue is concentrated in a few customers

**Source:** **Q24** (10 highest-spending customers), **Q27** (average spending by segment) and a concentration analysis related to **Q35** and **Q41**.

**Script 4a: Q24, top customers (showing the top 8)**

```sql
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 0) AS total_spending
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name, c.customer_segment
ORDER BY SUM(o.quantity * o.unit_price * (1 - o.discount / 100.0)) DESC
LIMIT 10;
```

| customer_name | segment | total_spending |
|---|---|---|
| Brian Chebet | Retail | 848,119 |
| Peter Ndungu | Retail | 790,230 |
| Lucy Njoroge | Retail | 767,881 |
| Nancy Korir | Retail | 702,546 |
| Purity Ochieng | Retail | 698,922 |
| Beatrice Nduta | Retail | 696,259 |
| Achieng Wekesa | **VIP** | 686,585 |
| Grace Mwangi | Retail | 667,692 |

Only 1 of the top 8 customers is labelled VIP.

**Script 4b: concentration of revenue**

```sql
WITH customer_spending AS (
    SELECT customer_id,
           SUM(quantity * unit_price * (1 - discount / 100.0)) AS spend
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
),
ranked AS (
    SELECT spend, ROW_NUMBER() OVER (ORDER BY spend DESC) AS rn
    FROM customer_spending
)
SELECT
    COUNT(*) AS buyers,
    ROUND(SUM(spend) FILTER (WHERE rn <= 15) * 100.0 / SUM(spend), 1) AS top15_pct,
    ROUND(SUM(spend) FILTER (WHERE rn <= 30) * 100.0 / SUM(spend), 1) AS top30_pct
FROM ranked;
```

| buyers | top15_pct | top30_pct |
|---|---|---|
| 132 | 41.9 | 66.0 |

**Script 4c: Q27, average customer spending by segment**

```sql
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_segment,
        COALESCE(SUM(o.quantity * o.unit_price * (1 - o.discount / 100.0)), 0) AS spend
    FROM customers c
    LEFT JOIN orders o
        ON o.customer_id = c.customer_id AND o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_segment
)
SELECT customer_segment, ROUND(AVG(spend), 0) AS avg_spend
FROM customer_spending
GROUP BY customer_segment
ORDER BY avg_spend DESC;
```

| customer_segment | avg_spend |
|---|---|
| VIP | 253,252 |
| Corporate | 170,654 |
| Retail | 141,124 |

---

## Insight 5: Many valuable customers have gone quiet

**Source:** **Q34** (customers whose latest completed order is more than 90 days before the latest order date in the dataset).

**Script 5a: Q34, lapsed customers, largest first**

```sql
WITH latest AS (
    SELECT MAX(order_date) AS dataset_date FROM orders
),
last_order AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_completed_order,
        SUM(quantity * unit_price * (1 - discount / 100.0)) AS lifetime_revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
)
SELECT
    c.customer_name,
    l.last_completed_order,
    ld.dataset_date - l.last_completed_order AS days_inactive,
    ROUND(l.lifetime_revenue, 0) AS lifetime_revenue
FROM last_order l
JOIN customers c ON c.customer_id = l.customer_id
CROSS JOIN latest ld
WHERE ld.dataset_date - l.last_completed_order > 90
ORDER BY l.lifetime_revenue DESC;
```

Returns 47 customers. Top three:

| customer_name | last_completed_order | days_inactive | lifetime_revenue |
|---|---|---|---|
| Janet Korir | 2026-06-08 | 114 | 593,882 |
| Diana Kiprop | 2026-06-24 | 98 | 529,880 |
| Achieng Kiprop | 2026-01-02 | 271 | 321,994 |

**Script 5b: summary of lapsed customers**

```sql
WITH latest AS (SELECT MAX(order_date) AS d FROM orders),
last_order AS (
    SELECT customer_id,
           MAX(order_date) AS last_d,
           SUM(quantity * unit_price * (1 - discount / 100.0)) AS revenue
    FROM orders
    WHERE order_status = 'Completed'
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS buyers,
    COUNT(*) FILTER (WHERE (SELECT d FROM latest) - last_d > 90) AS lapsed_customers,
    ROUND(SUM(revenue) FILTER (WHERE (SELECT d FROM latest) - last_d > 90), 0) AS lapsed_lifetime_revenue
FROM last_order;
```

| buyers | lapsed_customers | lapsed_lifetime_revenue |
|---|---|---|
| 132 | 47 | 4,595,913 |

---

## Summary: which questions each insight uses

| Insight | Questions | Extra analysis |
|---|---|---|
| 1. Discounts erode profit | Q13, Q33 (rules) | Discount-band margins |
| 2. Big-ticket items vs profit | Q33, Q37, Q46 | Product margins, profit shares |
| 3. Growth and seasonality | Q31, Q40, Q43 | Year-over-year and Q3 comparison |
| 4. Customer concentration | Q24, Q27, Q35, Q41 | Top 15 / top 30 revenue share |
| 5. Lapsed customers | Q34 | Lapsed totals |
