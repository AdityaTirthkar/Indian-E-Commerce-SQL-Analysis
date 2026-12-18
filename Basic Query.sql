/*
Basic Query To Understand Base Grounds of Company
*/

select * from sales
select * from products
select * from Customers

--1. How many total orders, customers, and products are there?
select count(Order_ID) [Total Orders] from sales
select distinct count(Customer_ID) [Total Customers] from Customers
select count(Product_ID) [Total Products] from products

--2. What is the total revenue (Total_Amount)?
select round(sum(Total_Amount),2)[Total Revenue ₹] from sales

--3. What is the average order value?
select round(avg(Order_Value),2)[Average Order Value] from sales

--4. How many orders are cancelled, returned, and delivered? (by Order_Status)
select count(case when Order_Status='Cancelled' then 1 end) as [Cancelled Orders],
	   count(case when Order_Status='Returned' then 1 end) as [Returned Orders],
	   count(case when Order_Status='Delivered' then 1 end) as [Delivered Orders]
from sales

--5. Which top 5 states received the most orders?
select top 5 State ,count(Order_ID)[Orders] from sales
group by State
order by Orders desc

--6. Which top 5 categories sell the most (by quantity)?
select  top 5 p.Category,count(s.Order_ID)[Quantity]
from products p
left join sales s
on p.Product_ID=s.Product_ID
group by p.Category
order by Quantity desc

--7. Which payment mode is used the most (UPI, COD, Card, etc.)?
select top 1  Payment_Mode,count(*)[Frequency]
from sales
group by Payment_Mode
order by Frequency desc

--8. How many Male and Female customers are there?
select Gender,count(*)[Frequency]
from Customers 
group by Gender
