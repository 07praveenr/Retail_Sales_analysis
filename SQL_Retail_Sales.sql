use Sql_Project1
select * from Retail_Sales

select  count(transactions_id) from Retail_Sales
select * from Retail_Sales
where transactions_id is null

select * from Retail_Sales
where sale_date is null

select * from Retail_Sales
where transactions_id is null
or 
sale_date is null
or sale_time is null
or customer_id is null
or gender is null
or category is null
or Quantity is null
or cogs  is null
or total_sale is null

delete from Retail_Sales
where transactions_id is null
or 
sale_date is null
or sale_time is null
or customer_id is null
or gender is null
or category is null
or Quantity is null
or cogs  is null
or total_sale is null



--Data Exploration--
--How many Sales 
select count(*) as Total_Sales from Retail_Sales
-- Total unique Customers
select count(distinct customer_id) as Total_Customers
from Retail_Sales
-- types of unique category 
select distinct category as Category_Types 
from Retail_Sales


-- Data Analysis and Business Key Problems
--Sales Made on date '2022-11-05'
select * from Retail_sales
where sale_date = '2022-11-05'


select * from Retail_Sales 
where category = 'Clothing' 
					and sale_date >= '2022-11-01'
					and sale_date < '2022-12-01'
					and Quantity >= 4


--Total Sales For Each Category 

select category,sum(total_sale) as Total_Sales,count(*) as Total_Orders from 
Retail_Sales
group by category

--average age of customers who buy the items from beauty category
select avg(age) as Avg_customer_age from Retail_Sales
where category = 'Beauty'


--Write a SQL query to find all transactions where the total_sale is greater than 1000
select * from Retail_Sales
where total_sale > 1000

--Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.:
select category,gender,count(transactions_id) as Total_Transactions from
Retail_Sales 
group by category,gender

--Write a SQL query to calculate the average sale for each month. Find out best selling month in each year:
select * from
(select 
year(sale_date) as [Year],
month(sale_date) as [Month],
avg(total_sale) as Avg_Sale, 
rank() over(partition by year(sale_date) order by avg(total_sale) desc) as Rank
from Retail_Sales
group by year(sale_date),month(sale_date)
) as t1
where rank = 1


--Write a SQL query to find the top 5 customers based on the highest total sales **:
select top 5 customer_id,sum(total_sale) as Total_sales 
from Retail_Sales
group by customer_id
order by Total_sales desc

--Write a SQL query to find the number of unique customers who purchased items from each category.:
select category ,count(distinct customer_id) as Unique_customer
from Retail_Sales
group by category


--Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17):
with hourly as (
select  case
			when Datepart(hour ,sale_time) < 12 then 'Morning'
			when Datepart(hour ,sale_time) between 12 and 17 then 'Afternoon'
			else 'Evening' 
			end as Shifts
			from Retail_Sales
		)
		select Shifts ,count(*) as Total_orders
		from hourly
		group by shifts