create database if not exists salesmanagement;
use salesmanagement;

create table if not exists customers (
    customer_id int auto_increment primary key,
    full_name varchar(100) not null,
    dob date not null,
    gender tinyint not null,
    email varchar(100) unique not null,
    phone_number varchar(15) unique not null
);

create table if not exists categories (
    category_id int auto_increment primary key,
    category_name varchar(100) not null unique
);

create table if not exists products (
    product_id int auto_increment primary key,
    category_id int not null,
    product_name varchar(100) not null,
    product_price decimal(10,2) not null,
    foreign key (category_id) references categories(category_id)
);

create table if not exists orders (
    order_id int auto_increment primary key,
    customer_id int not null,
    order_date date not null,
    foreign key (customer_id) references customers(customer_id)
);

create table if not exists order_details (
    order_id int not null,
    product_id int not null,
    quantity int not null,
    order_price decimal(10,2) not null,
    primary key (order_id, product_id),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

insert into customers(full_name, dob, gender, email, phone_number)
values
('Nguyen Van An', '2002-05-12', 1, 'an@gmail.com', '0901111111'),
('Tran Thi Bich', '1999-09-21', 0, 'bich@gmail.com', '0902222222'),
('Le Minh Quan', '2001-11-10', 1, 'quan@gmail.com', '0903333333'),
('Pham Thu Ha', '1998-03-15', 0, 'ha@gmail.com', '0904444444'),
('Hoang Gia Bao', '2003-07-08', 1, 'bao@gmail.com', '0905555555');

insert into categories(category_name)
values
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('The thao');

insert into products(category_id, product_name, product_price)
values
(1, 'Laptop Dell', 22000000),
(1, 'iPhone 15', 28000000),
(2, 'Ao Hoodie', 450000),
(3, 'Noi chien khong dau', 1800000),
(4, 'Sach SQL Co Ban', 120000),
(5, 'Giay Adidas', 2500000);

insert into orders(customer_id, order_date)
values
(1, '2025-05-01'),
(2, '2025-05-02'),
(3, '2025-05-03'),
(1, '2025-05-04'),
(4, '2025-05-05');

insert into order_details(order_id, product_id, quantity, order_price)
values
(1, 1, 1, 22000000),
(1, 5, 2, 5000000),
(2, 2, 1, 28000000),
(3, 3, 3, 1350000),
(4, 4, 2, 240000),
(5, 6, 1, 2500000);

set sql_safe_updates = 0;

update products
set product_name = 'other'
where product_id = 1;

update customers
set email = 'ngvantruon@gmail.com'
where customer_id = 1;

delete from order_details
where order_id = 1;

set sql_safe_updates = 1;

select 
    full_name,
    email,
    case
        when gender = 1 then 'Nam'
        when gender = 0 then 'Nu'
        else 'Khac'
    end as sex
from customers;

select *
from customers
order by (year(now()) - year(dob)) asc
limit 3;

select 
    o.order_id,
    o.order_date,
    c.full_name
from orders o
inner join customers c
on o.customer_id = c.customer_id;

select 
    c.category_name,
    count(p.product_id) as total_product
from categories c
inner join products p
on c.category_id = p.category_id
group by c.category_id, c.category_name
having count(p.product_id) >= 2;

select *
from products
where product_price > (
    select avg(product_price)
    from products
);

select *
from customers
where customer_id not in (
    select customer_id
    from orders
);

select 
    c.category_name,
    sum(od.quantity * od.order_price) as revenue
from categories c
inner join products p
on c.category_id = p.category_id
inner join order_details od
on p.product_id = od.product_id
group by c.category_id, c.category_name
having sum(od.quantity * od.order_price) > (
    select avg(category_revenue) * 1.2
    from (
        select 
            sum(od2.quantity * od2.order_price) as category_revenue
        from order_details od2
        inner join products p2
        on od2.product_id = p2.product_id
        group by p2.category_id
    ) as revenue_table
);

select 
    p.product_id,
    p.product_name,
    p.product_price,
    c.category_name
from products p
inner join categories c
on p.category_id = c.category_id;

select 
    p.product_id,
    p.product_name,
    p.product_price,
    c.category_name
from products p
inner join categories c
on p.category_id = c.category_id
where p.product_price = (
    select max(p2.product_price)
    from products p2
    where p.category_id = p2.category_id
);

select *
from customers c
inner join orders o
on c.customer_id = o.customer_id
inner join order_details od
on o.order_id = od.order_id
inner join products p
on od.product_id = p.product_id
inner join categories ct
on p.category_id = ct.category_id
where ct.category_name = 'Dien tu';