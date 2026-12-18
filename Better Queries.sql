/*
Better Queries To Understand the Company Insights
*/


select * from sales
select * from products
select * from Customers

--1. What is the month-wise revenue? Which month had the highest sales?
select MONTH(Order_Date)[Month],sum(Total_Amount)[Revenue]
from sales
group by MONTH(Order_Date)

--2. Which state generated the most revenue, and what percentage of total revenue is that?
select top 1 State , sum(Total_Amount)[Revenue],
round(sum(Total_Amount)*100.0/(select sum(Total_Amount) from sales),2) as [Perecentage of sale from Total Revenue]
from sales
group by State
order by sum(Total_Amount) desc

--3. What is the total revenue and average rating for each category?
select 
p.Category,
sum(s.Total_Amount)[Total Revenue] ,
avg(s.Rating)[Average Rating]
from sales s 
left join products p on
s.Product_ID=p.Product_ID
group by p.Category

--4. Which are the top 10 brands by revenue?
select top 10
p.Brand,round(sum(s.Total_Amount),2)[Total Revenue]
from products p 
join sales s on
p.Product_ID=s.Product_ID
group by p.Brand
order by round(sum(s.Total_Amount),2) desc

--5. What is the average spend by Customer Tier (Silver/Gold/etc.)?
select 
Customer_Tier,
round(avg(Total_Spent),2)[Average Spent]
from Customers
group by Customer_Tier

--6. Which Age_Group spends the most?
select top 1 
Age_Group ,sum(Total_Spent)[Expenditure]
from Customers
group by Age_Group

--7. What is the difference in average order value between orders with a coupon and orders without one?
select 
avg(
case when Coupon_Code not in ('No Coupon') then Total_Amount else 0 end) as [Avg With Coupon],
avg(
case when Coupon_Code in ('No Coupon') then Total_Amount else 0 end) as [Avg With Coupon],
(avg(case when Coupon_Code not in ('No Coupon') then Total_Amount else 0 end)-
  avg(case when Coupon_Code in ('No Coupon') then Total_Amount else 0 end)) as [Difference]
from sales

--8. What is the cancellation rate (%) for each payment mode?
select 
count(case when Order_Status ='Cancelled' then 1 end) as [No of Cancelled Orders],
count(Order_Status)[Total orders],
(
count(case when Order_Status ='Cancelled' then 1 end)*100.0/
count(Order_Status)
) as [Cancellation Rate % ]
from sales

