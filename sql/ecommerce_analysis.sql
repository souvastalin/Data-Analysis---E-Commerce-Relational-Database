-- ============================================================================
-- Task 4: SQL for Data Analysis — E-Commerce Relational Database (PostgreSQL)
-- Note: Create database `ecommerce_sql_db` first, connect to it, then run.
-- ============================================================================

-- 1. SCHEMA CREATION
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(150),
    join_date DATE,
    loyalty_tier VARCHAR(20)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(150),
    category VARCHAR(50),
    base_price NUMERIC(10, 2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    order_timestamp TIMESTAMP,
    status VARCHAR(20)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10, 2)
);

-- 2. DATA VERIFICATION
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

-- 3. (a) SELECT, WHERE, GROUP BY, HAVING, ORDER BY
SELECT 
    status,
    COUNT(order_id) AS total_orders
FROM orders
WHERE status <> 'cancelled'
GROUP BY status
HAVING COUNT(order_id) > 1000
ORDER BY total_orders DESC;

-- 4. (b1) INNER JOIN: Top 15 Delivered Order Line Items
SELECT 
    o.order_id,
    u.name AS customer_name,
    u.loyalty_tier,
    p.name AS product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    ROUND(oi.quantity * oi.unit_price, 2) AS line_total
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN users u ON o.user_id = u.user_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'delivered'
ORDER BY line_total DESC
LIMIT 15;

-- 5. (b2) LEFT JOIN: Registered Users With Zero Orders (9 Inactive Users)
SELECT 
    u.user_id,
    u.name,
    u.email,
    u.loyalty_tier,
    u.join_date,
    o.order_id
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
WHERE o.order_id IS NULL
ORDER BY u.user_id;

-- 6. (b3) RIGHT JOIN: Audit All Users Against Orders
SELECT 
    u.user_id,
    u.name,
    u.loyalty_tier,
    COUNT(o.order_id) AS total_orders
FROM orders o
RIGHT JOIN users u ON o.user_id = u.user_id
GROUP BY u.user_id, u.name, u.loyalty_tier
ORDER BY total_orders ASC, u.user_id ASC
LIMIT 15;

-- 7. (c) SUBQUERY: Customers Spending Above Overall Customer Average
SELECT 
    u.user_id,
    u.name,
    u.loyalty_tier,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS customer_spend
FROM users u
INNER JOIN orders o ON u.user_id = o.user_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status <> 'cancelled'
GROUP BY u.user_id, u.name, u.loyalty_tier
HAVING SUM(oi.quantity * oi.unit_price) > (
    SELECT AVG(user_total)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS user_total
        FROM orders o2
        INNER JOIN order_items oi2 ON o2.order_id = oi2.order_id
        WHERE o2.status <> 'cancelled'
        GROUP BY o2.user_id
    ) AS customer_totals
)
ORDER BY customer_spend DESC
LIMIT 15;

-- 8. (d1) AGGREGATE FUNCTIONS (SUM, AVG): Revenue by Product Category
SELECT 
    p.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue,
    ROUND(AVG(oi.quantity * oi.unit_price), 2) AS avg_line_item_value
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'cancelled'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- 9. (d2) AVERAGE REVENUE PER USER (ARPU)
SELECT 
    COUNT(DISTINCT u.user_id) AS total_registered_users,
    ROUND(SUM(CASE WHEN o.status <> 'cancelled' THEN oi.quantity * oi.unit_price ELSE 0 END), 2) AS net_revenue,
    ROUND(
        SUM(CASE WHEN o.status <> 'cancelled' THEN oi.quantity * oi.unit_price ELSE 0 END) 
        / COUNT(DISTINCT u.user_id), 
        2
    ) AS arpu
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id;

-- 10. (e) CREATE VIEW FOR ANALYSIS
CREATE OR REPLACE VIEW v_loyalty_tier_performance AS
SELECT 
    u.loyalty_tier,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(oi.quantity) AS units_purchased,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT u.user_id), 2) AS tier_arpu
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id AND o.status <> 'cancelled'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY u.loyalty_tier;

SELECT * FROM v_loyalty_tier_performance ORDER BY total_revenue DESC;

-- 11. (f) OPTIMIZE QUERIES WITH INDEXES
EXPLAIN ANALYZE
SELECT o.status, COUNT(*) AS item_count, SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY o.status;

CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

EXPLAIN ANALYZE
SELECT o.status, COUNT(*) AS item_count, SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY o.status;