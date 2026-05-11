CREATE DATABASE SocialNetworkManagement;
USE SocialNetworkManagement;

-- PHẦN I - TẠO BẢNG (DDL)

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    gender BIT NOT NULL,
    birth_date DATE NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE,
    customer_type VARCHAR(20) DEFAULT 'Normal'
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK(price > 0),
    stock INT DEFAULT 0 CHECK(stock >= 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Details (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK(quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK(unit_price > 0),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- PHẦN II - THÊM DỮ LIỆU

INSERT INTO Customers(full_name, gender, birth_date, email, phone, customer_type)
VALUES
('Nguyen Van A', 1, '2001-05-10', 'a@gmail.com', '0901111111', 'VIP'),
('Tran Thi B', 0, '1999-02-15', 'b@gmail.com', '0902222222', 'Normal'),
('Le Van C', 1, '2005-08-20', 'c@gmail.com', '0903333333', 'VIP'),
('Pham Thi D', 0, '2003-12-01', 'd@gmail.com', '0904444444', 'Normal'),
('Hoang Van E', 1, '1998-07-25', 'e@gmail.com', '0905555555', 'VIP');

INSERT INTO Categories(category_name)
VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('My pham');

INSERT INTO Products(product_name, price, stock, category_id)
VALUES
('Iphone 15', 25000000, 10, 1),
('Laptop Asus', 18000000, 5, 1),
('Ao Hoodie', 500000, 20, 2),
('Noi chien khong dau', 2000000, 8, 3),
('Sach SQL', 150000, 50, 4),
('Son moi', 300000, 15, 5),
('Tai nghe Bluetooth', 1200000, 12, 1);

INSERT INTO Orders(customer_id, order_date, status)
VALUES
(1, '2026-05-01 10:00:00', 'Completed'),
(2, '2026-05-02 09:30:00', 'Completed'),
(1, '2026-05-03 14:00:00', 'Pending'),
(3, '2026-05-04 16:00:00', 'Completed'),
(5, '2026-05-05 11:15:00', 'Cancelled');

INSERT INTO Order_Details(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 25000000),
(1, 7, 2, 1200000),
(2, 3, 3, 500000),
(3, 2, 1, 18000000),
(4, 5, 2, 150000);

-- PHẦN III - CẬP NHẬT

-- Cập nhật giá sản phẩm
UPDATE Products
SET price = 26000000
WHERE product_id = 1;

-- Cập nhật email khách hàng
UPDATE Customers
SET email = 'newemail@gmail.com'
WHERE customer_id = 2;

-- PHẦN IV - XÓA DỮ LIỆU

-- Xóa chi tiết đơn hàng không hợp lệ
DELETE FROM Order_Details
WHERE order_detail_id = 5;

-- PHẦN V - TRUY VẤN

-- 1. Danh sách khách hàng + CASE
SELECT
    full_name AS 'Ho Ten',
    email AS 'Email',
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS 'Gioi Tinh'
FROM Customers;

-- 2. 3 khách hàng trẻ tuổi nhất
SELECT
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customers
ORDER BY age ASC
LIMIT 3;

-- 3. Danh sách đơn hàng + tên khách hàng
SELECT
    o.order_id,
    c.full_name,
    o.order_date,
    o.status
FROM Orders o
INNER JOIN Customers c
ON o.customer_id = c.customer_id;

-- 4. Đếm số lượng sản phẩm theo danh mục
SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Categories c
INNER JOIN Products p
ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

-- 5. Sản phẩm có giá lớn hơn trung bình
SELECT *
FROM Products
WHERE price > (
    SELECT AVG(price)
    FROM Products
);

-- 6. Khách hàng chưa từng đặt hàng
SELECT *
FROM Customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM Orders
);

-- 7. Danh mục có doanh thu > 120% doanh thu trung bình
SELECT
    c.category_name,
    SUM(od.quantity * od.unit_price) AS revenue
FROM Categories c
INNER JOIN Products p
ON c.category_id = p.category_id
INNER JOIN Order_Details od
ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING revenue > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT
            SUM(od.quantity * od.unit_price) AS total_revenue
        FROM Categories c
        INNER JOIN Products p
        ON c.category_id = p.category_id
        INNER JOIN Order_Details od
        ON p.product_id = od.product_id
        GROUP BY c.category_id
    ) AS revenue_table
);

-- 8. Sản phẩm đắt nhất từng danh mục
SELECT
    p1.product_name,
    p1.price,
    c.category_name
FROM Products p1
INNER JOIN Categories c
ON p1.category_id = c.category_id
WHERE p1.price = (
    SELECT MAX(p2.price)
    FROM Products p2
    WHERE p2.category_id = p1.category_id
);

-- 9. Khách hàng VIP đã mua sản phẩm thuộc danh mục Điện tử
SELECT full_name
FROM Customers
WHERE customer_type = 'VIP'
AND customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Details
        WHERE product_id IN (
            SELECT product_id
            FROM Products
            WHERE category_id = (
                SELECT category_id
                FROM Categories
                WHERE category_name = 'Dien tu'
            )
        )
    )
);
