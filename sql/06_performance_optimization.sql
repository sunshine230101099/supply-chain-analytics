-- Supply Chain Analytics | PostgreSQL

-- Run before custom indexes exist to obtain a valid baseline.
-- Execution plans and timings depend on the environment.

-- Query 34: Query performance before indexing

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM orders
WHERE customer_id = 14340;

-- Query 35: Create performance indexes

CREATE INDEX IF NOT EXISTS idx_orders_customer_id
ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_order_date
ON orders(order_date);

CREATE INDEX IF NOT EXISTS idx_orders_region
ON orders(region);

CREATE INDEX IF NOT EXISTS idx_order_items_order_id
ON order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id
ON order_items(product_id);

ANALYZE orders;
ANALYZE order_items;

-- Query 36: Query performance after indexing

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM orders
WHERE customer_id = 14340;

SELECT COUNT(*) AS total_records
FROM vw_supply_chain;

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = current_schema()
    AND tablename IN ('orders', 'order_items')
ORDER BY tablename, indexname;
