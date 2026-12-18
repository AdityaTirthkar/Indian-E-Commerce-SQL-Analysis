/*
Important Queries To Analyse Topics Affecting Business Insights
*/

select * from sales
select * from products
select * from Customers;


--1.  What is the month-over-month revenue growth %? (LAG)
with cte1 as (
select DATEFROMPARTS(year(Order_Date),month(Order_Date),1) as Month,
sum(case when Order_Status not in ('Cancelled','Processing','Shipped') then Total_Amount else 0 end) as Revenue 
from sales
group by DATEFROMPARTS(year(Order_Date),month(Order_Date),1)
),cte2 as(
select Month,Revenue,
lag(Revenue) over (order by [Month] ) as [Previous Month Rev]
from cte1
)
select Month,Revenue,
round(((Revenue-[Previous Month Rev])*100.0/nullif([Previous Month Rev],0)),2)as [Revenue Growth %]
from cte2;


--2. Who are the top 3 products in each category? (RANK or ROW_NUMBER)
with cte1 as (
select 
p.Category,p.Product_Name,sum(case when s.Order_Status not in ('Cancelled','Processing','Shipped') then s.Total_Amount else 0 end) [total Revenue]
from products p
join sales s on
p.Product_ID=s.Product_ID
group by p.Category,p.Product_Name
),cte2 as (
select 
Category,Product_Name,[total Revenue],
DENSE_RANK() over (Partition by Category order by [total Revenue] desc) as rnk
from cte1
)
select Category,Product_Name,[total Revenue],rnk
from cte2
where rnk <4;


--3. Who are the top 10 customers, and what percentage of total revenue do they contribute?
with cte1 as (
select c.Customer_Name,
sum(case when s.Order_Status not in ('Cancelled','Processing','Shipped') then s.Total_Amount else 0 end) [total Revenue]
from Customers c
join sales s on
c.Customer_ID=s.Customer_ID
group by c.Customer_Name
), cte2 as (
select 
Customer_Name,[total Revenue],
([total Revenue]*100.0/(select sum(case when Order_Status not in ('Cancelled','Processing','Shipped') then Total_Amount else 0 end) as Total
from sales)) as [Percentage of Total Revenue]
from cte1
)
select top 10
Customer_Name,[total Revenue],[Percentage of Total Revenue]
from cte2
order by [Percentage of Total Revenue] desc


--4. How much revenue are we losing to cancelled and returned orders, and which categories lose the most?
with cte1 as(
select 
p.Category,round(sum(case when s.Order_Status in ('Cancelled','Returned') 
then s.Total_Amount else 0 end),2) as [Revenue Lost]
from products p
left join sales s on
p.Product_ID=s.Product_ID
group by p.Category
)
select Category,[Revenue Lost],
sum([Revenue Lost]) over() [Total Revenue Lost]
from cte1
order by [Revenue Lost] desc

--5. Which products have high stock but very low sales (overstock)? 
 
with cte1 as (
select 
p.Product_ID,p.Product_Name,p.Category,
p.Stock_Quantity,
sum(s.Quantity) as [Total sold]
from products p
left join sales s on
p.Product_ID=s.Product_ID
group by p.Product_ID,p.Product_Name,p.Category,
p.Stock_Quantity
)
select top 10
Product_ID,Product_Name,Category,
Stock_Quantity,[Total sold]
from cte1
where 
Stock_Quantity>(select avg(cast(Stock_Quantity as float))  from cte1)
and [Total sold]< (select avg(cast([Total sold] as float)) from cte1)
order by Stock_Quantity desc

--6. which sell fast but have low stock (stockout risk)?

with cte1 as (
select 
p.Product_ID,p.Product_Name,p.Category,
p.Stock_Quantity,
sum(s.Quantity) as [Total sold]
from products p
left join sales s on
p.Product_ID=s.Product_ID
group by p.Product_ID,p.Product_Name,p.Category,
p.Stock_Quantity
)
select top 10
Product_ID,Product_Name,Category,
Stock_Quantity,[Total sold]
from cte1
where 
Stock_Quantity<(select avg(cast(Stock_Quantity as float))  from cte1)
and [Total sold]> (select avg(cast([Total sold] as float)) from cte1)
order by Stock_Quantity 


/*7.Which customers have not ordered for a long time 
(for example, no order in the last 90 days of the data)?*/

select c.Customer_ID,c.Customer_Name,c.Gender,c.Age,c.Email,max(s.Order_Date) [Last Order]
from Customers c 
left join sales s on
c.Customer_ID=s.Customer_ID
group by  c.Customer_Name,c.Gender,c.Age,c.Email,c.Customer_ID
having max(s.Order_Date)<=DATEADD(DAY,-90,(select max(Order_Date) from sales ))

--8. How many customers placed only 1 order?
with cte1 as (
select Customer_ID,count(*) as frequency
from sales 
group by Customer_ID
having count(*)=1
)
select sum(frequency) as [Customers placed only 1 order]
from cte1;

--9. how many placed repeat orders?
with cte9 as (
select Customer_ID,count(*) as frequency
from sales 
group by Customer_ID
having count(*)>1
)
select count(Customer_ID) as [Customers who placed Repeated order]
from cte9



