-- Create Customers Table
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50),
    signup_date DATE
);

-- Insert Data into Customers
INSERT INTO Customers (customer_id, customer_name, city, signup_date) VALUES
(101, 'Alice',   'Bangalore', '2023-01-10'),
(102, 'Bob',     'Mumbai',    '2023-02-15'),
(103, 'Charlie', 'Bangalore', '2023-03-01'),
(104, 'David',   'Delhi',     '2023-04-12'),
(105, 'Emma',    'Mumbai',    '2023-05-20');

-- Create Orders Table
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    amount INT,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Insert Data into Orders
INSERT INTO Orders (order_id, customer_id, order_date, amount) VALUES
(1, 101, '2024-01-05', 500),
(2, 101, '2024-02-10', 700),
(3, 102, '2024-01-15', 1000),
(4, 103, '2024-02-01', 300),
(5, 103, '2024-02-20', 400),
(6, 104, '2024-03-01', 800),
(7, 101, '2024-03-15', 600),
(8, 105, '2024-03-20', 1200);


SELECT * FROM Customers;

SELECT * FROM Orders;

SELECT * FROM Orders
INNER JOIN Customers ON Customers.customer_id = Orders.customer_id;

INSERT INTO Customers VALUES (106, 'Frank', 'Chennai', '2023-06-01');

SELECT o.customer_id, COUNT(*) AS order_count FROM Orders AS o
RIGHT JOIN Customers AS c ON c.customer_id = o.customer_id
GROUP BY o.customer_id
ORDER BY o.customer_id;

SELECT 
	c.customer_id,
	c.customer_name, 
	COUNT(o.customer_id) AS order_count 
FROM Customers AS c
LEFT JOIN Orders AS o 
	ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;

SELECT c1.city, c1.customer_name, c2.customer_name FROM Customers c1
JOIN Customers AS c2 ON c1.city = c2.city AND c1.customer_id < c2.customer_id
ORDER BY c1.city;

SELECT city, SUM(amount) AS sum_filter FROM Orders
LEFT JOIN Customers ON Customers.customer_id = Orders.customer_id
GROUP BY city
HAVING SUM(amount) > 1000;


WITH cte AS (

	SELECT 
		o.customer_id, 
		order_date,
		ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY order_date DESC) AS order_list
	FROM Orders AS o
)

SELECT * FROM cte
WHERE order_list = 1;

SELECT 
	*,
	RANK() OVER (PARTITION BY customer_id ORDER BY order_date),
	DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY order_date)
FROM Orders;

SELECT 
	RANK() OVER (ORDER BY SUM(amount) DESC),
	customer_id, 
	SUM(amount) 
FROM Orders

SELECT TO_CHAR(order_date, 'MON- YYYY') AS month_of_year, SUM(amount)  AS sales FROM Orders
GROUP BY month_of_year;


SELECT 
	order_date,
	SUM(amount) OVER (ORDER BY order_date) AS cumu
FROM Orders

-- Cumulative by month

WITH cte AS (
	SELECT 
		TO_CHAR(order_date, 'MON-YYYY') AS month_year,
		SUM(amount) AS monthly_sales
	FROM Orders
	GROUP BY month_year
)
SELECT 
	month_year,
	SUM(monthly_sales) OVER (ORDER BY month_year) AS cumulative_sales
FROM cte;

SELECT
	*,
	SUM(amount) OVER (ORDER BY order_date)
FROM Orders


WITH cte AS (
	SELECT
		customer_id,
		amount, 
		order_date,
		LAG(amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_amt,
		ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS row_num
	FROM Orders
)

SELECT * FROM cte
WHERE amount > prev_amt AND row_num = 1;


WITH cte AS (
	SELECT
		customer_id,
		amount, 
		order_date,
		LAG(amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_amt
	FROM Orders
)

SELECT * FROM cte
WHERE amount > prev_amt;

WITH cte AS (
	SELECT customer_id, TO_CHAR(order_date, 'YYYY-MM') AS mon_year FROM Orders
), cte2 AS (

	SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY mon_year) FROM cte
)
SELECT customer_id FROM cte2
WHERE row_number > 1
GROUP BY customer_id

SELECT customer_id FROM Orders
GROUP BY customer_id
HAVING COUNT(DISTINCT(TO_CHAR(order_date, 'YYYY-MM'))) > 1;


SELECT * FROM Orders;


SELECT customer_id FROM Orders
GROUP BY customer_id
HAVING COUNT(DISTINCT(DATE_TRUNC('MONTH', order_date))) > 1
ORDER BY customer_id;

SELECT customer_id, ROUND(SUM(amount) * 100.00/(SELECT SUM(amount) FROM Orders), 2) AS per_revenue FROM Orders
GROUP BY customer_id;

SELECT customer_id, SUM(amount) OVER (PARTITION BY customer_id )/SUM(amount) FROM Orders
GROUP BY


SELECT 
    customer_id,
    ROUND(SUM(amount) * 100.0 / SUM(SUM(amount)) OVER (), 2) AS pct_revenue
FROM Orders
GROUP BY customer_id
ORDER BY pct_revenue DESC;