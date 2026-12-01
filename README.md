# Supply Chain Analytics | PostgreSQL

## Project Overview

An end-to-end SQL analytics project focused on sales performance, profitability, customer behavior, delivery efficiency, and regional business risks. The project uses PostgreSQL and DBeaver to explore supply chain data and translate analytical findings into actionable business recommendations.

## Business Objectives

- Evaluate revenue, profit, and order performance.
- Identify profitable products, categories, and customer segments.
- Assess shipping delays and regional business risks.
- Track monthly growth and cumulative performance.
- Demonstrate database design, transaction management, and query optimization.

## Tools and SQL Skills

PostgreSQL · DBeaver · Relational database design · JOINs · CTEs · Subqueries · Window functions · Set operations · CASE expressions · Views · Transactions · Indexes · EXPLAIN ANALYZE

## Database Design

The core relational model contains five tables: `customers`, `orders`, `order_items`, `products`, and `categories`. An additional `business_recommendations` table tracks proposed actions.

![Entity relationship diagram](images/erd_diagram.png)

The analytical view `vw_supply_chain` contains 5,497 order-item records. Order-level metrics use distinct order identifiers to avoid double counting.

## Executive KPIs

Canceled orders are excluded from the financial KPIs.

| Metric | Result |
|---|---:|
| Total revenue | 976,432.92 |
| Total profit | 104,087.37 |
| Total orders | 1,970 |
| Total customers | 1,877 |
| Profit margin | 10.66% |
| Average order value | 495.65 |

![Executive KPIs](images/executive_kpi.png)

## Delivery Performance

Canceled orders and canceled shipments are excluded from the delivery analysis.

| Shipping mode | Orders | Late orders | Late delivery rate |
|---|---:|---:|---:|
| First Class | 300 | 300 | 100.00% |
| Second Class | 385 | 308 | 80.00% |
| Same Day | 114 | 50 | 43.86% |
| Standard Class | 1,124 | 452 | 40.21% |

![Delivery performance](images/delivery_performance.png)

First Class and Second Class show the highest late delivery rates in the analyzed sample. These results warrant investigation of fulfillment processes and promised delivery windows; they do not establish the causes of delays.

## Business Recommendations

| Region | Risk level | Proposed action |
|---|---|---|
| Western Europe | Critical Risk | Investigate delivery delays and low profit margins. |
| Central Africa | High Risk | Review pricing, discounts, and operating costs. |
| Southeast Asia | High Risk | Improve delivery performance. |

![Business recommendations](images/business_recommendations.png)

Risk classifications use project-defined thresholds, not externally validated industry benchmarks.

## Query Optimization

Five custom indexes were created on frequently queried columns. A customer lookup was evaluated using `EXPLAIN (ANALYZE, BUFFERS)`.

| Metric | Before indexing | After indexing |
|---|---:|---:|
| Scan type | Sequential Scan | Index Scan |
| Execution time | 0.705 ms | 0.565 ms |
| Planning time | 0.199 ms | 1.747 ms |
| Shared buffer accesses | 31 | 3 |

![Before indexing](images/before_indexing.png)

![After indexing](images/after_indexing.png)

Execution time decreased by approximately 19.9% in this example, while planning time increased. These single-run measurements are illustrative, not a general performance benchmark.

## Repository Structure

```text
supply-chain-analytics/
├── data/
├── images/
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_validation.sql
│   ├── 03_business_analysis.sql
│   ├── 04_views.sql
│   ├── 05_transactions.sql
│   └── 06_performance_optimization.sql
└── README.md
```

## How to Run

1. Create a PostgreSQL database named `supply_chain_db` and connect to it using DBeaver or another PostgreSQL client.
2. Execute `sql/01_database_setup.sql`.
3. Prepare and import the source data into the five core tables in dependency order: categories, products, customers, orders, and order_items.
4. Execute `sql/02_data_validation.sql` to check data quality.
5. Execute the remaining SQL scripts in numerical order. Run the transaction examples in a test database and the indexing comparison before the custom indexes exist.

The original data preparation and import procedure is not included in the supplied SQL scripts. The dataset source, license, and import mapping must be documented before the project can be fully reproduced. Run the setup and recommendation insertion scripts on a fresh database to avoid duplicate records or existing-table errors.

## Conclusion

This project demonstrates how SQL can support supply chain decision-making, from relational database design and data validation to financial analysis, logistics risk assessment, and database performance optimization.
