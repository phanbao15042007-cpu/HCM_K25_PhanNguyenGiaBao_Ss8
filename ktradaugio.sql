CREATE DATABASE BookStoreDB;
USE BookStoreDB;

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE Book (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    status BIT DEFAULT 1,
    publish_date DATE DEFAULT (CURRENT_DATE),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE BookOrder (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    book_id INT,
    FOREIGN KEY (book_id) REFERENCES Book(book_id) ON DELETE CASCADE,
    order_date DATE DEFAULT (CURRENT_DATE),
    delivery_date DATE
);

ALTER TABLE Book
ADD author_name VARCHAR(100) NOT NULL;

ALTER TABLE BookOrder
MODIFY customer_name VARCHAR(200);

ALTER TABLE BookOrder
ADD CONSTRAINT chk_delivery_date
CHECK (delivery_date >= order_date);

INSERT INTO Category
VALUES
(NULL, 'IT & Tech', 'Sách lập trình'),
(NULL, 'Business', 'Sách kinh doanh'),
(NULL, 'Novel', 'Tiểu thuyết');

INSERT INTO Book
VALUES
(NULL, 'Clean Code', 1, '2020-05-10', 500000, 1, 'Robert C. Martin'),
(NULL, 'Đắc Nhân Tâm', 0, '2018-08-20', 150000, 2, 'Dale Carnegie'),
(NULL, 'JavaScript Nâng cao', 1, '2023-01-15', 350000, 1, 'Kyle Simpson'),
(NULL, 'Nhà Giả Kim', 0, '2015-11-25', 120000, 3, 'Paulo Coelho');

INSERT INTO BookOrder
VALUES
(101, 'Nguyen Hai Nam', 1, '2025-01-10', '2025-01-15'),
(102, 'Tran Bao Ngoc', 3, '2025-02-05', '2025-02-10'),
(103, 'Le Hoang Yen', 4, '2025-03-12', NULL);

UPDATE Book
SET price = price + 50000
WHERE category_id = 1;
SET SQL_SAFE_UPDATES = 0;
UPDATE BookOrder
SET delivery_date = '2025-12-31'
WHERE delivery_date IS NULL;

DELETE FROM BookOrder
WHERE order_date < '2025-02-01';

SELECT
    title,
    author_name,
    CASE
        WHEN status = 1 THEN 'Còn hàng'
        ELSE 'Hết hàng'
    END AS status_name
FROM Book;

SELECT
    UPPER(title) AS title_upper,
    YEAR(CURDATE()) - YEAR(publish_date) AS publish_years
FROM Book;

SELECT
    b.title,
    b.price,
    c.category_name
FROM Book b
INNER JOIN Category c
ON b.category_id = c.category_id;

SELECT *
FROM Book
ORDER BY price DESC
LIMIT 2;

SELECT
    c.category_name,
    COUNT(b.book_id) AS total_books
FROM Category c
INNER JOIN Book b
ON c.category_id = b.category_id
GROUP BY c.category_name
HAVING COUNT(b.book_id) >= 2;

SELECT *
FROM Book
WHERE price > (
    SELECT AVG(price)
    FROM Book
);

SELECT *
FROM Book
WHERE book_id IN (
    SELECT book_id
    FROM BookOrder
);

SELECT *
FROM Book b1
WHERE price = (
    SELECT MAX(price)
    FROM Book b2
    WHERE b1.category_id = b2.category_id
);