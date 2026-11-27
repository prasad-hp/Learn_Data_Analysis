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

SELECT customer_id, COUNT(*) f

