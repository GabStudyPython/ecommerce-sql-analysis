-- ============================================================
-- E-Commerce Sales Analysis
-- Author: Gabriel Lita
-- Database: PostgreSQL 18
-- Description: SQL analysis of e-commerce order data covering
--              revenue, product performance, customer value,
--              and refund trends.
-- ============================================================


-- ============================================================
-- SECTION 1: SCHEMA
-- ============================================================

-- Stores customer details including location and acquisition date
CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    name          TEXT    NOT NULL,
    email         TEXT    UNIQUE NOT NULL,
    country       TEXT    NOT NULL,
    signup_date   DATE    NOT NULL
);

-- Product catalogue with category and listed price
CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT    NOT NULL,
    category      TEXT    NOT NULL,
    price         NUMERIC(10,2) NOT NULL
);

-- One row per order; status tracks fulfilment outcome
CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER REFERENCES customers(customer_id),
    order_date    DATE    NOT NULL,
    status        TEXT    NOT NULL    -- 'completed', 'refunded', 'pending'
);

-- Line items within each order; unit_price captures price at time of sale
CREATE TABLE order_items (
    item_id       INTEGER PRIMARY KEY,
    order_id      INTEGER REFERENCES orders(order_id),
    product_id    INTEGER REFERENCES products(product_id),
    quantity      INTEGER NOT NULL,
    unit_price    NUMERIC(10,2) NOT NULL
);


-- ============================================================
-- SECTION 2: SAMPLE DATA
-- ============================================================

INSERT INTO customers VALUES
(1, 'Alice Mensah',    'alice@email.com',   'UK',  '2022-03-15'),
(2, 'Ben Okafor',      'ben@email.com',     'NG',  '2022-07-22'),
(3, 'Clara Silva',     'clara@email.com',   'BR',  '2023-01-08'),
(4, 'David Kim',       'david@email.com',   'KR',  '2023-04-30'),
(5, 'Elif Yilmaz',     'elif@email.com',    'TR',  '2023-11-19');

INSERT INTO products VALUES
(1, 'Wireless Headphones', 'Electronics', 79.99),
(2, 'Running Shoes',       'Clothing',    54.99),
(3, 'Coffee Maker',        'Kitchen',     39.99),
(4, 'Yoga Mat',            'Sports',      24.99),
(5, 'Laptop Stand',        'Electronics', 34.99),
(6, 'Water Bottle',        'Sports',       9.99);

INSERT INTO orders VALUES
(1001, 1, '2024-01-10', 'completed'),
(1002, 2, '2024-01-15', 'completed'),
(1003, 3, '2024-02-03', 'refunded'),
(1004, 1, '2024-02-20', 'completed'),
(1005, 4, '2024-03-05', 'completed'),
(1006, 5, '2024-03-18', 'pending'),
(1007, 2, '2024-04-01', 'completed'),
(1008, 3, '2024-04-22', 'completed');

INSERT INTO order_items VALUES
(1, 1001, 1, 1, 79.99),
(2, 1001, 5, 2, 34.99),
(3, 1002, 2, 1, 54.99),
(4, 1002, 6, 3,  9.99),
(5, 1003, 3, 1, 39.99),
(6, 1004, 4, 2, 24.99),
(7, 1005, 1, 1, 79.99),
(8, 1005, 6, 2,  9.99),
(9, 1006, 5, 1, 34.99),
(10,1007, 2, 2, 54.99),
(11,1007, 4, 1, 24.99),
(12,1008, 1, 1, 79.99),
(13,1008, 3, 1, 39.99);


-- ============================================================
-- SECTION 3: ANALYSIS
-- ============================================================


-- ------------------------------------------------------------
-- 1. Total revenue — completed orders only
-- ------------------------------------------------------------
SELECT
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'completed';


-- ------------------------------------------------------------
-- 2. Revenue and units sold by product category
-- ------------------------------------------------------------
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    SUM(oi.quantity)                 AS units_sold
FROM order_items oi
JOIN products  p ON oi.product_id = p.product_id
JOIN orders    o ON oi.order_id   = o.order_id
WHERE o.status = 'completed'
GROUP BY p.category
ORDER BY category_revenue DESC;


-- ------------------------------------------------------------
-- 3. Monthly revenue trend
-- ------------------------------------------------------------
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM') AS month,
    COUNT(DISTINCT o.order_id)       AS orders_placed,
    SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders      o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER BY month;


-- ------------------------------------------------------------
-- 4. Top 3 products by revenue
-- ------------------------------------------------------------
SELECT
    p.product_name,
    p.category,
    SUM(oi.quantity)                 AS total_units,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders   o ON oi.order_id   = o.order_id
WHERE o.status = 'completed'
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 3;


-- ------------------------------------------------------------
-- 5. Customer lifetime value (CLV)
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.name,
    c.country,
    COUNT(DISTINCT o.order_id)       AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS lifetime_value
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.name, c.country
ORDER BY lifetime_value DESC;


-- ------------------------------------------------------------
-- 6. Customers with no completed orders
-- LEFT JOIN returns all customers; NULL on order_id means no match
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.name,
    c.email,
    c.signup_date
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
    AND o.status = 'completed'
WHERE o.order_id IS NULL;


-- ------------------------------------------------------------
-- 7. Refund rate by month
-- ------------------------------------------------------------
SELECT
    TO_CHAR(order_date, 'YYYY-MM')                             AS month,
    COUNT(*)                                                   AS total_orders,
    SUM(CASE WHEN status = 'refunded' THEN 1 ELSE 0 END)      AS refunded_orders,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'refunded' THEN 1 ELSE 0 END)
              / COUNT(*), 1
    )                                                          AS refund_rate_pct
FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;


-- ------------------------------------------------------------
-- 8. Average order value (AOV) by country
-- CTE isolates order-level totals before aggregating by country
-- ------------------------------------------------------------
WITH order_totals AS (
    SELECT
        o.order_id,
        c.country,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM orders      o
    JOIN customers   c  ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY o.order_id, c.country
)
SELECT
    country,
    COUNT(order_id)            AS completed_orders,
    ROUND(AVG(order_value), 2) AS avg_order_value
FROM order_totals
GROUP BY country
ORDER BY avg_order_value DESC;
