
-- 1. STORES
CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    city VARCHAR(50),
    region VARCHAR(50),
    store_grade VARCHAR(10),
    store_area_sqft INT
);

-- 2. PRODUCTS
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    launch_date DATE,
    base_price NUMERIC(10,2),
    cost_price NUMERIC(10,2)
);

-- 3. CUSTOMERS
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE,
    customer_segment VARCHAR(30)
);

-- 4. ORDERS
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    store_id INT REFERENCES stores(store_id),
    order_date DATE,
    order_status VARCHAR(20),
    payment_method VARCHAR(30)
);

-- 5. ORDER ITEMS
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10,2),
    discount_pct NUMERIC(5,2)
);

-- 6. MONTHLY INVENTORY
CREATE TABLE inventory_monthly (
    inventory_id INT PRIMARY KEY,
    store_id INT REFERENCES stores(store_id),
    product_id INT REFERENCES products(product_id),
    month_date DATE,
    opening_stock INT,
    stock_received INT,
    units_sold INT,
    closing_stock INT
);

-- 7. MONTHLY FORECAST
CREATE TABLE forecasts_monthly (
    forecast_id INT PRIMARY KEY,
    store_id INT REFERENCES stores(store_id),
    product_id INT REFERENCES products(product_id),
    month_date DATE,
    forecast_units NUMERIC(12,2),
    actual_units NUMERIC(12,2)
);


-- STORES: 10 stores
INSERT INTO stores
SELECT
    g,
    'Store ' || g,
    (ARRAY['Bengaluru','Mysuru','Hubli','Mangaluru','Pune'])[1 + (g % 5)],
    (ARRAY['South','West','North'])[1 + (g % 3)],
    (ARRAY['A','B','C'])[1 + (g % 3)],
    1500 + (g % 6) * 500
FROM generate_series(1,10) g;


-- PRODUCTS: 50 SKUs
INSERT INTO products
SELECT
    g,
    'Product ' || g,
    (ARRAY['Electronics','Fashion','Home','Grocery','Beauty'])[1 + (g % 5)],
    (ARRAY['Premium','Regular','Economy'])[1 + (g % 3)],
    DATE '2024-01-01' + (g % 500),
    200 + (g % 20) * 100,
    100 + (g % 20) * 50
FROM generate_series(1,50) g;


-- CUSTOMERS: 500 customers
INSERT INTO customers
SELECT
    g,
    'Customer ' || g,
    (ARRAY['Bengaluru','Mysuru','Hubli','Pune'])[1 + (g % 4)],
    DATE '2024-01-01' + (g % 700),
    (ARRAY['New','Regular','Premium'])[1 + (g % 3)]
FROM generate_series(1,500) g;


-- ORDERS: 5000 orders
INSERT INTO orders
SELECT
    g,
    1 + (g * 17 % 500),
    1 + (g * 7 % 10),
    DATE '2025-01-01' + (g * 7 % 600),
    CASE
        WHEN g % 25 = 0 THEN 'Cancelled'
        WHEN g % 19 = 0 THEN 'Returned'
        ELSE 'Delivered'
    END,
    (ARRAY['UPI','Card','Cash','Net Banking'])[1 + (g % 4)]
FROM generate_series(1,5000) g;


-- ORDER ITEMS: 2 items per order
INSERT INTO order_items
SELECT
    (o.order_id * 2) + x.line_no,
    o.order_id,
    1 + ((o.order_id * 3 + x.line_no * 7) % 50),
    1 + ((o.order_id + x.line_no) % 5),
    p.base_price,
    ((o.order_id + x.line_no) % 4) * 5
FROM orders o
CROSS JOIN generate_series(1,2) AS x(line_no)
JOIN products p
    ON p.product_id =
       1 + ((o.order_id * 3 + x.line_no * 7) % 50);


INSERT INTO inventory_monthly
SELECT
    ROW_NUMBER() OVER (
        ORDER BY s.store_id, p.product_id, m.n
    ),
    s.store_id,
    p.product_id,
    (DATE '2025-01-01' + m.n * INTERVAL '1 month')::date,
    100 + ((s.store_id * p.product_id) % 100),
    20 + ((s.store_id + p.product_id) % 80),
    10 + ((s.store_id * 3 + p.product_id * 7) % 70),
    0
FROM stores s
CROSS JOIN products p
CROSS JOIN generate_series(0,11) AS m(n);

UPDATE inventory_monthly
SET closing_stock = opening_stock + stock_received - units_sold;

-- MONTHLY FORECAST
INSERT INTO forecasts_monthly
SELECT
    ROW_NUMBER() OVER (ORDER BY store_id, product_id, month_date),
    store_id,
    product_id,
    month_date,
    15 + ((store_id * product_id) % 60),
    10 + ((store_id * 3 + product_id * 7) % 70)
FROM inventory_monthly;



SELECT * FROM customers;


SELECT * FROM products;

SELECT * FROM orders;

SELECT * FROM order_items;

SELECT * FROM order_items;

--1. Calculate total revenue for each store. Exclude cancelled and returned orders.
SELECT store_id, ROUND(SUM((quantity*unit_price*(100-discount_pct)/100)), 2) FROM orders AS o
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE order_status = 'Delivered'
GROUP BY store_id
ORDER BY store_id;

--2. Find the top 5 products by revenue across the entire business.
SELECT oi.product_id, product_name, ROUND(SUM((quantity*unit_price*(100-discount_pct)/100)), 2) AS pro_rev FROM orders AS o
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
LEFT JOIN products ON products.product_id = oi.product_id
WHERE order_status = 'Delivered'
GROUP BY oi.product_id, product_name
ORDER BY pro_rev DESC
LIMIT 5;

--3. Calculate monthly revenue for each store.

SELECT store_id, TO_CHAR(order_date, 'YYYY-MONTH') AS mon, ROUND(SUM((quantity*unit_price*(100-discount_pct)/100)), 2) AS store_rev FROM orders AS o
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE order_status = 'Delivered'
GROUP BY store_id, TO_CHAR(order_date, 'YYYY-MONTH')
ORDER BY store_id;

--4. Find the top 3 customers by total spending in each city.

WITH cte AS (
	SELECT city, c.customer_id, customer_name, ROUND(SUM((quantity*unit_price*(100-discount_pct)/100)), 2) AS cust_spending, DENSE_RANK() OVER (PARTITION BY city ORDER BY SUM((quantity*unit_price*(100-discount_pct)/100)) DESC) AS rnk FROM orders AS o
	LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
	LEFT JOIN customers AS c ON c.customer_id = o.customer_id
	WHERE order_status = 'Delivered'
	GROUP BY city, c.customer_id, customer_name
	ORDER BY city, rnk
)

SELECT * FROM cte
WHERE rnk < 4;

--5. Calculate the average order value (AOV) for each store.

SELECT store_id, ROUND(SUM((quantity*unit_price*(100-discount_pct)/100))/count(DISTINCT(o.order_id)), 2) AS avg_store_sales FROM orders AS o
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE order_status = 'Delivered'
GROUP BY store_id
ORDER BY avg_store_sales DESC;


SELECT * FROM order_items;

SELECT * FROM customers;

SELECT * FROM stores;

SELECT * FROM orders;

--Q6. Rank stores by revenue within each region.
SELECT region, s.store_id, ROUND(SUM(quantity*unit_price*(100-discount_pct)/100), 2) AS sales, DENSE_RANK() OVER (PARTITION BY region ORDER BY SUM(quantity*unit_price*(100-discount_pct)/100) DESC) FROM orders AS o
INNER JOIN order_items AS oi ON oi.order_id = o.order_id
INNER JOIN stores AS s ON s.store_id = o.store_id
WHERE order_status = 'Delivered'
GROUP BY region, s.store_id

--Q7. Calculate month-on-month revenue growth percentage for each store.
WITH cte AS (
	SELECT s.store_id, TO_CHAR(order_date, 'YYYY-MM') AS yr_mon, ROUND(SUM(quantity*unit_price*(100-discount_pct)/100), 2) AS mon_rev FROM orders AS o
	INNER JOIN order_items AS oi ON oi.order_id = o.order_id
	INNER JOIN stores AS s ON s.store_id = o.store_id
	WHERE order_status = 'Delivered'
	GROUP BY s.store_id, TO_CHAR(order_date, 'YYYY-MM')
)

SELECT *, ROUND(( mon_rev - LAG(mon_rev) OVER (PARTITION BY store_id ORDER BY yr_mon))*100.00/(LAG(mon_rev) OVER (PARTITION BY store_id ORDER BY yr_mon)), 2) AS pct_change FROM cte

--Q8. Find customers whose latest order value is greater than their previous order value.
WITH cte AS (
	SELECT o.customer_id, o.order_id, SUM(quantity*unit_price*(100-discount_pct)/100) AS order_value FROM orders AS o
	INNER JOIN order_items AS oi ON oi.order_id = o.order_id
	INNER JOIN customers AS c ON c.customer_id = o.customer_id
	WHERE order_status = 'Delivered'
	GROUP BY  o.order_id, o.customer_id

),

cte1 AS (
	SELECT *, LAG(order_value) OVER (PARTITION BY customer_id ORDER BY order_id) AS prev_order, DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY order_id DESC) as order_his FROM cte
	ORDER BY customer_id, order_id 
)

SELECT customer_id FROM cte1
WHERE order_his = 1 AND order_value > prev_order

SELECT * FROM orders;
-- testing dataset

	SELECT
    o.customer_id,
    o.order_id,
    COUNT(*) AS item_rows,
    SUM(quantity * unit_price * (100 - discount_pct) / 100) AS order_value
FROM orders o
INNER JOIN order_items oi
    ON oi.order_id = o.order_id
WHERE order_status = 'Delivered'
GROUP BY o.customer_id, o.order_id
ORDER BY o.customer_id, o.order_id
LIMIT 20;


WITH cte AS (
    SELECT
        o.customer_id,
        o.order_id,
        o.order_date,
        SUM(quantity * unit_price * (100-discount_pct)/100) AS order_value
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE order_status = 'Delivered'
    GROUP BY o.customer_id, o.order_id, o.order_date
),
cte1 AS (
    SELECT *,
        LAG(order_value) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS prev_order,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC, order_id DESC
        ) AS rn
    FROM cte
)
SELECT
    customer_id,
    order_id,
    order_value,
    prev_order,
    order_value - prev_order AS difference
FROM cte1
WHERE rn = 1
ORDER BY difference DESC NULLS LAST;


--Q9: Calculate each product's percentage contribution to its category's total revenue.

SELECT * FROM products;

WITH cte AS (
	SELECT oi.product_id, product_name, category, ROUND(SUM(quantity*unit_price*(100-discount_pct)/100), 2) AS total_value FROM orders AS o
	INNER JOIN order_items AS oi ON oi.order_id = o.order_id
	INNER JOIN products AS pr ON pr.product_id = oi.product_id
	WHERE order_status = 'Delivered'
	GROUP BY oi.product_id, product_name, category
), cte2 AS (
	SELECT category, SUM(total_value) AS cat_sum FROM cte
	GROUP BY category
)

SELECT *, ROUND(total_value * 100/cat_sum, 2) FROM cte
LEFT JOIN cte2 ON cte.category = cte2.category
ORDER BY cte2.category

--Find customers who made purchases in at least three consecutive calendar months.

WITH cte AS (
	SELECT customer_id, DATE_TRUNC('mon', order_date) AS mon FROM orders
	WHERE order_status = 'Delivered'
	GROUP BY customer_id, DATE_TRUNC('mon', order_date)
	ORDER BY customer_id, mon
), cte2 AS(
	SELECT *, LAG(mon) OVER (PARTITION BY customer_id ORDER BY mon) AS prev, LAG(mon, 2) OVER (PARTITION BY customer_id ORDER BY mon) AS prev2 FROM cte
)

SELECT DISTINCT(customer_id) FROM cte2
WHERE prev2 = mon - INTERVAL '2 MONTH' AND prev = mon - INTERVAL '1 MONTH'



