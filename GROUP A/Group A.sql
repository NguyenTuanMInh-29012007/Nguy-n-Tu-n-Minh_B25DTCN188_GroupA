create database GroupA;
use GroupA;


CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);


CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    address VARCHAR(100),
    phone VARCHAR(15)
);


CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    category_id INT,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL CHECK(stock >= 0),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);


CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    order_status VARCHAR(50) NOT NULL DEFAULT "Pending",
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_money DECIMAL(10, 2),
    shipping_address VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);


CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK(quantity > 0),
    Final_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);


INSERT INTO Categories (category_name) 
VALUES 
('Electronics'), 
('Fashion'), 
('Home Decor'), 
('Books'), 
('Beauty');


INSERT INTO Users (user_name, email, address, phone) 
VALUES 
('User Alpha', 'alpha@example.com', 'Hanoi', '0123'),
('User Beta', 'beta@example.com', 'HCM', '0456'),
('User Gamma', 'gamma@example.com', 'Danang', '0789'),
('User Delta', 'delta@example.com', 'Cantho', '0111'),
('User Epsilon', 'epsilon@example.com', 'Hai Phong', '0222');


INSERT INTO Products (category_id, product_name, price, stock) 
VALUES 
(1, 'Laptop Gaming', 25000000, 10),
(1, 'Smartphone X', 15000000, 20),
(2, 'T-Shirt Cotton', 300000, 100),
(3, 'Wall Clock', 500000, 50),
(4, 'SQL CookBook', 450000, 0);


INSERT INTO Orders (user_id, order_status, order_date, total_money, shipping_address) VALUES 
(1, 'Paid', '2026-01-10 10:00:00', 40000000, 'Hanoi'),
(2, 'Paid', '2026-02-15 14:30:00', 15300000, 'HCM'),
(3, 'Pending', '2026-03-20 09:15:00', 500000, 'Danang'),
(1, 'Paid', '2026-04-01 16:00:00', 300000, 'Hanoi'),
(4, 'Paid', '2026-04-25 11:00:00', 25000000, 'Cantho');


INSERT INTO Order_Details (order_id, product_id, quantity, Final_price) 
VALUES 
(1, 1, 1, 25000000), 
(1, 2, 1, 15000000),
(2, 2, 1, 15000000), 
(2, 3, 1, 300000),
(3, 4, 1, 500000),
(4, 3, 1, 300000),
(5, 1, 1, 25000000);


-- Q1: lấy danh sách
SELECT order_id, order_date, u.user_name, total_money
FROM Orders o
JOIN Users u ON u.user_id = o.user_id;

-- Q2: tìm tất cả sanr phẩm  category = 'Electronics'
SELECT p.*
FROM Products p
JOIN Categories c ON c.category_id = p.category_id
WHERE c.category_name = 'Electronics';

-- Q3: tìm danh sách
SELECT user_id , user_name, email
FROM Users;

-- Q4: tổng số tiền tất cả đơn hàng trong hêj thống
SELECT SUM(total_money) as 'Tổng số tiền'
FROM Orders;

-- Q5: tính tổng số lượng đã bán theo Product
SELECT p.product_id, p.product_name, SUM(od.quantity) as 'số sản phẩm'
FROM Products p 
LEFT JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY p.product_id , p.product_name;

-- Q6: tìm sản phẩm có tổng số lượng bán lớn nhất
SELECT product_id, SUM(quantity) as totalmax_quantity
FROM Order_Details
GROUP BY product_id
ORDER BY totalmax_quantity DESC 
LIMIT 1;

-- Q7: lấy danh sách
SELECT o.order_id, u.user_name, o.total_money, COUNT(od.quantity) as 'Số sản phẩm'
FROM Orders o
JOIN Users u ON u.user_id = o.user_id
JOIN Order_Details od ON od.order_id = o.order_id
GROUP BY o.order_id;

-- Q8: tìm sản phẩm không xuất hiện trong bất kì Order_Details nào
SELECT * FROM Products
WHERE product_id NOT IN (
	SELECT product_id
    FROM Order_Details
);

-- Q9: tìm danh sách users từng mua hàng kèm số đơn hàng
SELECT u.user_id , u.user_name, COUNT(o.order_id) as 'Số đơn hàng'
FROM Users u
JOIN Orders o ON o.user_id = u.user_id
GROUP BY u.user_id;

-- Q10: tìm sản phẩm có giá > tb(tất cả sản phẩm)
SELECT * FROM Products
WHERE price > (SELECT AVG(price) FROM Products);

-- Q11: tìm users có tổng chi tiêu > mức trung bình của tất cả
SELECT user_id , SUM(total_money) as user_totalPrice
FROM Orders
GROUP BY user_id 
HAVING user_totalPrice > (
	SELECT AVG(total_money)
    FROM (
		SELECT SUM(total_money) as total_money
        FROM Orders
        GROUP BY user_id
    ) as table_temp
);

-- Q12 tìm đơn hàng có giá trị lớn nhất
SELECT * FROM Orders
ORDER BY total_money DESC
LIMIT 1;

-- Q13: tìm category tổng doanh thu cao nhất
SELECT c.category_id, c.category_name, SUM(od.Final_price * od.quantity) as total_price
FROM Categories c
JOIN Products p ON p.category_id = c.category_id
JOIN Order_Details od ON od.Product_id = p.Product_id
GROUP BY c.category_id, c.category_name
ORDER BY total_price DESC
LIMIT 1;

-- Q14 top 3 san phầm bản chạy nhất theo quantity , (theo product_id nhỏ hơn lên đầu)
SELECT od.product_id, p.product_name ,SUM(quantity) as total_quantity
FROM Order_Details od
JOIN Products p ON p.product_id = od.product_id
GROUP BY od.product_id
ORDER BY total_quantity DESC , od.product_id 
LIMIT 3; 

-- Q15: user chưa đặt bất kì đơn nào
SELECT u.user_id , u.user_name
FROM Users u
LEFT JOIN Orders o ON o.user_id = u.user_id
WHERE o.order_id IS NULL;



-- em dùng phần này phục vụ cho làm các câu hỏi ạ
SELECT * FROM Categories;
SELECT * FROM Users;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM Order_Details;


