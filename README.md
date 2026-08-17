# E-Commerce Analytics Dashboard — PostgreSQL + Power BI

End-to-end BI pipeline on the Olist Brazilian e-commerce dataset (~100k orders, 2016–2018), modelled in PostgreSQL and reported in Power BI over a DirectQuery connection.

## Architecture

Raw CSVs → PostgreSQL star schema → consolidated BI views → Power BI (DirectQuery) → 9 report pages

## Data layer (PostgreSQL)

- **9 tables** loaded from Kaggle CSVs: orders, order_items, order_payments, order_reviews, customers, sellers, products, geolocation, category translation
- **Star schema** — one fact table keyed to dimension tables via primary/foreign key constraints
- **Bulk loading** via `\copy`. The geolocation file (~1M rows, 60 MB) exceeds pgAdmin's import size limit, so it was split into 10 chunks of 100k rows and loaded from the terminal
- **B-tree indexes** on join and filter keys to cut lookup cost on large tables

## Optimisation layer (BI views)

Connecting all 9 tables directly to Power BI in DirectQuery mode means every visual fires SQL across ~70 columns and millions of rows — visibly laggy.

Instead, the tables are joined into a small set of views and finally into a single consolidated fact view exposing only the ~20 columns the report actually needs. Power BI connects to that one view.

## Report layer (Power BI)

**Connection mode:** DirectQuery — data stays in Postgres, so inserts are reflected in the report without a full reimport. Import mode caches a copy and is faster but stale; Live Connection isn't available for Postgres on Power BI Desktop.

**Date dimension** built in DAX and related one-to-many to the purchase date.

**Measures (~25)** grouped into display folders:

- Base — Revenue, GMV, Orders, Distinct Customers, Items Sold, AOV, Items per Order, Avg Rating
- Time intelligence — YTD Revenue, Last Year Revenue, YoY %, Rolling 30-Day Revenue
- Delivery — Delivered Orders, Late Orders, On-Time %, Avg Delivery Days, Late %
- Reviews — Positive Review %, Negative Review %, review bucket (calculated column)
- Payments — Payment Value, Avg Installments
- Sellers — Seller count, Revenue per Seller

**Report pages (9):**

1. Executive overview — KPI cards, revenue trend, top categories, revenue by state, order status
2. Sales trends — revenue vs last year, rolling 30-day KPI, YTD area chart, category × year matrix
3. Category & product — treemap revenue share, AOV vs orders scatter, top categories by rating
4. Customer geography — revenue by customer state, top states and cities, state × category matrix
5. Delivery & logistics — late orders by month, avg delivery days by category, late % by state
6. Reviews — rating distribution, avg rating by category, rating for late vs on-time orders
7. Payments — payment type share, avg installments by type, payment value trend
8. Sellers — seller count, revenue per seller, top sellers, seller state × category
9. Drill-through — category-level detail page with back navigation

## Repo contents

- `schema.sql` — full schema for all 9 tables
- `data/samples/` — first 1000 rows per table, for inspection
- `queries/` — analysis queries

Full dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
