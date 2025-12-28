/* ===========================
   1. CREATE TABLES
   =========================== */
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_date DATE,
    amount DECIMAL(10,2)
);

/* ===========================
   2. INSERT DATA
   =========================== */
-- Orders
INSERT INTO orders VALUES
(1, 101, '2025-12-01', 500.00),
(2, 102, '2025-12-02', 1200.00),
(3, 103, '2025-12-03', 800.00),
(4, 101, '2025-12-04', 1500.00),
(5, 104, '2025-12-05', 2000.00),
(6, 105, '2025-12-06', 450.00),
(7, 106, '2025-12-07', 950.00),
(8, 107, '2025-12-08', 3000.00),
(9, 102, '2025-12-09', 700.00),
(10, 108, '2025-12-10', 1250.00),
(11, 109, '2025-12-11', 400.00),
(12, 110, '2025-12-12', 1750.00);

-- Payments
INSERT INTO payments VALUES
(1, 1, '2025-12-02', 500.00),
(2, 2, '2025-12-03', 600.00),
(3, 2, '2025-12-04', 600.00),
(4, 3, '2025-12-05', 800.00),
(5, 5, '2025-12-06', 1000.00),
(6, 5, '2025-12-07', 1000.00),
(7, 6, '2025-12-07', 450.00),
(8, 7, '2025-12-08', 950.00),
(9, 8, '2025-12-09', 1500.00),
(10, 8, '2025-12-10', 1500.00),
(11, 9, '2025-12-10', 700.00),
(12, 10, '2025-12-11', 1250.00),
(13, 11, '2025-12-12', 400.00),
(14, 12, '2025-12-13', 1750.00);

/* ===========================
   3. LOGICAL OPERATORS
   =========================== */
SELECT * FROM orders WHERE total_amount > 700 AND customer_id = 101;
SELECT * FROM orders WHERE total_amount > 1000 OR order_date = '2025-12-01';
SELECT * FROM orders WHERE NOT customer_id = 102;

/* ===========================
   4. ARITHMETIC FUNCTIONS
   =========================== */
SELECT SUM(total_amount) AS total_sales FROM orders;
SELECT AVG(total_amount) AS avg_order FROM orders;
SELECT COUNT(*) AS total_orders FROM orders;

/* ===========================
   5. WHERE, GROUP BY, HAVING
   =========================== */
SELECT * FROM orders WHERE total_amount > 1000;

SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id;

SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 2000;

/* ===========================
   6. BETWEEN, IN, NOT IN
   =========================== */
SELECT * FROM orders WHERE total_amount BETWEEN 700 AND 1300;
SELECT * FROM orders WHERE customer_id IN (101, 103);
SELECT * FROM orders WHERE customer_id NOT IN (102);

/* ===========================
   7. JOINS
   =========================== */
-- INNER JOIN
SELECT o.order_id, o.customer_id, p.amount
FROM orders o
INNER JOIN payments p ON o.order_id = p.order_id;

-- LEFT JOIN
SELECT o.order_id, o.customer_id, p.amount
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id;

-- RIGHT JOIN
SELECT o.order_id, o.customer_id, p.amount
FROM orders o
RIGHT JOIN payments p ON o.order_id = p.order_id;

-- FULL OUTER JOIN (MySQL workaround)
SELECT o.order_id, o.customer_id, p.amount
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
UNION
SELECT o.order_id, o.customer_id, p.amount
FROM orders o
RIGHT JOIN payments p ON o.order_id = p.order_id;

/* ===========================
   8. SUBQUERIES
   =========================== */
SELECT * FROM orders
WHERE total_amount > (SELECT AVG(total_amount) FROM orders);

SELECT DISTINCT customer_id
FROM orders
WHERE order_id IN (SELECT order_id FROM payments);

/* ===========================
   9. CASE STATEMENT
   =========================== */
SELECT order_id, total_amount,
CASE
    WHEN total_amount < 800 THEN 'Small Order'
    WHEN total_amount BETWEEN 800 AND 1200 THEN 'Medium Order'
    ELSE 'Large Order'
END AS order_category
FROM orders;

/* ===========================
   10. VIEWS
   =========================== */
CREATE VIEW customer_spending AS
SELECT customer_id, SUM(total_amount) AS total_spent
FROM orders
GROUP BY customer_id;

SELECT * FROM customer_spending WHERE total_spent > 1000;

/* ===========================
   11. OUTSTANDING BALANCES
   =========================== */
SELECT o.order_id, o.customer_id, o.total_amount,
       IFNULL(SUM(p.amount),0) AS total_paid,
       (o.total_amount - IFNULL(SUM(p.amount),0)) AS outstanding_balance
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id, o.customer_id, o.total_amount;