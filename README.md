# E-commerce_project
# E-Commerce Analytics — Customer, Product & Sales Analysis (MySQL)

## Project Overview
This project analyzes transactional e-commerce data in MySQL to support marketing, sales, and inventory decisions. It covers data cleaning and schema standardization, geographic customer distribution, order frequency, product and category performance, month-on-month revenue and AOV trends, and customer acquisition.

## Dataset & Schema
Four relational tables inside the e_commerce schema:
* **customers** — Customer records and city locations (customer_id, location)
* **products** — Product catalog and categories (product_id, name, category)
* **orders** — Order-level dates, customer IDs, and totals (order_id, customer_id, order_date, total_amount)
* **orderdetails** — Line-item quantities and pricing (order_id, product_id, quantity, price_per_unit)

## Data Cleaning & Standardization
* Renamed raw tables (customer → customers, product → products, `` `order` `` → `orders`) for clean, consistent naming.
* Inspected table structures using DESCRIBE.
* Stripped corrupted UTF-8 BOM artifacts (ï»¿product_id, ï»¿order_id) and standardized key column names (orderid → order_id, customerid → customer_id) using ALTER TABLE ... RENAME COLUMN.

## SQL Concepts & Tools Used
* **Database:** MySQL (MySQL Workbench)
* **DDL & Cleaning:** USE, RENAME TABLE, DESCRIBE, ALTER TABLE ... RENAME COLUMN
* **Joins & Aggregations:** INNER JOIN, SUM(), COUNT(), COUNT(DISTINCT), AVG(), MIN(), ROUND()
* **Date Handling:** STR_TO_DATE(), DATE_FORMAT(..., '%Y-%m')
* **Advanced Querying:** CTEs (WITH), Window Functions (LAG()), Subqueries, GROUP BY, HAVING, ORDER BY, LIMIT

## Key Insights & Recommendations

* **Top Customer Cities (Q1):** The top 3 markets are **Delhi (16 customers)**, **Chennai (15 customers)**, and **Jaipur (11 customers)** — accounting for **42 customers combined** (~50% of the 84 active customers). *Action:* Prioritize regional marketing budgets, faster delivery hubs, and localized promotions in these top 3 cities.

* **Order Frequency (Q2):** Out of 84 active customers, **62% (52 customers)** placed only 1–2 orders, **21% (18)** placed 3 orders, and only **17% (14)** placed 4+ orders (peaking at 8 orders). *Action:* Launch post-purchase follow-ups and loyalty incentives after Order #1 and #2 to boost repeat buying.

* **High-Value Multi-Unit Products (Q3):** Only two products average 2 units per order—**Product_ID 1** (1,620,000 revenue) and **Product_ID 8** (390,000 revenue), with Product_ID 1 generating over **4x** the revenue. *Action:* Offer twin-pack bundles on Product_ID 1 to protect basket size and pair Product_ID 8 with higher-margin items.

* **Category Reach (Q4):** **Electronics** leads with **79 unique customers** (~94% of active buyers), followed by **Wearable Tech (61)** and **Photography (45)**. *Action:* Use Electronics traffic to cross-sell Wearable Tech and Photography items.

* **MoM Revenue Trends (Q5):** Monthly revenue peaked in **Sep 2023 (2,927,000)**, **Dec 2023 (2,774,000)**, and **Jul 2023 (2,568,000)**, with sharp MoM jumps in **Jul (+146.92%)** and **Dec (+141.01%)**. Steepest declines occurred in **Oct 2023 (-48.86%)**, **Jan 2024 (-43.94%)**, and **Feb 2024 (-74.53%, down to 396,000 — potentially due to partial-month data or a post-holiday slowdown)**. *Action:* Review what drove peak months and run targeted offers in softer months to smooth revenue.

* **Average Order Value (Q6):** AOV peaked in **Dec 2023 (132,095.24, +36,178.57 MoM)** and stayed strong in **Jan 2024 (129,583.33)**, while dropping most sharply in **Oct 2023 (-38,791.66)** and **Feb 2024 (-85,583.33, potentially due to incomplete-month data)**. *Action:* Use product bundles and minimum-order incentives to keep basket size steady during slower months.

* **Top Fast-Moving Products (Q7):** **Product 7** leads sales frequency with **78 orders**, followed by **Products 3 and 4 (68 each)**, **Product 2 (67)**, and **Product 8 (65)**. *Action:* Maintain higher safety stock and automated reorder alerts for these top 5 SKUs.

* **Low-Reach Products (Below 50% Customer Reach) (Q8):** **Smartphone 6" (Product 1 — 36 customers, 42.86% reach)** and **Wireless Earbuds (Product 8 — 38 customers, 45.24% reach)** have relatively lower customer reach despite their strong revenue and order frequency. *Action:* Bundle Wireless Earbuds with top-selling Electronics items and promote Smartphone 6" to customers who have not purchased it.

* **New Customer Acquisition (Q9):** Monthly new buyers peaked in **Apr 2023 (18)** and stayed steady through **Aug 2023**, before slowing to **1–5 new buyers/month** from Sep 2023 onward (with a brief lift to 4 in Dec 2023). *Action:* Refresh top-of-funnel marketing campaigns using learnings from Apr–Jul 2023.

* **Peak Revenue Months (Q10):** **Sep 2023 (2,927,000)**, **Dec 2023 (2,774,000)**, and **Jul 2023 (2,568,000)** generated a combined **8,269,000** in sales. *Action:* Pre-stock inventory and scale ad spend 4–6 weeks ahead of these peak months.

## Repository Files
* `e commerce case study.sql` — Complete MySQL script with schema cleanup, queries Q1–Q10, and inline business insights.
* `README.md` — Project documentation, methodology, and key findings.
