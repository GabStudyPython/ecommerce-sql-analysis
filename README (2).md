# E-Commerce Sales Analysis

SQL project analysing customer orders, product performance, and revenue trends across a simulated e-commerce dataset. Built using PostgreSQL 18 and pgAdmin 4.

---

## Overview

The dataset covers 5 customers, 6 products, and 8 orders across Q1–Q2 2024. The analysis focuses on metrics that matter in a real e-commerce context: revenue by category, monthly trends, customer lifetime value, and refund behaviour.

---

## Schema

```
customers ──< orders ──< order_items >── products
```

| Table | Description |
|-------|-------------|
| `customers` | Customer profiles with country and signup date |
| `products` | Product catalogue with category and price |
| `orders` | Order records with fulfilment status |
| `order_items` | Line items linking orders to products |

---

## Queries

| # | Analysis | Techniques |
|---|----------|------------|
| 1 | Total revenue (completed orders) | `SUM`, `JOIN`, `WHERE` |
| 2 | Revenue and units by product category | `GROUP BY`, `ORDER BY` |
| 3 | Monthly revenue trend | Date formatting, time-series aggregation |
| 4 | Top 3 products by revenue | `LIMIT`, multi-table joins |
| 5 | Customer lifetime value | `COUNT DISTINCT`, aggregation per customer |
| 6 | Customers with no completed orders | `LEFT JOIN`, `NULL` filtering |
| 7 | Refund rate by month | `CASE WHEN`, conditional aggregation |
| 8 | Average order value by country | CTE, nested aggregation |

---

## Key Findings

- Electronics generated the highest category revenue despite lower unit volume.
- Alice had the highest lifetime value across the period.
- The only refund occurred in February, giving a 50% refund rate that month.
- South Korean customers had the highest average order value.

---

## Setup

1. Create a database called `ecommerce` in pgAdmin.
2. Open the Query Tool with `ecommerce` selected.
3. Run `ecommerce_analysis.sql` — this creates the schema, loads the data, and runs all 8 queries.

**Environment:** PostgreSQL 18 · pgAdmin 4

---

## Author

Gabriel Lita
