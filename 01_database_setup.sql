-- Supply Chain Analytics | PostgreSQL

-- Run the following statement separately, connected to postgres:
-- CREATE DATABASE supply_chain_db;
-- Then connect to supply_chain_db before running this file.

SELECT current_database();

-- Supply Chain Analytics Project
-- 01. Database Structure

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(150) NOT NULL
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    segment VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP NOT NULL,
    market VARCHAR(100),
    region VARCHAR(100),
    order_status VARCHAR(100),
    shipping_mode VARCHAR(100),
    actual_days INT CHECK (actual_days >= 0),
    scheduled_days INT CHECK (scheduled_days >= 0),
    delivery_status VARCHAR(100),
    late_risk INT CHECK (late_risk IN (0, 1)),
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT CHECK (quantity > 0),
    gross_sales NUMERIC(14, 2),
    discount NUMERIC(14, 2),
    net_sales NUMERIC(14, 2),
    profit NUMERIC(14, 2),
    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_type = 'BASE TABLE'
ORDER BY table_name;
