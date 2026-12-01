-- Supply Chain Analytics | PostgreSQL

-- Query 1: Overall business performance

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.gross_sales), 2) AS gross_sales,
    ROUND(SUM(i.discount), 2) AS total_discount,
    ROUND(SUM(i.net_sales), 2) AS net_revenue,
    ROUND(SUM(i.profit), 2) AS total_profit,
    ROUND(
        SUM(i.profit) * 100 /
        NULLIF(SUM(i.net_sales), 0), 2
    ) AS profit_margin_pct
FROM orders o
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.order_status <> 'CANCELED';

-- Query 2: Monthly sales and profit trends

SELECT
    DATE_TRUNC('month', o.order_date)::DATE AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS profit
FROM orders o
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY month;

-- Query 3: Top 10 profitable products

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit
FROM order_items i
JOIN products p
    ON i.product_id = p.product_id
JOIN categories c
    ON p.category_id = c.category_id
JOIN orders o
    ON i.order_id = o.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY
    p.product_id,
    p.product_name,
    c.category_name
ORDER BY total_profit DESC
LIMIT 10;

-- Query 4: Identify unprofitable products

SELECT
    p.product_id,
    p.product_name,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.discount), 2) AS total_discount,
    ROUND(SUM(i.profit), 2) AS total_profit
FROM products p
JOIN order_items i
    ON p.product_id = i.product_id
JOIN orders o
    ON i.order_id = o.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY
    p.product_id,
    p.product_name
HAVING SUM(i.profit) < 0
ORDER BY total_profit ASC;

-- Query 5: Category profitability analysis

SELECT
    c.category_name,
    COUNT(DISTINCT p.product_id) AS product_count,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit,
    ROUND(
        SUM(i.profit) * 100 /
        NULLIF(SUM(i.net_sales), 0), 2
    ) AS profit_margin_pct
FROM categories c
JOIN products p
    ON c.category_id = p.category_id
JOIN order_items i
    ON p.product_id = i.product_id
JOIN orders o
    ON i.order_id = o.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY c.category_id, c.category_name
ORDER BY total_profit DESC;

-- Query 6: Delivery status distribution

SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders), 2
    ) AS percentage
FROM orders
GROUP BY delivery_status
ORDER BY total_orders DESC;

-- Query 7: Shipping mode performance

SELECT
    shipping_mode,
    COUNT(*) AS total_orders,
    SUM(late_risk) AS late_orders,
    ROUND(AVG(late_risk) * 100, 2)
        AS late_delivery_pct,
    ROUND(AVG(actual_days), 2)
        AS avg_actual_days,
    ROUND(AVG(scheduled_days), 2)
        AS avg_scheduled_days,
    ROUND(AVG(actual_days - scheduled_days), 2)
        AS avg_delay_days
FROM orders
WHERE delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
GROUP BY shipping_mode
ORDER BY late_delivery_pct DESC;

-- Query 8: Delivery delay classification

SELECT
    CASE
        WHEN actual_days < scheduled_days
            THEN 'Early Delivery'
        WHEN actual_days = scheduled_days
            THEN 'On Time'
        WHEN actual_days - scheduled_days <= 2
            THEN 'Minor Delay'
        ELSE 'Major Delay'
    END AS delay_category,
    COUNT(*) AS total_orders
FROM orders
WHERE delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
    AND actual_days IS NOT NULL
    AND scheduled_days IS NOT NULL
GROUP BY 1
ORDER BY total_orders DESC;

-- Query 9: Regional delivery risk

SELECT
    market,
    region,
    COUNT(*) AS total_orders,
    SUM(late_risk) AS late_orders,
    ROUND(AVG(late_risk) * 100, 2)
        AS late_delivery_pct
FROM orders
WHERE delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
GROUP BY market, region
HAVING COUNT(*) >= 20
ORDER BY late_delivery_pct DESC
LIMIT 10;

-- Query 10: Delivery delays and profitability

SELECT
    CASE
        WHEN o.late_risk = 1 THEN 'Late Delivery'
        ELSE 'Not Late'
    END AS delivery_type,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit,
    ROUND(
        SUM(i.profit) /
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS avg_profit_per_order,
    ROUND(
        SUM(i.profit) * 100 /
        NULLIF(SUM(i.net_sales), 0), 2
    ) AS profit_margin_pct
FROM orders o
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.delivery_status <> 'Shipping canceled'
    AND o.order_status <> 'CANCELED'
    AND o.late_risk IN (0, 1)
GROUP BY o.late_risk
ORDER BY total_profit DESC;

-- Query 11: Customer segment performance

SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit,
    ROUND(
        SUM(i.net_sales) /
        NULLIF(COUNT(DISTINCT c.customer_id), 0), 2
    ) AS revenue_per_customer
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY c.segment
ORDER BY total_profit DESC;

-- Query 12: Most valuable customers

SELECT
    c.customer_id,
    c.segment,
    c.country,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY
    c.customer_id,
    c.segment,
    c.country
ORDER BY total_profit DESC
LIMIT 10;

-- Query 13: Repeat customer analysis

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS order_count
    FROM orders
    WHERE order_status <> 'CANCELED'
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN order_count = 1
            THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM customer_orders), 2
    ) AS percentage
FROM customer_orders
GROUP BY 1
ORDER BY total_customers DESC;

-- Query 14: Customer ranking within segments

WITH customer_profit AS (
    SELECT
        c.customer_id,
        c.segment,
        SUM(i.profit) AS total_profit
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items i
        ON o.order_id = i.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY c.customer_id, c.segment
),
ranked_customers AS (
    SELECT
        customer_id,
        segment,
        total_profit,
        RANK() OVER (
            PARTITION BY segment
            ORDER BY total_profit DESC
        ) AS customer_rank
    FROM customer_profit
)
SELECT *
FROM ranked_customers
WHERE customer_rank <= 5
ORDER BY segment, customer_rank, customer_id;

-- Query 15: Customers with above-average profit

WITH customer_profit AS (
    SELECT
        o.customer_id,
        SUM(i.profit) AS total_profit
    FROM orders o
    JOIN order_items i
        ON o.order_id = i.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY o.customer_id
)
SELECT
    customer_id,
    ROUND(total_profit, 2) AS total_profit
FROM customer_profit
WHERE total_profit > (
    SELECT AVG(total_profit)
    FROM customer_profit
)
ORDER BY total_profit DESC;

-- Query 16: Regional profitability analysis

SELECT
    o.market,
    o.region,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.net_sales), 2) AS revenue,
    ROUND(SUM(i.profit), 2) AS total_profit,
    ROUND(
        SUM(i.profit) * 100 /
        NULLIF(SUM(i.net_sales), 0), 2
    ) AS profit_margin_pct
FROM orders o
JOIN order_items i
    ON o.order_id = i.order_id
WHERE o.order_status <> 'CANCELED'
GROUP BY o.market, o.region
ORDER BY total_profit DESC;

-- Query 17: Top 3 products per category

WITH product_profit AS (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(i.profit) AS total_profit
    FROM categories c
    JOIN products p
        ON c.category_id = p.category_id
    JOIN order_items i
        ON p.product_id = i.product_id
    JOIN orders o
        ON i.order_id = o.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY total_profit DESC, product_id
        ) AS product_rank
    FROM product_profit
)
SELECT
    category_name,
    product_id,
    product_name,
    total_profit,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY category_name, product_rank;

-- Query 18: Month-over-month revenue growth

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::DATE
            AS month,
        SUM(i.net_sales) AS revenue
    FROM orders o
    JOIN order_items i
        ON o.order_id = i.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY 1
),
monthly_comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_revenue,
        LAG(month) OVER (
            ORDER BY month
        ) AS previous_month
    FROM monthly_sales
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,
    CASE
        WHEN month = previous_month + INTERVAL '1 month'
        THEN ROUND(
            (revenue - previous_revenue) * 100 /
            NULLIF(previous_revenue, 0), 2
        )
    END AS growth_pct
FROM monthly_comparison
ORDER BY month;

-- Query 19: Cumulative revenue and profit

WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::DATE
            AS month,
        SUM(i.net_sales) AS revenue,
        SUM(i.profit) AS profit
    FROM orders o
    JOIN order_items i
        ON o.order_id = i.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY 1
)
SELECT
    month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(profit, 2) AS monthly_profit,

    ROUND(
        SUM(revenue) OVER (
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS cumulative_revenue,

    ROUND(
        SUM(profit) OVER (
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS cumulative_profit

FROM monthly_performance
ORDER BY month;

-- Query 20: ABC product classification

WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(i.net_sales) AS revenue,
        SUM(i.profit) AS profit
    FROM products p
    JOIN order_items i
        ON p.product_id = i.product_id
    JOIN orders o
        ON i.order_id = o.order_id
    WHERE o.order_status <> 'CANCELED'
    GROUP BY p.product_id, p.product_name
    HAVING SUM(i.net_sales) > 0
),
cumulative_sales AS (
    SELECT
        *,
        SUM(revenue) OVER () AS total_revenue,

        SUM(revenue) OVER (
            ORDER BY revenue DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM product_sales
)
SELECT
    product_id,
    product_name,
    ROUND(revenue, 2) AS revenue,
    ROUND(profit, 2) AS profit,

    ROUND(
        revenue * 100 /
        NULLIF(total_revenue, 0), 2
    ) AS revenue_share_pct,

    ROUND(
        cumulative_revenue * 100 /
        NULLIF(total_revenue, 0), 2
    ) AS cumulative_share_pct,

    CASE
        WHEN cumulative_revenue - revenue
             < total_revenue * 0.80
            THEN 'A'
        WHEN cumulative_revenue - revenue
             < total_revenue * 0.95
            THEN 'B'
        ELSE 'C'
    END AS abc_class

FROM cumulative_sales
ORDER BY revenue DESC, product_id;

-- Query 21: Customers across major markets

SELECT customer_id
FROM orders
WHERE market = 'Europe'
    AND order_status <> 'CANCELED'

UNION

SELECT customer_id
FROM orders
WHERE market = 'LATAM'
    AND order_status <> 'CANCELED'

ORDER BY customer_id;

-- Query 22: Priority shipping performance

SELECT
    shipping_mode,
    COUNT(*) AS total_orders,
    SUM(late_risk) AS late_orders
FROM orders
WHERE shipping_mode = 'First Class'
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
GROUP BY shipping_mode

UNION ALL

SELECT
    shipping_mode,
    COUNT(*) AS total_orders,
    SUM(late_risk) AS late_orders
FROM orders
WHERE shipping_mode = 'Second Class'
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'
GROUP BY shipping_mode;

-- Query 23: Customers with mixed delivery experience

SELECT customer_id
FROM orders
WHERE late_risk = 1
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'

INTERSECT

SELECT customer_id
FROM orders
WHERE late_risk = 0
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'

ORDER BY customer_id;

-- Query 24: Customers with only late deliveries

SELECT customer_id
FROM orders
WHERE late_risk = 1
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'

EXCEPT

SELECT customer_id
FROM orders
WHERE late_risk = 0
    AND delivery_status <> 'Shipping canceled'
    AND order_status <> 'CANCELED'

ORDER BY customer_id;

-- Query 25: Regional business risk assessment

WITH order_financials AS (
    SELECT
        order_id,
        SUM(net_sales) AS revenue,
        SUM(profit) AS profit
    FROM order_items
    GROUP BY order_id
),

regional_metrics AS (
    SELECT
        o.market,
        o.region,

        COUNT(*) AS total_orders,

        SUM(o.late_risk) AS late_orders,

        ROUND(
            AVG(o.late_risk) * 100, 2
        ) AS late_delivery_pct,

        ROUND(SUM(f.revenue), 2)
            AS revenue,

        ROUND(SUM(f.profit), 2)
            AS total_profit,

        ROUND(
            SUM(f.profit) * 100 /
            NULLIF(SUM(f.revenue), 0), 2
        ) AS profit_margin_pct

    FROM orders o

    JOIN order_financials f
        ON o.order_id = f.order_id

    WHERE o.order_status <> 'CANCELED'
        AND o.delivery_status <> 'Shipping canceled'
        AND o.late_risk IN (0, 1)

    GROUP BY o.market, o.region

    HAVING COUNT(*) >= 20
)

SELECT
    *,

    CASE
        WHEN profit_margin_pct IS NULL
            THEN 'Insufficient Data'

        WHEN late_delivery_pct >= 60
            AND profit_margin_pct < 10
            THEN 'Critical Risk'

        WHEN late_delivery_pct >= 60
            OR profit_margin_pct < 10
            THEN 'High Risk'

        WHEN late_delivery_pct >= 40
            THEN 'Medium Risk'

        ELSE 'Low Risk'

    END AS business_risk

FROM regional_metrics

ORDER BY
    CASE
        WHEN late_delivery_pct >= 60
            AND profit_margin_pct < 10 THEN 1
        WHEN late_delivery_pct >= 60
            OR profit_margin_pct < 10 THEN 2
        WHEN late_delivery_pct >= 40 THEN 3
        ELSE 4
    END,
    late_delivery_pct DESC;
