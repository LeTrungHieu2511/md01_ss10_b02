--1
create table customers (
	id serial primary key,
	name varchar(50),
	credit_limit numeric(10,2)
);
create table orders(
	id serial primary key,
	customer_id int,
	order_amount int not null, 
	foreign key (customer_id) references customers(id)
);

--2
create or replace function check_credit_limit()
returns trigger
as
$$
declare 
	v_limit numeric;
	v_total numeric;
begin
	select credit_limit
	into v_limit
	from customers
	where id=new.customer_id;

	select sum(order_amount)
	into v_total
	from orders
	where customer_id=new.customer_id;

	if v_total+new.order_amount>v_limit then
		raise exception 'Vượt quá hạn mức tín dụng';
	end if;
	
	return new;
end;
$$
language plpgsql;

--3
create trigger trg_check_credit
before insert
on orders
for each row
execute function check_credit_limit();

--4
insert into customers( name, credit_limit)
VALUES
('Nguyễn Văn A',5000),
('Trần Văn B',2000),
('Lê Văn C',10000);
insert into orders(customer_id, order_amount)
values(1,1000)
insert into orders(customer_id, order_amount)
values(1,10000)














