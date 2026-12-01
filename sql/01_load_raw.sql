-- 01_load_raw.sql
-- Load the raw Olist CSV files (data/raw/) into staging tables.
-- Raw tables keep the source data unchanged; cleaning happens in 02.

CREATE OR REPLACE TABLE raw_orders    AS SELECT * FROM read_csv_auto('data/raw/olist_orders_dataset.csv');
CREATE OR REPLACE TABLE raw_items     AS SELECT * FROM read_csv_auto('data/raw/olist_order_items_dataset.csv');
CREATE OR REPLACE TABLE raw_customers AS SELECT * FROM read_csv_auto('data/raw/olist_customers_dataset.csv');
CREATE OR REPLACE TABLE raw_sellers   AS SELECT * FROM read_csv_auto('data/raw/olist_sellers_dataset.csv');
CREATE OR REPLACE TABLE raw_products  AS SELECT * FROM read_csv_auto('data/raw/olist_products_dataset.csv');
CREATE OR REPLACE TABLE raw_payments  AS SELECT * FROM read_csv_auto('data/raw/olist_order_payments_dataset.csv');
CREATE OR REPLACE TABLE raw_category_translation AS
    SELECT * FROM read_csv_auto('data/raw/product_category_name_translation.csv');

-- Reviews contain free-text comments with line breaks and quotes,
-- so they are read as text with explicit quoting rules.
CREATE OR REPLACE TABLE raw_reviews AS
SELECT review_id,
       order_id,
       TRY_CAST(review_score AS INTEGER) AS review_score
FROM read_csv('data/raw/olist_order_reviews_dataset.csv',
              header = true, quote = '"', escape = '"', all_varchar = true)
WHERE TRY_CAST(review_score AS INTEGER) BETWEEN 1 AND 5;
