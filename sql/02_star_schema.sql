-- 02_star_schema.sql
-- Build a star schema for analysis:
--   fact_order_items  (one row per item sold)
--   dim_customer, dim_seller, dim_product, dim_date

-- ---------- Dimensions ----------

-- customer_id is per order; customer_unique_id identifies the real person,
-- which is needed to measure repeat customers.
CREATE OR REPLACE TABLE dim_customer AS
SELECT customer_id,
       customer_unique_id,
       customer_city  AS city,
       customer_state AS state
FROM raw_customers;

CREATE OR REPLACE TABLE dim_seller AS
SELECT seller_id,
       seller_city  AS city,
       seller_state AS state
FROM raw_sellers;

-- Translate category names from Portuguese to English; label missing ones.
CREATE OR REPLACE TABLE dim_product AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       p.product_weight_g AS weight_g
FROM raw_products p
LEFT JOIN raw_category_translation t
       ON p.product_category_name = t.product_category_name;

CREATE OR REPLACE TABLE dim_date AS
SELECT CAST(d AS DATE)          AS date_key,
       YEAR(d)                  AS year,
       MONTH(d)                 AS month,
       STRFTIME(d, '%Y-%m')     AS year_month,
       DAYNAME(d)               AS weekday,
       ISODOW(d) IN (6, 7)      AS is_weekend
FROM generate_series(DATE '2016-09-01', DATE '2018-12-31', INTERVAL 1 DAY) AS t(d);

-- ---------- Fact table ----------

-- One review score per order (a few orders have more than one review).
CREATE OR REPLACE TABLE order_review AS
SELECT order_id, AVG(review_score) AS review_score
FROM raw_reviews
GROUP BY order_id;

CREATE OR REPLACE TABLE fact_order_items AS
SELECT i.order_id,
       i.order_item_id,
       o.customer_id,
       i.product_id,
       i.seller_id,
       CAST(o.order_purchase_timestamp AS DATE)                        AS purchase_date,
       o.order_status,
       i.price,
       i.freight_value,
       i.price + i.freight_value                                       AS item_total,
       DATE_DIFF('day', o.order_purchase_timestamp,
                 o.order_delivered_customer_date)                      AS delivery_days,
       o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late,
       r.review_score
FROM raw_items i
JOIN raw_orders o        ON i.order_id = o.order_id
LEFT JOIN order_review r ON i.order_id = r.order_id;

-- ---------- Data quality checks ----------
-- Every fact row must link to a customer, product, seller and date.
CREATE OR REPLACE TABLE dq_checks AS
SELECT 'fact rows'                             AS check_name, COUNT(*) AS value FROM fact_order_items
UNION ALL
SELECT 'rows without a customer', COUNT(*) FROM fact_order_items f
    LEFT JOIN dim_customer c USING (customer_id) WHERE c.customer_id IS NULL
UNION ALL
SELECT 'rows without a product', COUNT(*) FROM fact_order_items f
    LEFT JOIN dim_product p USING (product_id) WHERE p.product_id IS NULL
UNION ALL
SELECT 'rows without a seller', COUNT(*) FROM fact_order_items f
    LEFT JOIN dim_seller s USING (seller_id) WHERE s.seller_id IS NULL
UNION ALL
SELECT 'rows without a date', COUNT(*) FROM fact_order_items f
    LEFT JOIN dim_date d ON f.purchase_date = d.date_key WHERE d.date_key IS NULL;
