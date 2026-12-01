-- 03_business_questions.sql
-- Twelve business questions answered with SQL.
-- Revenue = price of items in delivered orders (freight excluded unless stated).
-- Each query starts with a "-- Q" line; run_all.py saves each result to results/.

-- Q1: How did monthly revenue grow? (LAG window function)
WITH monthly AS (
    SELECT d.year_month,
           ROUND(SUM(f.price), 0) AS revenue
    FROM fact_order_items f
    JOIN dim_date d ON f.purchase_date = d.date_key
    WHERE f.order_status = 'delivered'
      AND d.year_month BETWEEN '2017-01' AND '2018-08'   -- full months only
    GROUP BY d.year_month
)
SELECT year_month,
       revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year_month))
             / LAG(revenue) OVER (ORDER BY year_month), 1) AS growth_pct
FROM monthly
ORDER BY year_month;

-- Q2: Which product categories bring the most revenue, and what share of the total? (window SUM)
SELECT p.category,
       ROUND(SUM(f.price), 0) AS revenue,
       ROUND(100.0 * SUM(f.price) / SUM(SUM(f.price)) OVER (), 1) AS share_pct
FROM fact_order_items f
JOIN dim_product p USING (product_id)
WHERE f.order_status = 'delivered'
GROUP BY p.category
ORDER BY revenue DESC
LIMIT 10;

-- Q3: What are the top 3 categories in each of the 5 biggest states? (ROW_NUMBER per group)
WITH state_category AS (
    SELECT c.state, p.category, ROUND(SUM(f.price), 0) AS revenue
    FROM fact_order_items f
    JOIN dim_customer c USING (customer_id)
    JOIN dim_product  p USING (product_id)
    WHERE f.order_status = 'delivered'
    GROUP BY c.state, p.category
),
top_states AS (
    SELECT state FROM state_category
    GROUP BY state ORDER BY SUM(revenue) DESC LIMIT 5
),
ranked AS (
    SELECT sc.*,
           ROW_NUMBER() OVER (PARTITION BY sc.state ORDER BY sc.revenue DESC) AS rank_in_state
    FROM state_category sc
    JOIN top_states USING (state)
)
SELECT state, rank_in_state, category, revenue
FROM ranked
WHERE rank_in_state <= 3
ORDER BY state, rank_in_state;

-- Q4: Which states have the slowest and latest deliveries? (order-level CTE)
WITH orders AS (
    SELECT DISTINCT f.order_id, c.state, f.delivery_days, f.is_late
    FROM fact_order_items f
    JOIN dim_customer c USING (customer_id)
    WHERE f.order_status = 'delivered' AND f.delivery_days IS NOT NULL
)
SELECT state,
       COUNT(*)                                  AS orders,
       ROUND(AVG(delivery_days), 1)              AS avg_delivery_days,
       ROUND(100.0 * AVG(is_late::INTEGER), 1)   AS late_pct
FROM orders
GROUP BY state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;

-- Q5: Do late deliveries hurt customer reviews?
WITH orders AS (
    SELECT DISTINCT order_id, is_late, review_score
    FROM fact_order_items
    WHERE order_status = 'delivered' AND is_late IS NOT NULL AND review_score IS NOT NULL
)
SELECT CASE WHEN is_late THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(*)                                             AS orders,
       ROUND(AVG(review_score), 2)                          AS avg_review,
       ROUND(100.0 * AVG((review_score <= 2)::INTEGER), 1) AS bad_review_pct
FROM orders
GROUP BY 1
ORDER BY 1;

-- Q6: How many customers come back for a second order?
WITH customer_orders AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT f.order_id) AS orders
    FROM fact_order_items f
    JOIN dim_customer c USING (customer_id)
    WHERE f.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*)                                    AS customers,
       SUM((orders > 1)::INTEGER)                  AS repeat_customers,
       ROUND(100.0 * AVG((orders > 1)::INTEGER), 2) AS repeat_rate_pct
FROM customer_orders;

-- Q7: RFM segmentation: who are the most valuable customers? (NTILE)
WITH customer_stats AS (
    SELECT c.customer_unique_id,
           DATE_DIFF('day', MAX(f.purchase_date), DATE '2018-09-01') AS recency_days,
           COUNT(DISTINCT f.order_id)                               AS frequency,
           SUM(f.price)                                             AS monetary
    FROM fact_order_items f
    JOIN dim_customer c USING (customer_id)
    WHERE f.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,   -- 4 = most recent
           NTILE(4) OVER (ORDER BY monetary)          AS m_score    -- 4 = highest spend
    FROM customer_stats
)
SELECT CASE
         WHEN r_score >= 3 AND m_score >= 3 THEN '1 Champions (recent, high spend)'
         WHEN r_score <= 2 AND m_score >= 3 THEN '2 At risk (high spend, not recent)'
         WHEN r_score >= 3 AND m_score <= 2 THEN '3 Promising (recent, low spend)'
         ELSE '4 Lost (old, low spend)'
       END                                   AS segment,
       COUNT(*)                              AS customers,
       ROUND(AVG(monetary), 0)               AS avg_spend,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct
FROM scored
GROUP BY 1
ORDER BY 1;

-- Q8: Who are the top sellers, and are their customers happy? (RANK)
SELECT RANK() OVER (ORDER BY SUM(f.price) DESC) AS seller_rank,
       LEFT(f.seller_id, 8)                       AS seller,
       s.state,
       COUNT(DISTINCT f.order_id)                 AS orders,
       ROUND(SUM(f.price), 0)                     AS revenue,
       ROUND(AVG(f.review_score), 2)              AS avg_review
FROM fact_order_items f
JOIN dim_seller s USING (seller_id)
WHERE f.order_status = 'delivered'
GROUP BY f.seller_id, s.state
ORDER BY seller_rank
LIMIT 10;

-- Q9: How do customers pay?
SELECT payment_type,
       COUNT(DISTINCT order_id)                                   AS orders,
       ROUND(100.0 * COUNT(DISTINCT order_id)
             / SUM(COUNT(DISTINCT order_id)) OVER (), 1)          AS share_pct,
       ROUND(AVG(payment_installments), 1)                        AS avg_installments,
       ROUND(AVG(payment_value), 2)                               AS avg_payment
FROM raw_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY orders DESC;

-- Q10: Running total of 2017 revenue: when did it pass 50%? (cumulative SUM)
WITH monthly AS (
    SELECT d.month, SUM(f.price) AS revenue
    FROM fact_order_items f
    JOIN dim_date d ON f.purchase_date = d.date_key
    WHERE f.order_status = 'delivered' AND d.year = 2017
    GROUP BY d.month
)
SELECT month,
       ROUND(revenue, 0)                                                   AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 0)                        AS running_total,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY month) / SUM(revenue) OVER (), 1) AS pct_of_year
FROM monthly
ORDER BY month;

-- Q11: How expensive is shipping by state? (freight as % of order value)
SELECT c.state,
       COUNT(DISTINCT f.order_id)                                  AS orders,
       ROUND(SUM(f.price) / COUNT(DISTINCT f.order_id), 2)         AS avg_order_value,
       ROUND(100.0 * SUM(f.freight_value) / SUM(f.price), 1)       AS freight_pct_of_price
FROM fact_order_items f
JOIN dim_customer c USING (customer_id)
WHERE f.order_status = 'delivered'
GROUP BY c.state
HAVING COUNT(DISTINCT f.order_id) >= 500
ORDER BY freight_pct_of_price DESC
LIMIT 10;

-- Q12: Do weekend orders differ from weekday orders?
WITH orders AS (
    SELECT f.order_id, d.is_weekend, SUM(f.price) AS order_value
    FROM fact_order_items f
    JOIN dim_date d ON f.purchase_date = d.date_key
    WHERE f.order_status = 'delivered'
    GROUP BY f.order_id, d.is_weekend
)
SELECT CASE WHEN is_weekend THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       COUNT(*)                                                AS orders,
       ROUND(COUNT(*) / CASE WHEN is_weekend THEN 2.0 ELSE 5.0 END
             / (SELECT COUNT(DISTINCT DATE_TRUNC('week', purchase_date))
                FROM fact_order_items), 1)                     AS orders_per_day,
       ROUND(AVG(order_value), 2)                              AS avg_order_value
FROM orders
GROUP BY is_weekend
ORDER BY day_type;
