"""Build the Olist e-commerce database in DuckDB and answer the business questions.

Steps:
  1. Download the raw Olist CSV files into data/raw/ (first run only)
  2. Run sql/01_load_raw.sql and sql/02_star_schema.sql
  3. Run every query in sql/03_business_questions.sql and save each
     result to results/qXX.csv (plus a combined results/results.md)

Run:  pip install -r requirements.txt
      python run_all.py
"""

import pathlib
import re
import urllib.request

import duckdb

DATA = pathlib.Path("data/raw")
RESULTS = pathlib.Path("results")
SOURCE = "https://raw.githubusercontent.com/Athospd/work-at-olist-data/master/datasets/"
FILES = [
    "olist_orders_dataset.csv", "olist_order_items_dataset.csv",
    "olist_customers_dataset.csv", "olist_sellers_dataset.csv",
    "olist_products_dataset.csv", "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv", "product_category_name_translation.csv",
]


def download():
    DATA.mkdir(parents=True, exist_ok=True)
    for name in FILES:
        target = DATA / name
        if not target.exists():
            print(f"Downloading {name} ...")
            urllib.request.urlretrieve(SOURCE + name, target)


def main():
    download()
    con = duckdb.connect("olist.duckdb")

    for script in ["sql/01_load_raw.sql", "sql/02_star_schema.sql"]:
        con.execute(pathlib.Path(script).read_text())
        print(f"Ran {script}")
    print(con.sql("SELECT * FROM dq_checks"))

    # Split the questions file on its "-- Qn: title" lines
    text = pathlib.Path("sql/03_business_questions.sql").read_text()
    parts = re.split(r"^-- (Q\d+): (.*)$", text, flags=re.M)
    RESULTS.mkdir(exist_ok=True)
    report = ["# Query results\n"]

    for i in range(1, len(parts), 3):
        qid, title, query = parts[i], parts[i + 1].strip(), parts[i + 2]
        df = con.sql(query).df()
        df.to_csv(RESULTS / f"{qid.lower()}.csv", index=False)
        report.append(f"## {qid}: {title}\n\n{df.to_markdown(index=False)}\n")
        print(f"\n{qid}: {title}\n{df.to_string(index=False)}")

    (RESULTS / "results.md").write_text("\n".join(report))
    print("\nSaved results to results/")


if __name__ == "__main__":
    main()
