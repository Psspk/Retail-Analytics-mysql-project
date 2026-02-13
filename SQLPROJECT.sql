CREATE DATABASE RETAIL;
USE RETAIL;

-- Q1

-- Write a query to identify the number of duplicates in "sales_transaction" table. Also, 
-- create a separate table containing the unique values and remove the the original table 
-- from the databases and replace the name of the new table with the original name.

SELECT TransactionID,COUNT(*) AS DUPLICATES FROM sales_transaction group by TransactionID having DUPLICATES>1;
CREATE table SALES SELECT DISTINCT * FROM sales_transaction;
DROP table sales_transaction;
alter TABLE SALES RENAME TO SALES_TRANSACTION;

-- INSIGHT: Identify duplicates in sales_transaction, create a new table with unique values, remove the original table, and rename the new table.

-- Q2

-- Write a query to identify the discrepancies in the price of the same product in 
-- "sales_transaction" and "product_inventory" tables. Also, update those discrepancies to 
-- match the price in both the tables.

select S.PRODUCTID,S.PRICE,P.PRICE FROM sales_transaction S
INNER JOIN product_inventory P ON 
S.ProductID=P.ProductID
WHERE S.PRICE!=P.PRICE;

update sales_transaction 
SET PRICE = ( SELECT P.PRICE FROM product_inventory P 
WHERE P.ProductID=sales_transaction.ProductID)
WHERE PRICE != (SELECT P.PRICE FROM product_inventory P
WHERE P.ProductID=sales_transaction.PRODUCTID);

-- INSIGHT:Find price differences between sales_transaction and product_inventory for the same products,
-- and update sales_transaction to match product_inventory.

-- Q3

-- Write a SQL query to identify the null values in the dataset and replace those by 
-- “Unknown”

UPDATE customer_profiles
SET age = IF(age IS NULL, 'Unknown', age),
  gender = IF(gender IS NULL OR gender = '', 'Unknown', gender),
  location = IF(location IS NULL OR location = '', 'Unknown', location),
  joindate = IF(joindate IS NULL OR joindate = '', 'Unknown', joindate);

-- INSIGHT:Replace null or empty values in customer_profiles with "Unknown".

-- Q4

-- Write a SQL query to clean the DATE column in the dataset.

update sales_transaction set transactiondate = str_to_date(transactiondate,'%d-%m-%y');
alter table sales_transaction modify TransactionDate date;

update customer_profiles set joindate = str_to_date(joindate,'%d-%m-%y');
alter table customer_profiles modify joindate date;

 -- INSIGHT: Convert date strings to proper date format in sales_transaction and customer_profiles.
  
-- Q5

-- Write a SQL query to summarize the total sales and quantities sold per product by the company

SELECT ProductID,sum(QUANTITYPURCHASED*PRICE) AS TOTAL_SALES, SUM(QUANTITYPURCHASED) AS QUANTITY FROM 
sales_transaction GROUP BY ProductID
order by total_sales desc, quantity desc;

-- INSIGHT:Calculate total sales and quantity sold per product.

-- Q6 

-- Write a SQL query to count the number of transactions per customer to understand purchase frequency

SELECT CUSTOMERID, COUNT(TransactionID) AS CNTOFTRANSACTION FROM sales_transaction
group by CustomerID
order by cntoftransaction desc;

-- INSIGHT:Count transactions per customer.

-- Q7

-- Write a SQL query to evaluate the performance of the product categories based on the 
-- total sales which help us understand the product categories which needs to be promoted in the marketing campaigns.

SELECT P.CATEGORY, SUM(S.QUANTITYPURCHASED*S.PRICE) AS TOTAL_SALES FROM sales_transaction s
JOIN product_inventory P 
ON S.PRODUCTID=P.ProductID
group by P.Category
order by total_sales desc;

-- INSIGHT:Evaluate total sales by product category.

-- Q8

-- Write a SQL query to find the top 10 products with the highest total sales revenue from 
-- the sales transactions. This will help the company to identify the High sales products 
-- which needs to be focused to increase the revenue of the company.

SELECT PRODUCTID, SUM(QUANTITYPURCHASED*PRICE) AS TOTAL_SALES FROM sales_transaction
group by ProductID 
order by TOTAL_SALES DESC
LIMIT 10;

-- INSIGHT:Find products with highest total sales revenue.

-- Q9

-- Write a SQL query to find the ten products with the least amount of units sold from the 
-- sales transactions, provided that at least one unit was sold for those products.

SELECT PRODUCTID, SUM(QUANTITYPURCHASED) AS UNIT_SOLD FROM 
sales_transaction group by ProductID
having unit_sold>0
order by UNIT_SOLD ASC
LIMIT 10;

-- INSIGHT: Identify products with least units sold (but at least 1 sold).

-- Q10

-- Write a SQL query to identify the sales trend to understand the revenue pattern of the company

SELECT YEAR(TRANSACTIONDATE) AS YEAR_TRAN,
 month(TRANSACTIONDATE) AS MONTH_TRAN, SUM(QUANTITYPURCHASED*PRICE) AS TOTAL_SALES 
FROM sales_transaction
group by YEAR_TRAN,MONTH_TRAN
order by YEAR_TRAN,MONTH_TRAN;

-- INSIGHT:Analyze revenue pattern by year and month

-- Q11

-- Write a SQL query to understand the month on month growth rate of sales of the 
-- company which will help understand the growth trend of the company.

WITH CTE AS (
SELECT YEAR(TRANSACTIONDATE) AS YEAR_TRAN,
 month(TRANSACTIONDATE) AS MONTH_TRAN, SUM(QUANTITYPURCHASED*PRICE) AS TOTAL_SALES 
FROM sales_transaction
group by YEAR_TRAN,MONTH_TRAN
order by YEAR_TRAN,MONTH_TRAN)
select YEAR_TRAN,MONTH_TRAN,TOTAL_SALES,LAG(TOTAL_SALES) OVER (ORDER BY YEAR_TRAN,MONTH_TRAN) as previous_sales,
(TOTAL_SALES - LAG(TOTAL_SALES) OVER (ORDER BY YEAR_TRAN,MONTH_TRAN))/LAG(TOTAL_SALES) OVER (ORDER BY YEAR_TRAN,MONTH_TRAN)*100
AS M_O_M FROM CTE;

-- INSIGHT:Calculate sales growth rate month over month.

-- Q12

-- Write a SQL query that describes the number of transaction along with the total amount 
-- spent by each customer which are on the higher side and will help us understand the 
-- customers who are the high frequency purchase customers in the company

select CUSTOMERID, COUNT(TransactionID) AS TRANSACTIONS, SUM(QUANTITYPURCHASED*PRICE) AS TOTAL_SPEND
FROM sales_transaction group by CUSTOMERID
ORDER BY TRANSACTIONS DESC,TOTAL_SPEND DESC;

-- INSIGHT:Identify customers with high transaction count and spend.

-- Q13

-- Write a SQL query that describes the number of transaction along with the total amount 
-- spent by each customer, which will help us understand the customers who are occasional 
-- customers or have low purchase frequency in the company.

select CUSTOMERID, COUNT(TransactionID) AS TRANSACTIONS, SUM(QUANTITYPURCHASED*PRICE) AS TOTAL_SPEND
FROM sales_transaction group by CUSTOMERID
having TRANSACTIONS<2
ORDER BY TRANSACTIONS ASC,total_spend desc;

-- INSIGHT:Find customers with low purchase frequency.

-- Q14

-- Write a SQL query that describes the total number of purchases made by each customer 
-- against each productID to understand the repeat customers in the company

SELECT CUSTOMERID, PRODUCTID, COUNT(QUANTITYPURCHASED) AS PURCHASES FROM sales_transaction 
group by CUSTOMERID,PRODUCTID
ORDER BY PURCHASES DESC;

-- INSIGHT:Count purchases per customer-product combination.

-- Q15

-- Write a SQL query that describes the duration between the first and the last purchase of 
-- the customer in that particular company to understand the loyalty of the customer

SELECT CUSTOMERID, min(TRANSACTIONDATE) AS FIRST_DATE,
max(TRANSACTIONDATE) AS LAST_DATE,
DATEDIFF(MAX(TRANSACTIONDATE),
MIN(TRANSACTIONDATE)) AS DIFF FROM sales_transaction
group by customerid
order by diff DESC;

-- INSIGHT:Calculate duration between first and last purchase per customer.

-- Q16

-- Write an SQL query that segments customers based on the total quantity of products they 
-- have purchased. Also, count the number of customers in each segment which will help us 
-- target a particular segment for marketing

with quantity as (select sum(QuantityPurchased) as total_quantity,customerid from sales_transaction
 group by customerid
 order by total_quantity desc)
 select case
 when total_quantity>30 THEN 'VERY HIGH'
 WHEN total_quantity>20 THEN 'HIGH'
WHEN total_quantity>10 THEN 'MID'
ELSE 'LOW' END AS SEGMENTS, COUNT(CUSTOMERID) AS CUSTOMERCOUNT
from quantity
group by SEGMENTS
ORDER BY CUSTOMERCOUNT DESC;

-- INSIGHT: Segment customers by total quantity purchased.
