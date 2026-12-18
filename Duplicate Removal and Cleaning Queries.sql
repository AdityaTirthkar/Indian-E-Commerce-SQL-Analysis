--Removing Duplicates from Sales Table 
select distinct * into #sales from sales
select * from #sales
truncate table sales
insert into sales select * from #sales
select * from sales 

--Removing Duplicates from Customers Table 
select distinct * into #customer from Customers
select * from #customer
truncate table Customers
insert into Customers select * from #customer
select * from Customers 

--Removing Duplicates from Products Table 
select distinct * into #products from products
select * from #products
truncate table products
insert into products select * from #products
select * from products

--Replacing Null with 'No Coupon'
select * from sales
update sales
set Coupon_Code='No Coupon'
where Coupon_Code is null
select * from sales

--Cleaning Messy Original_Price column decimal into 2 decimal 
update products 
set Original_Price=round(Original_Price,2)
select * from products

--Cleaning Messy Discounted_Amount decimal into 2 decimal 
update products 
set Discount_Amount=round(Discount_Amount,2)
select * from products

--Cleaning Messy Selling_Price decimal into 2 decimal 
update products 
set Selling_Price=round(Selling_Price,2)
select * from products

--Cleaning Messy Weight decimal into 2 decimal 
update products 
set Weight_kg=round(Weight_kg,2)

--Cleaning Messy Avg_Rating decimal into 2 decimal 
update products 
set Avg_Rating=round(Avg_Rating,2)

--Cleaning Messy Total_Spent decimal into 2 decimal 
update Customers 
set Total_Spent=round(Total_Spent,2)

/*
	Keeping NULL in other Columns and Rows for better calculation in aggregate function
	Other than above performed queries each table has been cleaned
*/