-- Create database for food_delivery_db
CREATE DATABASE food_delivery_db;

-- Using db food_delivery_db
USE food_delivery_db;

-----------------------------------------------------------------------------
-- CREATE TABLES
-----------------------------------------------------------------------------

-- 1. CUSTOMERS TABLE
CREATE TABLE Customers (
customer_id INT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
phone VARCHAR(15),
address VARCHAR(255));

-- 2. RESTAURANTS TABLE
CREATE TABLE Restaurants (
restaurant_id INT PRIMARY KEY,
name VARCHAR(150) NOT NULL,
location VARCHAR(200),
rating DECIMAL(2,1));

-- 3. MENU ITEMS TABLE
CREATE TABLE MenuItems (
item_id INT PRIMARY KEY,
restaurant_id INT,
item_name VARCHAR(150) NOT NULL,
price DECIMAL(10,2),
category VARCHAR(50),
FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id));

-- 4. DELIVERY PARTNERS TABLE
CREATE TABLE DeliveryPartners (
partner_id INT PRIMARY KEY,
name VARCHAR(100),
phone VARCHAR(15));

-- 5. ORDERS TABLE
CREATE TABLE Orders (
order_id INT PRIMARY KEY,
customer_id INT,
restaurant_id INT,
partner_id INT,
order_datetime DATETIME,
total_amount DECIMAL(10,2),
status VARCHAR(50),
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id),
FOREIGN KEY (partner_id) REFERENCES DeliveryPartners(partner_id));

-- 6. ORDER ITEMS TABLE
CREATE TABLE OrderItems (
order_item_id INT PRIMARY KEY,
order_id INT,
item_id INT,
quantity INT CHECK (quantity > 0),
FOREIGN KEY (order_id) REFERENCES Orders(order_id),
FOREIGN KEY (item_id) REFERENCES MenuItems(item_id));

-- ADDITIONAL CONSTRAINTS

-- Restaurant rating must be between 1 and 5
ALTER TABLE Restaurants
ADD CONSTRAINT rating_limit CHECK (rating BETWEEN 1 AND 5);

-- Menu item price must be positive
ALTER TABLE MenuItems
ADD CONSTRAINT positive_price CHECK (price > 0);

-----------------------------------------------------------------------------
-- INSERT SAMPLE DATA
-----------------------------------------------------------------------------

-- CUSTOMERS
INSERT INTO Customers (customer_id, name, phone, address)
VALUES (1, 'Amit Sharma', '9876543210', 'Delhi'),
(2, 'Neha Gupta', '9988776655', 'Mumbai'),
(3, 'Rohan Mehta', '9090909090', 'Bangalore'),
(4, 'Sana Khan', '8877665544', 'Hyderabad');

SELECT * FROM customers;

-- RESTAURANTS
INSERT INTO Restaurants (restaurant_id, name, location, rating)
VALUES (101, 'Pizza Palace', 'Delhi', 4.5),
(102, 'Burger Hub', 'Mumbai', 4.3),
(103, 'Tandoori Treats', 'Bangalore', 4.6),
(104, 'Chinese Corner', 'Hyderabad', 4.1);

SELECT * FROM restaurants;

-- MENU ITEMS
INSERT INTO MenuItems (item_id, restaurant_id, item_name, price, category)
VALUES (1001, 101, 'Margherita Pizza', 299.00, 'Pizza'),
(1002, 101, 'Farmhouse Pizza', 399.00, 'Pizza'),
(1003, 102, 'Cheese Burger', 149.00, 'Burgers'),
(1004, 103, 'Paneer Tikka', 249.00, 'Indian'),
(1005, 104, 'Veg Noodles', 199.00, 'Chinese'),
(1006, 102, 'Fries', 99.00, 'Sides');

SELECT * FROM menuitems;

-- DELIVERY PARTNERS 
INSERT INTO DeliveryPartners (partner_id, name, phone)
VALUES (501, 'Ravi Kumar', '9876512345'),
(502, 'Suresh Yadav', '9988665544'),
(503, 'Arjun Patel', '9090223344');

SELECT * FROM deliverypartners;

-- ORDERS
INSERT INTO Orders (order_id, customer_id, restaurant_id, partner_id, order_datetime, total_amount, status)
VALUES (1, 1, 101, 501, '2024-03-01 12:30:00', 698.00, 'Delivered'),
(2, 2, 102, 502, '2024-03-05 15:45:00', 248.00, 'Delivered'),
(3, 3, 103, 501, '2024-03-08 19:10:00', 249.00, 'Pending'),
(4, 4, 104, 503, '2024-03-12 20:20:00', 199.00, 'Delivered');

SELECT * FROM orders;

-- ORDER ITEMS
INSERT INTO OrderItems (order_item_id, order_id, item_id, quantity)
VALUES (1, 1, 1001, 2),
(2, 1, 1002, 1),
(3, 2, 1003, 1),
(4, 2, 1006, 1),
(5, 3, 1004, 1),
(6, 4, 1005, 1);

SELECT * FROM orderitems;

-----------------------------------------------------------------------------
-- QUERIES
-----------------------------------------------------------------------------

-- 1. Menu items priced above 200
SELECT item_name, price FROM MenuItems WHERE price > 200;

-- 2. Top selling menu items
SELECT mi.item_name, SUM(oi.quantity) AS total_quantity
FROM OrderItems oi
JOIN MenuItems mi ON oi.item_id = mi.item_id
GROUP BY mi.item_name
ORDER BY total_quantity DESC;

-- 3. Most ordered restaurant
SELECT r.name AS restaurant, COUNT(o.order_id) AS total_orders
FROM Orders o
JOIN Restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.name
ORDER BY total_orders DESC;

-- 4. Total revenue per restaurant
SELECT r.name AS restaurant, SUM(o.total_amount) AS revenue
FROM Orders o
JOIN Restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.name
ORDER BY revenue DESC;

-- 5. Best delivery partner (most orders delivered)
SELECT dp.name AS partner, COUNT(o.order_id) AS delivered_orders
FROM Orders o
JOIN DeliveryPartners dp ON o.partner_id = dp.partner_id
WHERE o.status = 'Delivered'
GROUP BY dp.name
ORDER BY delivered_orders DESC;

-- 6. Most expensive menu items
SELECT item_name, price
FROM MenuItems
ORDER BY price DESC
LIMIT 5;

-- 7. Total orders by each customer
SELECT c.name AS customer, COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.name;

-- 8. Customers and their orders
SELECT c.name AS customer, o.order_id, o.total_amount
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id;

-- 9. Order details (customer + restaurant + partner)
SELECT o.order_id, c.name AS customer, r.name AS restaurant, dp.name AS delivery_partner, o.total_amount
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Restaurants r ON o.restaurant_id = r.restaurant_id
JOIN DeliveryPartners dp ON o.partner_id = dp.partner_id;

-- 10. Order items and their food names
SELECT oi.order_id, m.item_name, oi.quantity
FROM OrderItems oi
JOIN MenuItems m ON oi.item_id = m.item_id;

-----------------------------------------------------------------------------
-- VIEWS
-----------------------------------------------------------------------------

-- 1. Customer Order Summary View
CREATE VIEW customer_order_summary AS (
SELECT c.customer_id, c.name AS customer, o.order_id, o.total_amount, o.status, o.order_datetime
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id);

-- 2. Restaurant Performance View
CREATE VIEW restaurant_performance AS (
SELECT r.restaurant_id, r.name AS restaurant, COUNT(o.order_id) AS total_orders, SUM(o.total_amount) AS total_revenue
FROM Restaurants r
LEFT JOIN Orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name);

-- 3. Delivery Partner Overview View
CREATE VIEW delivery_partner_overview AS (
SELECT dp.partner_id, dp.name AS partner, COUNT(o.order_id) AS total_deliveries
FROM DeliveryPartners dp
LEFT JOIN Orders o ON dp.partner_id = o.partner_id
GROUP BY dp.partner_id, dp.name);


