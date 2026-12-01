-- Supply Chain Analytics | PostgreSQL

-- Query 31: Create supply chain analytical view

CREATE OR REPLACE VIEW vw_supply_chain AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    o.customer_id,
    c.segment,
    c.country AS customer_country,
    o.market,
    o.region,
    o.shipping_mode,
    o.delivery_status,
    o.actual_days,
    o.scheduled_days,
    o.actual_days - o.scheduled_days AS delay_days,
    o.late_risk,
    p.product_id,
    p.product_name,
    cat.category_name,
    i.net_sales,
    i.profit
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items i
    ON o.order_id = i.order_id
JOIN products p
    ON i.product_id = p.product_id
JOIN categories cat
    ON p.category_id = cat.category_id;

SELECT *
FROM vw_supply_chain
LIMIT 10;

SELECT COUNT(*) AS total_records
FROM vw_supply_chain;

-- Query 32: Create executive KPI view

CREATE OR REPLACE VIEW vw_executive_kpi AS
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,

    ROUND(SUM(net_sales), 2) AS total_revenue,

    ROUND(SUM(profit), 2) AS total_profit,

    ROUND(
        SUM(profit) * 100.0 /
        NULLIF(SUM(net_sales), 0), 2
    ) AS profit_margin_pct,

    ROUND(
        SUM(net_sales) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS average_order_value

FROM vw_supply_chain
WHERE order_status <> 'CANCELED';

SELECT *
FROM vw_executive_kpi;

-- Query 33: Create delivery performance view

CREATE OR REPLACE VIEW vw_delivery_performance AS
SELECT
    shipping_mode,
    COUNT(*) AS total_orders,

    SUM(late_risk) AS late_orders,

    ROUND(
        AVG(late_risk) * 100, 2
    ) AS late_delivery_pct,

    ROUND(
        AVG(actual_days), 2
    ) AS avg_actual_days,

    ROUND(
        AVG(scheduled_days), 2
    ) AS avg_scheduled_days,

    ROUND(
        AVG(actual_days - scheduled_days), 2
    ) AS avg_delay_days

FROM orders
WHERE delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
GROUP BY shipping_mode;

SELECT *
FROM vw_delivery_performance
ORDER BY late_delivery_pct DESC;
