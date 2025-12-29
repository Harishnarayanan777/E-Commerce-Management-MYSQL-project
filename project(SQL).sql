create database project;
use project;
select count(*) from customers;
select count(*) from orders;
select count(*) from payments;
select count(*) from products;
select count(*) from shipping;
alter table customers modify account_created date;
alter table orders modify order_date date;
alter table customers modify last_login date;
-- task 1 --
update customers set loyalty_points=
case 
when age<25 then
loyalty_points+10 
when age between 25 and 40 then
loyalty_points+20
else
loyalty_points+5
end;
select * from customers;
use project;

-- task 2 --
select 
order_id,
sum(order_value)as total_order_value,
case 
when sum(order_value)>100000 then 'high'
when sum(order_value)between 50000 and 1000000 then'medium'
else 'low'
end as sales_category
from orders
group by order_id;
select * from orders;
describe orders;

-- task 3 --
SELECT 
    quantity,
    COUNT(CASE
        WHEN payment_method = 'credit card' THEN order_value
    END) AS credi_card_qty,
    COUNT(CASE
        WHEN payment_method = 'paypal' THEN order_value
    END) AS pay_pal_qty,
    COUNT(CASE
        WHEN payment_method = 'bank transfer' THEN order_value
    END) AS bank_transfer_qty
FROM
    orders
GROUP BY quantity;
use project;

-- task 4 --
select c.*,o.order_id,o.customer_id,o.product_id,o.order_date,o.order_status,o.quantity,o.discount,
o.shipping_cost,o.payment_method,o.order_value from customers c  join orders o on c.customer_id=o.customer_id;
select 
customer_id,
sum(order_value)as total_order_value,
rank()over(order by avg(order_value)desc) as rnk
from orders
 group by customer_id; 
 
-- task 5 --
SELECT 
    orders.*,
    p.product_id,
    p.product_name,
    p.brand,
    p.unit_price,
    p.stock_quantity
FROM
    orders
	JOIN
    products p ON o.product_id = p.product_id;
select 
product_id,
avg(quantity)as total_quantity,
rank()over(order by avg(quantity)desc) as rnk
from orders
group by product_id; 


-- task 6--
delimiter //
create procedure get_orders_by_customer (
    in p_customer_id int
)
begin
    select
        o.order_id,
        o.order_date,
        o.order_status,
        o.quantity,
        o.order_value,
        o.payment_method,
        o.shipping_cost
    from orders o
    where o.customer_id = p_customer_id;
end //
delimiter ;
CALL get_orders_by_customer(1001);


-- task 7--
delimiter //
create procedure get_customer_total_spending (
    in  p_customer_id int,
    out p_total_spending double
)
begin
    select 
        ifnull(sum(order_value), 0)
    into p_total_spending
    from orders
    where customer_id = p_customer_id;
end //
delimiter ;
set @total_spent = 0;

call get_customer_total_spending(101, @total_spent);
select @total_spent as total_spending;


-- task 8--
delimiter //
create trigger before_insert_customers_loyalty
before insert on customers
for each row
begin
    if new.loyalty_points is null then
	set new.loyalty_points=0;
    end if;
end //
delimiter ;
show triggers;
-- Inserting without loyalty points
insert into customers (customer_id, customer_name, email, age, country, city, account_created)
values (501, 'John Doe', 'john@example.com', 30, 'USA', 'New York', CURDATE());
select customer_id, loyalty_points
from customers
where customer_id = 501;


-- task 9--
delimiter //
CREATE TRIGGER after_insert_orders_update_stock
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END //
delimiter ;
show triggers;
SELECT product_id, product_name, stock_quantity
FROM products WHERE product_id = 1;    -- BEFORE TRIGGER  stock quantity 368
insert into orders(order_id,customer_id,product_id,quantity,order_date,order_value)
 values
(1001,101,1,62,curdate(),5000);
select*from products;
select*from orders;
select*from shipping;








