create database session08_thuchanh;
use session08_thuchanh;

create table customers (
    customer_id int auto_increment primary key,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(10) not null unique
);

create table categories (
    category_id int auto_increment primary key,
    category_name varchar(255) not null unique
);

create table products (
    product_id int auto_increment primary key,
    product_name varchar(255) not null unique,
    price decimal(10,2) not null check (price > 0),
    category_id int not null,
    foreign key (category_id) references categories(category_id)
);

create table orders (
    order_id int auto_increment primary key,
    customer_id int not null,
    order_date datetime default current_timestamp,
    status enum('Pending', 'Completed', 'Cancel') default 'Pending',
    foreign key (customer_id) references customers(customer_id)
);

create table order_items (
    order_item_id int auto_increment primary key,
    order_id int,
    product_id int,
    quantity int not null check (quantity > 0),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

insert into customers (customer_name, email, phone) values
('Nguyễn Văn A', 'a@gmail.com', '0901111111'),
('Trần Thị B', 'b@gmail.com', '0902222222'),
('Lê Văn C', 'c@gmail.com', '0903333333'),
('Phạm Thị D', 'd@gmail.com', '0904444444'),
('Hoàng Văn E', 'e@gmail.com', '0905555555');

insert into categories (category_name) values
('Điện thoại'),
('Laptop'),
('Phụ kiện'),
('Thiết bị văn phòng');

insert into products (product_name, price, category_id) values
('iPhone 15', 25000000, 1),
('Samsung S23', 20000000, 1),
('Laptop Dell XPS', 32000000, 2),
('MacBook Air M2', 28000000, 2),
('Chuột Logitech', 800000, 3),
('Bàn phím cơ', 1500000, 3),
('Máy in HP', 4500000, 4);

insert into orders (customer_id, order_date, status) values
(1, '2024-01-10', 'Completed'),
(1, '2024-02-15', 'Completed'),
(2, '2024-03-05', 'Pending'),
(3, '2024-03-20', 'Completed'),
(3, '2024-04-01', 'Cancel'),
(4, '2024-04-18', 'Completed');

insert into order_items (order_id, product_id, quantity) values
(1, 1, 1),
(1, 5, 2),
(2, 3, 1),
(2, 6, 1),
(3, 2, 1),
(4, 4, 1),
(4, 5, 3),
(6, 7, 2);

-- Lấy danh sách tất cả danh mục sản phẩm trong hệ thống.
select * from categories;

-- Lấy danh sách đơn hàng có trạng thái là COMPLETED
select * from orders where status = 'Completed';

-- Lấy danh sách sản phẩm và sắp xếp theo giá giảm dần
select * from products order by price desc;

-- Lấy 5 sản phẩm có giá cao nhất, bỏ qua 2 sản phẩm đầu tiên
select * from products order by price desc limit 5 offset 2;

-- Lấy danh sách sản phẩm kèm tên danh mục
select p.product_name, p.price, c.category_name from products p
join categories c on p.category_id = c.category_id;

-- Danh sách đơn hàng
select o.order_id, o.order_date, c.customer_name, o.status from orders o
join customers c on o.customer_id = c.customer_id;

-- Tính tổng số lượng sản phẩm trong từng đơn hàng
select order_id, sum(quantity) as total_quantity from order_items group by order_id;

-- Thống kê số đơn hàng của mỗi khách hàng
select c.customer_name, count(o.order_id) as total_orders from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name;

-- Lấy danh sách khách hàng có tổng số đơn hàng ≥ 2
select c.customer_name, count(o.order_id) as total_orders from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having count(o.order_id) >= 2;

-- Thống kê giá trung bình, thấp nhất và cao nhất của sản phẩm theo danh mục
select c.category_name, 
avg(p.price) as avg_price, 
min(p.price) as min_price, 
max(p.price) as max_price from products p
join categories c on p.category_id = c.category_id
group by c.category_id, c.category_name;

-- Sản phẩm có giá > giá trung bình
select * from products where price > (select avg(price) from products);

-- Khách đã từng đặt ít nhất 1 đơn
select * from customers where customer_id in (select customer_id from orders);

-- Đơn hàng có tổng số lượng sản phẩm lớn nhất
select order_id from order_items group by order_id having sum(quantity) = (
select max(total_qty) 
from (select sum(quantity) as total_qty from order_items group by order_id) t);

-- Lấy tên khách hàng đã mua sản phẩm thuộc danh mục có giá trung bình cao nhất
select distinct c.customer_name from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
where p.category_id = 
(select category_id from products 
group by category_id 
order by avg(price) desc 
limit 1);

-- Thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
select c.customer_name, sum(t.total_quantity) as total_products
from customers c
join (select o.customer_id, 
sum(oi.quantity) as total_quantity 
from orders o 
join order_items oi on o.order_id = oi.order_id 
group by o.customer_id) t on c.customer_id = t.customer_id
group by c.customer_name;

-- Sản phẩm có giá cao nhất (subquery trả về 1 giá trị)
select * from products where price = (select max(price) from products);
