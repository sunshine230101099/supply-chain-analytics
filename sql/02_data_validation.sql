-- Supply Chain Analytics | PostgreSQL

-- Data quality validation (added for portfolio packaging).
-- Import the prepared data into categories, products, customers, orders,
-- and order_items before running this file. Original import/cleaning SQL was not supplied.
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

-- Check missing values in analytical fields.
SELECT COUNT(*) FILTER (WHERE order_status IS NULL) AS missing_order_status,
       COUNT(*) FILTER (WHERE delivery_status IS NULL) AS missing_delivery_status,
       COUNT(*) FILTER (WHERE late_risk IS NULL) AS missing_late_risk,
       COUNT(*) FILTER (WHERE actual_days IS NULL OR scheduled_days IS NULL) AS missing_delivery_days
FROM orders;
SELECT COUNT(*) FILTER (WHERE net_sales IS NULL) AS missing_net_sales,
       COUNT(*) FILTER (WHERE profit IS NULL) AS missing_profit
FROM order_items;

-- Compare order-item grain with the five-table join.
SELECT (SELECT COUNT(*) FROM order_items) AS item_rows,
       COUNT(*) AS joined_rows
FROM order_items i JOIN orders o ON i.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON i.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;
