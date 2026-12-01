# E-commerce SQL Analysis (Olist, 100K orders)

**A star-schema data warehouse in DuckDB and 12 business questions answered with SQL: CTEs, joins and window functions**

## Business context
[Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) is a Brazilian e-commerce marketplace. Its public dataset covers about **100,000 orders (2016–2018)** with customers, sellers, products, payments and reviews across 8 tables. The goal is to answer questions a marketplace manager would ask about growth, customers, delivery and sellers.

## Data model: star schema
Raw CSVs are loaded into staging tables (`sql/01_load_raw.sql`), then reshaped into a star schema (`sql/02_star_schema.sql`):

```mermaid
erDiagram
    fact_order_items }o--|| dim_customer : customer_id
    fact_order_items }o--|| dim_product  : product_id
    fact_order_items }o--|| dim_seller   : seller_id
    fact_order_items }o--|| dim_date     : purchase_date
    fact_order_items {
        string order_id
        int order_item_id
        date purchase_date
        string order_status
        float price
        float freight_value
        int delivery_days
        bool is_late
        float review_score
    }
    dim_customer { string customer_id  string customer_unique_id  string city  string state }
    dim_product  { string product_id  string category  int weight_g }
    dim_seller   { string seller_id  string city  string state }
    dim_date     { date date_key  int year  int month  string year_month  bool is_weekend }
```

- **Grain:** one row per item sold (112,650 rows).
- **Cleaning:** product categories translated from Portuguese to English; reviews with multi-line comments parsed safely; one review score per order.
- **Data quality checks:** every fact row links to a customer, product, seller and date (0 orphan rows).

## 12 business questions
All queries are in [`sql/03_business_questions.sql`](sql/03_business_questions.sql); full outputs are in [`results/results.md`](results/results.md).

| # | Question | SQL techniques |
|---|---|---|
| 1 | How did monthly revenue grow? | CTE, `LAG` |
| 2 | Which categories bring the most revenue? | aggregation, window `SUM() OVER ()` |
| 3 | Top 3 categories in each of the 5 biggest states | `ROW_NUMBER() OVER (PARTITION BY ...)` |
| 4 | Which states have the slowest and latest deliveries? | CTE, `HAVING` |
| 5 | Do late deliveries hurt reviews? | `CASE`, conditional averages |
| 6 | How many customers come back? | customer-level CTE |
| 7 | RFM customer segmentation | `NTILE`, multi-step CTEs |
| 8 | Top sellers and their review scores | `RANK` |
| 9 | How do customers pay? | window share of total |
| 10 | Running total of 2017 revenue | cumulative `SUM() OVER (ORDER BY ...)` |
| 11 | How expensive is shipping by state? | ratios, `HAVING` |
| 12 | Weekend vs. weekday orders | date dimension, subquery |

## Key findings
- **Late deliveries destroy satisfaction:** late orders average a **2.55** review score vs. **4.28** for on-time orders, and **55%** of late orders get a 1–2 star review (vs. 10%). Delivery reliability is the biggest lever for reviews.
- **Very few customers return:** only **3.0%** of customers ever place a second order, so growth depends almost entirely on new customers. Retention is the biggest opportunity.
- **High-spending customers are slipping away:** the "at risk" segment (high spend, not recent) holds **41%** of revenue, about as much as the active "champions" (42%). A win-back campaign could protect a large share of revenue.
- **Strong growth with a Black Friday spike:** revenue grew from about R$112K (Jan 2017) to about R$978K per month (May 2018), with a **+52%** jump in November 2017.
- **The north and northeast wait longest and pay most for shipping:** e.g. Maranhão (MA) averages **21.5 days** to deliver, **19.7%** of orders arrive late, and freight adds **26%** to the price.
- **Credit cards dominate:** **75%** of orders, paid in an average of **3.5 installments**.
- **Top categories:** health & beauty (9.3% of revenue), watches & gifts (8.8%) and bed, bath & table (7.7%).

## Project structure
```
sql/01_load_raw.sql            load raw CSVs into staging tables
sql/02_star_schema.sql         build dimensions, fact table and data-quality checks
sql/03_business_questions.sql  12 business questions
run_all.py                     downloads the data, runs all SQL, saves results
results/                       one CSV per question + results.md
```

## How to run
```bash
pip install -r requirements.txt
python run_all.py
```
The script downloads the raw data (about 120 MB) into `data/raw/` on the first run, builds `olist.duckdb`, and writes the query results to `results/`. The SQL is standard and runs with small changes on PostgreSQL.

## Tools
SQL (DuckDB) · Python · star-schema data modeling

---
*Built by Mahmuda Akhter Nishu · [LinkedIn](https://www.linkedin.com/in/mahmuda-nishu)*
