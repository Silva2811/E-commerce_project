# use e_commerce to use the schema e_commerce
use e_commerce ; 

rename table customer to customers ; 
rename table product to products ; 
rename table `order` to orders ; 

# describing the table 
describe customers ;
describe products ;
describe orders ; 
describe orderdetails ; 

# there are some unwanted characters in the 1st column of each table so  using alter and rename to change teh names of the columsn 

alter table products
rename column `ï»¿product_id` to product_id ; 
alter table orders
rename column orderid to order_id ; 
alter table orderdetails
rename column `ï»¿order_id` to order_id ; 
alter table customers
rename column customerid to customer_id ; 

-- Q1. Problem Statement:
-- Identify the top 3 cities with the highest number of customers.
-- Expected Outcome:
-- Display the top 3 cities ranked by customer count to identify key markets for targeted marketing and logistics optimization.
SELECT 
    location, 
    COUNT(*) AS number_of_customers
FROM 
    customers
GROUP BY 
    location
ORDER BY 
    number_of_customers DESC
LIMIT 3;
-- Q1 Insight:
-- Top 3 markets (Delhi,Chennai,Jaipur) account for 16,15 and 11 customersrespectively.
-- Action: Prioritize regional marketing budgets, faster delivery hubs, and localized promotions in these top 3 cities

-- Q2. Problem Statement:
-- Determine the number of customers based on the total number of orders they have placed.
-- Expected Outcome:
-- Display the number of orders and the corresponding customer count, sorted by order frequency in ascending order.
WITH customer_orders AS (
    SELECT 
        Customer_ID, 
        COUNT(*) AS NumberOfOrders
    FROM Orders
    GROUP BY 
        Customer_ID
)
SELECT 
    NumberOfOrders,
    COUNT(Customer_ID) AS CustomerCount
FROM customer_orders
GROUP BY 
    NumberOfOrders
ORDER BY 
    NumberOfOrders ASC;
-- Q2 Insight:
-- Out of 84 active customers, 52 (~62%) placed only 1 or 2 orders (26 each),
-- 18 (~21%) placed 3 orders, and just 12 (~17%) placed 4 or more orders (with only 2 customers reaching 6–8 orders).
-- Action: Introduce targeted post-purchase follow-ups and loyalty incentives after the 1st and 2nd orders
-- to convert occasional buyers into repeat customers, while rewarding the top 14 high-frequency buyers.

-- Q3. Problem Statement:
-- Identify products with an average purchase quantity of 2 units per order and high total revenue.
-- Expected Outcome:
-- Display product-wise average purchase quantity and total revenue, sorted by total revenue in descending order to identify premium product trends.
SELECT 
    Product_Id,
    AVG(Quantity) AS AvgQuantity,
    SUM(Quantity * price_per_unit) AS TotalRevenue
FROM OrderDetails
GROUP BY 
    Product_Id
HAVING 
    AVG(Quantity) = 2
ORDER BY 
    TotalRevenue DESC;
-- Q3 Insight:
-- Only 2 products average exactly 2 units per order: Product_Id 1 (1,620,000 total revenue)
-- and Product_Id 8 (390,000 total revenue). Product_Id 1 generates over 4x the revenue of Product_Id 8
-- (~81% vs ~19% of their combined 2,010,000 total), making it a high-value premium driver.
-- Action: Introduce "Buy 2 & Save" or twin-pack bundles on Product_Id 1 to protect basket size,
-- and review pricing or cross-sell opportunities for Product_Id 8 to lift its revenue contribution.

-- Q4. Problem Statement:
-- Calculate the number of unique customers purchasing from each product category.
-- Expected Outcome:
-- Display each product category with its distinct customer count, sorted in descending order to identify categories with wider customer reach.
SELECT 
    p.category,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM Products p
JOIN OrderDetails od 
    ON p.product_id = od.product_id
JOIN Orders o 
    ON od.order_id = o.order_id
GROUP BY 
    p.category
ORDER BY 
    unique_customers DESC;
-- Q4 Insight:
-- Electronics leads category reach with 79 unique customers (~94% of the 84 active buyers),
-- followed by Wearable Tech (61, ~73%) and Photography (45, ~54%).
-- Action: Use Electronics as the primary acquisition funnel and cross-sell Wearable Tech and
-- Photography accessories at checkout or via post-purchase recommendations to expand multi-category adoption.


-- Q5. Problem Statement:
-- Analyze the month-on-month percentage change in total sales to identify monthly revenue growth trends.
-- Expected Outcome:
-- Display monthly sales in YYYY-MM format, total sales, and percentage change from the previous month, rounded to 2 decimal places.

WITH months AS (
 SELECT DATE_FORMAT(order_date,'%Y-%m') AS Month, 
SUM(total_amount) AS TotalSales 
FROM Orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')),
previous_months AS (
    SELECT Month, 
    TotalSales,
    LAG(TotalSales) OVER (ORDER BY Month) AS previous_month_sales
    FROM months
)
SELECT Month, TotalSales,
ROUND(((TotalSales - previous_month_sales)/previous_month_sales)*100,2) AS PercentChange
FROM previous_months ;

-- Q5 Insight:
-- Revenue shows high MoM volatility with a clear peak-and-trough cycle. Peak months occurred in
-- 2023-09 (2,927,000), 2023-12 (2,774,000), and 2023-07 (2,568,000), driven by sharp surges in
-- Jul (+146.92%) and Dec (+141.01%). Conversely, contractions followed immediately after peaks—
-- notably Oct (-48.86%) and Jan (-43.94%), with Feb 2024 dropping -74.53% to 396,000 (likely
-- reflecting incomplete month data or a post-holiday demand cliff).
-- Recommendation: Audit the specific campaigns, pricing, or inventory drivers behind the Jul/Sep/Dec
-- spikes to build a repeatable playbook, and deploy targeted retention/bundling offers ahead of
-- historically soft months (Jun, Oct, Nov, Jan) to smooth revenue predictability and cash flow.


-- Q6. Problem Statement:
-- Analyze the month-on-month changes in average order value to identify trends in customer spending.
-- Expected Outcome:
-- Display the month (YYYY-MM), average order value, and change from the previous month, with both numerical columns rounded 
-- to 2 decimal places and results sorted by ChangeInValue in descending order.

WITH MonthlyAvg AS (
    SELECT
        DATE_FORMAT(STR_TO_DATE(order_date, '%Y-%m-%d'), '%Y-%m') AS Month,
        ROUND(AVG(total_amount), 2) AS AvgOrderValue
    FROM Orders
    GROUP BY DATE_FORMAT(STR_TO_DATE(order_date, '%Y-%m-%d'), '%Y-%m')
),
PreviousMonth AS (
    SELECT
        Month,
        AvgOrderValue,
        LAG(AvgOrderValue) OVER (ORDER BY Month) AS PreviousAvg
    FROM MonthlyAvg
)
SELECT
    Month,
    AvgOrderValue,
    ROUND(AvgOrderValue - PreviousAvg, 2) AS ChangeInValue
FROM PreviousMonth
ORDER BY ChangeInValue DESC;
-- Q6 Insight:
-- Average Order Value (AOV) saw its biggest jump in December 2023 (132,095.24, up +36,178.57 MoM),
-- followed by April (+20,450.55) and June (+16,111.11). The steepest drops were in
-- October 2023 (-38,791.66) and February 2024 (-85,583.33, down to 44,000.00—likely partial month data).
-- Action: Look at what drove larger baskets in peak months (like December and January) and use
-- simple bundling or free-shipping thresholds to keep AOV steady during slower months.


-- Q7. Problem Statement:
-- Identify the top 5 products with the highest sales frequency to determine fast-moving products.
-- Expected Outcome:
-- Display the top 5 products ranked by SalesFrequency in descending order to identify high-demand products requiring frequent restocking.
SELECT 
    product_id, 
    COUNT(*) AS SalesFrequency
FROM 
    orderdetails
GROUP BY 
    product_id
ORDER BY 
    SalesFrequency DESC
LIMIT 5;
-- Q7 Insight:
-- Product 7 is the fastest-moving SKU with 78 order line appearances, followed closely by
-- Products 3 and 4 (68 each), Product 2 (67), and Product 8 (65).
-- Action: Maintain higher safety stock and automated reorder alerts for these top 5 SKUs
-- to avoid stockouts, especially Product 7, which leads demand by 10+ orders over the rest.

-- Q8. Problem Statement:
-- Identify products purchased by fewer than 40% of the total customer base.
-- Expected Outcome:
-- Display product names along with the count of distinct customers who purchased each product, including only products purchased by less than 40% of all customers.
SELECT 
    p.product_id AS Product_id,
    p.name AS Name,
    COUNT(DISTINCT o.customer_id) AS UniqueCustomerCount
FROM 
    Products p
JOIN 
    OrderDetails od ON p.product_id = od.product_id
JOIN 
    Orders o ON od.order_id = o.order_id
GROUP BY 
    p.product_id, 
    p.name
HAVING 
    COUNT(DISTINCT o.customer_id) < 0.40 * (SELECT COUNT(DISTINCT customer_id) FROM Customers);
-- Q8 Insight:
-- Only 2 products fall below the 40% customer reach threshold: Smartphone 6" (Product_id 1, 36 unique customers)
-- and Wireless Earbuds (Product_id 8, 38 unique customers).
-- Interestingly, both are strong revenue/frequency performers (seen in Q3 and Q7), meaning a smaller
-- group of customers buys them repeatedly or in multi-unit orders.
-- Action: Run targeted cross-sell campaigns (e.g., bundling Wireless Earbuds with other Electronics
-- purchases) and spotlight Smartphone 6" to new buyers to widen their customer reach.


-- Q9. Problem Statement:
-- Analyze monthly customer acquisition by identifying customers who made their first purchase in each month.
-- Expected Outcome:
-- Display each month along with the count of customers making their first purchase during that month, ordered chronologically in ascending order.
SELECT 
    DATE_FORMAT(first_order_date, '%Y-%m') AS FirstPurchaseMonth,
    COUNT(customer_id) AS TotalNewCustomers
FROM (
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date
    FROM 
        Orders
    GROUP BY 
        customer_id
) AS first_purchases
GROUP BY 
    FirstPurchaseMonth
ORDER BY 
    FirstPurchaseMonth ASC;
-- Q9 Insight:
-- New customer acquisition peaked in April 2023 (18 new buyers), with steady inflows
-- from March to August 2023 (averaging ~11 new customers/month).
-- From September 2023 onward, acquisition slowed sharply, dropping to just 1–5 new buyers
-- per month (with a brief bump to 4 in December 2023 and lows of 1 in Nov 2023 and Feb 2024).
-- Action: Review what drove strong acquisition in Apr–Jul 2023 and refresh top-of-funnel
-- marketing campaigns to reverse the late-year slowdown in new buyers.

    
-- Q10. Problem Statement:
-- Identify the top 3 months with the highest total sales revenue.
-- Expected Outcome:
-- Display the month in YYYY-MM format along with total sales, ranked in descending order of sales, limited to the top 3 months.
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS Month,
    SUM(total_amount) AS TotalSales
FROM 
    Orders
GROUP BY 
    Month
ORDER BY 
    TotalSales DESC
LIMIT 3;
-- Q10 Insight:
-- The top 3 revenue months are September 2023 (2,927,000), December 2023 (2,774,000),
-- and July 2023 (2,568,000), bringing in a combined 8,269,000 in sales.
-- Action: Pre-stock inventory and scale marketing budgets 4–6 weeks ahead of these peak
-- months, and run smaller promotional pushes during slower months to balance out annual sales.


/*PROJECT: E-COMMERCE ANALYTICS — CUSTOMER, PRODUCT, SALES & INVENTORY ANALYSIS USING SQL

Objective:
To drive strategic decision-making across marketing, sales, and supply chain operations for an e-commerce business by 
using MySQL to standardize relational schemas across four core tables (customer, product, orders, and orderdetails), 
evaluate geographic customer distribution, track month-on-month revenue and average order value (AOV) trends, measure customer acquisition, 
and identify fast-moving versus under-penetrated products.
Key Areas Covered:
Schema Standardization & Data Cleaning: Renamed raw tables (customer_profiles, e_commerce_table, product_inventory, order_details) into 
clean relational entities, inspected table structures (DESCRIBE), stripped corrupted UTF-8 BOM artifacts from primary/foreign key headers 
(ï»¿order_id, ï»¿customer_id), and standardized key names (orderid, customerid, productid) using ALTER TABLE ... RENAME COLUMN.
Geographic & Order Frequency Profiling: Identified the top 3 cities by customer concentration for targeted marketing and logistics optimization, 
and segmented the customer base by order frequency (NumberOfOrders) to measure repeat purchase behavior.
Product Performance & Inventory Velocity: Ranked top-performing products with an average purchase
 quantity of 2 units per order (HAVING AVG(QuantityPurchased) = 2) by total revenue, identified the top 5 fast-moving SKUs by sales frequency 
 (COUNT(*)), and flagged niche/low-penetration products purchased by fewer than 40% of the total customer base.
Category Reach & Customer Penetration: Joined product, order line-item, and transaction tables to calculate distinct customer
 counts (COUNT(DISTINCT customer_id)) per product category to assess cross-category customer reach.
Time-Series Revenue, AOV & Acquisition Trends: Tracked month-on-month (%Y-%m) percentage growth in total sales and dollar 
change in Average Order Value (AOV) using window functions (LAG()), identified the top 3 peak revenue months, and measured monthly new customer 
acquisition using each buyer's earliest order date (MIN(order_date)).

SQL Concepts Applied:
DDL & Schema Management: USE, RENAME TABLE, DESCRIBE, and ALTER TABLE ... RENAME COLUMN to clean UTF-8 BOM artifacts and unify join keys.
Multi-Table Joins: INNER JOIN across product, orderdetails, and orders to connect line-item product purchases with customer IDs and order records.
Aggregate & Math Functions: SUM(), COUNT(), COUNT(DISTINCT ...), AVG(), MIN(), and ROUND() to compute total revenue, AOV, sales frequency, and percentage shifts.
Date Formatting & Parsing: STR_TO_DATE() and DATE_FORMAT(..., '%Y-%m') to standardize date strings and aggregate metrics at a monthly grain.
CTEs, Subqueries & Window Functions: Common Table Expressions (WITH) paired with LAG() OVER (ORDER BY Month) for MoM revenue and AOV deltas,
 plus scalar subqueries (< 0.40 * (SELECT COUNT(...))) and derived tables for cohort acquisition.
Grouping & Post-Aggregation Filtering: GROUP BY, HAVING, ORDER BY, and LIMIT.

Business Objective:
To transform raw e-commerce transaction data into actionable intelligence that focuses marketing budgets on the top 3 customer cities, 
prioritizes inventory restocking for the top 5 high-velocity products, develops promotional strategies for products with <40% customer reach, 
and capitalizes on peak revenue months.*/ 

