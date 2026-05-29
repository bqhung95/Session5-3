CREATE DATABASE Customers_Orders;
CREATE SCHEMA CO;
CREATE TABLE CO.Customers(
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE CO.Orders(
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE DEFAULT CURRENT_DATE,
    total_price INT,
    CONSTRAINT fk_oc_customer FOREIGN KEY (customer_id) REFERENCES CO.Customers(customer_id)

);

CREATE TABLE CO.Order_items(
    item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT,
    price INT,
    CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES CO.Order_items(order_id),
);

INSERT INTO CO.Customers (customer_id, customer_name, city)
VALUES
    (1, N'Nguyễn Văn A', N'Hà Nội'),
    (2, N'Trần Thị B',   N'Đà Nẵng'),
    (3, N'Lê Văn C',     N'Hồ Chí Minh'),
    (4, N'Phạm Thị D',   N'Hà Nội');

INSERT INTO CO.Orders (order_id, customer_id, order_date, total_price)
VALUES
    (101, 1, '2024-12-20', 3000),
    (102, 2, '2025-01-05', 1500),
    (103, 1, '2025-02-10', 2500),
    (104, 3, '2025-02-15', 4000),
    (105, 4, '2025-03-01',  800);

INSERT INTO CO.Order_items (item_id, order_id, product_id, quantity, price)
VALUES
    (1, 101, 1, 2, 1500),
    (2, 102, 2, 1, 1500),
    (3, 103, 3, 5,  500),
    (4, 104, 2, 4, 1000);

--- 1. Viết truy vấn hiển thị tổng doanh thu và tổng số đơn hàng của mỗi khách hàng:
---Chỉ hiển thị khách hàng có tổng doanh thu > 2000
---Dùng ALIAS: total_revenue và order_count
SELECT c.customer_name, SUM(o.total_price) as total_revenue, count(o.order_id) as order_count
    FROM CO.Orders o
INNER JOIN CO.Customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING SUM(o.total_price) > 2000;


--- 2. Viết truy vấn con (Subquery) để tìm doanh thu trung bình của tất cả khách hàng
SELECT AVG(sub.total_revenue) as avg_revenue
FROM(
        SELECT
            c.customer_name,
            c.customer_id,
            SUM(o.total_price) as total_revenue
        FROM CO.Orders o
                 INNER JOIN CO.Customers c ON o.customer_id = c.customer_id
        GROUP BY c.customer_id
) as sub;

--- a Sau đó hiển thị những khách hàng có doanh thu lớn hơn mức trung bình đó
SELECT  c.customer_name, SUM(o.total_price) as total_revenue
FROM CO.Orders o
INNER JOIN CO.Customers c on o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_price ) > (
         SELECT AVG(sub.total_revenue) as avg_revenue
         FROM(
                 SELECT
                     customer_id,
                     SUM(total_price) as total_revenue
                 FROM CO.Orders

                 GROUP BY customer_id
             ) as sub
);
--- 3. Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
SELECT c.city, SUM(o.total_price) as total_revenue
FROM CO.Orders o
INNER JOIN CO.Customers c ON o.customer_id = c.customer_id
GROUP BY c.city
ORDER BY SUM(o.total_price) DESC
LIMIT 1;

--(Mở rộng) Hãy dùng INNER JOIN giữa customers, orders, order_items để hiển thị chi tiết
--Tên khách hàng, tên thành phố, tổng sản phẩm đã mua, tổng chi tiêu
SELECT c.customer_name,
       c.city,
       SUM(oi.quantity) as "Tổng chi tiêu",
       SUM(oi.quantity * oi.price) as "Tổng sản phẩm đã mua"
    FROM CO.Customers c
INNER JOIN CO.Orders o ON c.customer_id = o.customer_id
INNER JOIN CO.Order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_name, c.city;