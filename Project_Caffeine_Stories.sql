create database Caffeine_Stories;
use Caffeine_Stories;

set sql_safe_updates= 0;
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
);
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Coffee'),
(2, 'Beverages'),
(3, 'Bakery'),
(4, 'Sandwich'),
(5, 'Dessert');

select*from categories;

CREATE TABLE menu_items (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
INSERT INTO menu_items (item_id, item_name, category_id, price) VALUES
(1, 'Cappuccino', 1, 180),
(2, 'Latte', 1, 200),
(3, 'Espresso', 1, 150),
(4, 'Cold Coffee', 2, 170),
(5, 'Iced Tea', 2, 120),
(6, 'Croissant', 3, 90),
(7, 'Blueberry Muffin', 3, 110),
(8, 'Veg Sandwich', 4, 150),
(9, 'Grilled Cheese Sandwich', 4, 180),
(10, 'Chocolate Lava Cake', 5, 220);

select*from menu_items;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    join_date DATE
);
INSERT INTO customers (customer_id, customer_name, phone, join_date) VALUES
(101, 'Rohan Sharma', '9876543210', '2024-01-11'),
(102, 'Aditi Verma', '9988776655', '2024-02-18'),
(103, 'Mehul Jain', '9090909090', '2024-03-05'),
(104, 'Priya Gupta', '8877665544', '2024-03-12'),
(105, 'Karan Patel', '7766554433', '2024-04-01');

select*from customers;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_datetime DATETIME NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
INSERT INTO orders (order_id, customer_id, order_datetime) VALUES
(5001, 101, '2024-03-01 10:15:00'),
(5002, 102, '2024-03-01 11:05:00'),
(5003, 103, '2024-03-02 17:25:00'),
(5004, 104, '2024-03-02 18:10:00'),
(5005, 105, '2024-03-03 10:50:00'),
(5006, 101, '2024-03-04 09:20:00'),
(5007, 102, '2024-03-04 19:15:00');

ALTER TABLE orders ADD employee_id INT;
ALTER TABLE orders 
ADD FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

UPDATE orders SET employee_id = 1 WHERE order_id IN (5001, 5004);
UPDATE orders SET employee_id = 2 WHERE order_id IN (5002, 5005);
UPDATE orders SET employee_id = 4 WHERE order_id IN (5003, 5006, 5007);

select*from orders;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    item_id INT,
    quantity INT NOT NULL,

    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);
INSERT INTO order_items (order_item_id, order_id, item_id, quantity) VALUES
(1, 5001, 1, 2),
(2, 5001, 6, 1),
(3, 5002, 2, 1),
(4, 5002, 10, 1),
(5, 5003, 4, 2),
(6, 5003, 7, 1),
(7, 5004, 9, 1),
(8, 5004, 1, 1),
(9, 5005, 3, 2),
(10, 5005, 6, 1),
(11, 5006, 8, 2),
(12, 5007, 5, 1);

select*from order_items;

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    role VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(10,2)
);

INSERT INTO employees (employee_id, employee_name, role, hire_date, salary) VALUES
(1, 'Aman Kulkarni', 'Barista', '2023-06-15', 18000),
(2, 'Sneha Patil', 'Cashier', '2023-08-10', 16000),
(3, 'Rohit Deshmukh', 'Manager', '2022-12-01', 30000),
(4, 'Neha Joshi', 'Barista', '2024-01-20', 17500);

select*from employees;


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_method VARCHAR(30),
    payment_status VARCHAR(20),
    amount DECIMAL(10,2),
    payment_date DATETIME,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO payments (payment_id, order_id, payment_method, payment_status, amount, payment_date) VALUES
(1, 5001, 'UPI', 'SUCCESS', 450, '2024-03-01 10:20:00'),
(2, 5002, 'CARD', 'SUCCESS', 420, '2024-03-01 11:10:00'),
(3, 5003, 'CASH', 'SUCCESS', 450, '2024-03-02 17:30:00'),
(4, 5004, 'UPI', 'FAILED', 180, '2024-03-02 18:15:00'),
(5, 5004, 'CARD', 'SUCCESS', 180, '2024-03-02 18:17:00'),
(6, 5005, 'UPI', 'SUCCESS', 390, '2024-03-03 10:55:00'),
(7, 5006, 'CASH', 'SUCCESS', 300, '2024-03-04 09:25:00'),
(8, 5007, 'UPI', 'SUCCESS', 120, '2024-03-04 19:20:00');

select*from payments;


CREATE TABLE inventory (
    item_id INT PRIMARY KEY,
    stock_quantity INT,
    reorder_level INT,
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);
INSERT INTO inventory (item_id, stock_quantity, reorder_level) VALUES
(1, 50, 15),
(2, 40, 10),
(3, 35, 10),
(4, 30, 10),
(5, 25, 8),
(6, 60, 20),
(7, 45, 15),
(8, 20, 8),
(9, 18, 6),
(10, 25, 10);

select*from inventory;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    contact VARCHAR(15)
);
INSERT INTO suppliers (supplier_id, supplier_name, contact) VALUES
(1, 'FreshBeans Pvt Ltd', '9876501234'),
(2, 'Daily Dairy Suppliers', '9988774455'),
(3, 'BakeHouse Essentials', '9123456789');

select*from suppliers;


CREATE TABLE supplier_items (
    supplier_id INT,
    item_id INT,
    cost_price DECIMAL(10,2),
    PRIMARY KEY (supplier_id, item_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);
INSERT INTO supplier_items (supplier_id, item_id, cost_price) VALUES
(1, 1, 90),
(1, 2, 100),
(1, 3, 75),
(1, 4, 85),
(1, 5, 60),
(3, 6, 40),
(3, 7, 55),
(3, 10, 120),
(2, 8, 80),
(2, 9, 95);


select*from supplier_items;


-- Total Revenue (Successful Payments Only)
SELECT 
    SUM(amount) AS total_revenue
FROM payments
WHERE payment_status = 'SUCCESS';


-- Daily Sales Performance
SELECT 
    DATE(o.order_datetime) AS order_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(p.amount) AS daily_revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY DATE(o.order_datetime)
ORDER BY order_date;


-- Monthly Revenue Trend
SELECT 
    DATE_FORMAT(o.order_datetime, '%Y-%m') AS month,
    SUM(p.amount) AS monthly_revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY month
ORDER BY month;

-- Top 5 Best-Selling Items
SELECT 
    mi.item_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM order_items oi
JOIN menu_items mi ON oi.item_id = mi.item_id
GROUP BY mi.item_name
ORDER BY total_quantity_sold DESC
LIMIT 5;


-- Category-Wise Revenue Contribution
SELECT 
    c.category_name,
    SUM(oi.quantity * mi.price) AS revenue
FROM order_items oi
JOIN menu_items mi ON oi.item_id = mi.item_id
JOIN categories c ON mi.category_id = c.category_id
GROUP BY c.category_name
ORDER BY revenue DESC;


-- Customer Lifetime Value (CLV)
SELECT 
    c.customer_name,
    SUM(p.amount) AS lifetime_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY c.customer_name
ORDER BY lifetime_value DESC;


-- Employee Sales Performance
SELECT 
    e.employee_name,
    COUNT(DISTINCT o.order_id) AS total_orders_handled,
    SUM(p.amount) AS total_sales
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY e.employee_name
ORDER BY total_sales DESC;


-- Profit Analysis (Item-Level lifetime profit)
SELECT 
    mi.item_name,
    SUM((mi.price - si.cost_price) * oi.quantity) AS total_profit
FROM order_items oi
JOIN menu_items mi ON oi.item_id = mi.item_id
JOIN supplier_items si ON mi.item_id = si.item_id
GROUP BY mi.item_name
ORDER BY total_profit DESC;


-- Inventory Reorder Alert
SELECT 
    mi.item_name,
    i.stock_quantity,
    i.reorder_level
FROM inventory i
JOIN menu_items mi ON i.item_id = mi.item_id
WHERE i.stock_quantity <= i.reorder_level;

-- Payment Method Analysis
SELECT 
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM payments
WHERE payment_status = 'SUCCESS'
GROUP BY payment_method
ORDER BY total_amount DESC;








