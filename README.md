# Olist E-Commerce SQL Analysis

PostgreSQL analysis of the Brazilian Olist e-commerce dataset (~100k orders, 2016-2018).

## Repo contents

- `schema.sql` - full schema for all 9 tables (structure only)
- `data/samples/` - first 1000 rows per table, for inspection
- `queries/` - analysis queries

## Questions answered

**1. Does late delivery drive bad reviews?** Buckets orders by days past the estimated delivery date and compares average review scores.

**2. What is the true repeat purchase rate?** Olist assigns a new `customer_id` per order; `customer_unique_id` identifies the actual person. Using the wrong key reports a near-zero repeat rate.

**3. How concentrated is revenue by category?** Revenue and order volume per category with a cumulative share window function. The top 20 categories account for ~84% of revenue.

## Running it

Full dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

```
createdb olist_db
psql -d olist_db -f schema.sql
# load the Kaggle CSVs, then:
psql -d olist_db -f queries/01_delivery_vs_review.sql
```

Samples in `data/samples/` are the first 1000 rows of each table, not a random sample.
