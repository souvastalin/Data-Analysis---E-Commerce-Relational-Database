# Data-Analysis---E-Commerce-Relational-Database
SQL for Data Analysis - E-Commerce Relational Database
## Overview
Relational SQL data analysis project completed using **PostgreSQL (pgAdmin 4)** and a 4-table normalized e-commerce database (`users`, `products`, `orders`, and `order_items`).

## Repository Contents
- `data/` — Relational CSV tables (`users.csv`, `products.csv`, `orders.csv`, `order_items.csv`).
- `sql/ecommerce_analysis.sql` — Complete PostgreSQL script covering table DDL, `WHERE`/`GROUP BY`/`HAVING`/`ORDER BY`, `INNER`/`LEFT`/`RIGHT` joins, subqueries, `SUM`/`AVG` aggregations, ARPU calculation, analytical views, and index optimization.
- `screenshots/` — 9 pgAdmin 4 query and output result screenshots verifying every SQL requirement.

## Key Analytical Findings
- **Net Revenue (Non-Cancelled):** `182,659,636.40` across `3,762` active orders (`244,540,871.31` gross including `1,238` cancelled orders).
- **Average Revenue Per User (ARPU):** `182,659.64` across all `1,000` registered users (`991` active buyers and `9` inactive users identified via `LEFT JOIN`).
- **Top Revenue Category:** **Electronics** leads all product categories in total revenue, followed by **Apparel**, **Grocery & Wellness**, and **Garden & Outdoor**.
- **Query Optimization:** Creating indexes on `orders(status)`, `orders(user_id)`, `order_items(order_id)`, and `order_items(product_id)` replaced sequential scans with index scans in `EXPLAIN ANALYZE`.

## Tools Used
- **PostgreSQL** & **pgAdmin 4**
