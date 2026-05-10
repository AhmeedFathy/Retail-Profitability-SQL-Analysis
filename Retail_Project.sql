/*
    Retail Profitability Analysis
    Portfolio SQL Project

    Goal:
    Analyze retail order-line data to understand sales, profit, discounts,
    returns, shipping, geography, and time trends.

    Main business finding:
    Furniture/Tables lose profit mainly because of discount policy,
    not because of returns or shipping mode.

    Tables used:
    - dbo.retail_orders
    - dbo.calendar_table
*/

USE retail_supply_chain;
GO

/* ============================================================
   1. Initial Data Understanding
   ============================================================ */

-- Preview retail order-line data.
-- One row represents one product/order line inside a customer order.
SELECT TOP 10 *
FROM dbo.retail_orders;

-- Preview calendar/date dimension.
SELECT TOP 10 *
FROM dbo.calendar_table;

-- Count total order lines.
SELECT
    COUNT(*) AS total_order_lines
FROM dbo.retail_orders;

-- Count unique customer orders.
SELECT
    COUNT(DISTINCT order_id) AS unique_orders
FROM dbo.retail_orders;


/* ============================================================
   2. Data Quality Checks
   ============================================================ */

-- Check duplicate row IDs.
-- Expected result: no rows returned.
SELECT
    row_id,
    COUNT(*) AS duplicate_count
FROM dbo.retail_orders
GROUP BY row_id
HAVING COUNT(*) > 1;

-- Check missing values in key fields.
-- Expected result: no rows returned.
SELECT *
FROM dbo.retail_orders
WHERE order_id IS NULL
   OR order_date IS NULL
   OR ship_date IS NULL
   OR customer_id IS NULL
   OR product_id IS NULL
   OR sales IS NULL
   OR quantity IS NULL
   OR profit IS NULL
   OR returned IS NULL;

-- Check empty strings in important text fields.
-- Expected result: no rows returned.
SELECT *
FROM dbo.retail_orders
WHERE order_id = ''
   OR ship_mode = ''
   OR customer_id = ''
   OR customer_name = ''
   OR segment = ''
   OR country = ''
   OR city = ''
   OR state = ''
   OR region = ''
   OR retail_sales_people = ''
   OR product_id = ''
   OR category = ''
   OR sub_category = ''
   OR product_name = ''
   OR returned = '';

-- Check impossible numeric values.
-- Expected result: no rows returned.
SELECT
    row_id,
    order_id,
    sales,
    quantity,
    discount,
    profit
FROM dbo.retail_orders
WHERE sales <= 0
   OR quantity <= 0
   OR discount < 0
   OR discount > 1;


/* ============================================================
   3. Overall Business KPIs
   ============================================================ */

-- Overall business performance.
SELECT
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity,
    AVG(discount) * 100 AS average_discount_percent,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders
FROM dbo.retail_orders;

-- Insight:
-- The business is profitable overall, but average discount should be monitored
-- because discounts can reduce margin even when sales are growing.


/* ============================================================
   4. Product Category Analysis
   ============================================================ */

-- Sales, profit, and margin by category.
SELECT
    category,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY category
ORDER BY total_sales DESC;

-- Sales, profit, and margin by sub-category.
SELECT
    sub_category,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY sub_category
ORDER BY total_sales DESC;

-- Insight:
-- Technology is the strongest category by sales and profit.
-- Office Supplies has the highest quantity sold and keeps a strong margin.
-- Furniture has high sales but weak profit margin.
-- Tables and Bookcases are loss-making sub-categories.


/* ============================================================
   5. Customer Segment Analysis
   ============================================================ */

-- Sales, profit, and margin by customer segment.
SELECT
    segment,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY segment
ORDER BY total_sales DESC;

-- Insight:
-- Consumer is the largest segment by sales and profit.
-- Home Office has the highest profit margin despite lower sales volume.


/* ============================================================
   6. Geography Analysis
   ============================================================ */

-- Top cities by sales.
SELECT TOP 10
    city,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY city
ORDER BY total_sales DESC;

-- Worst cities by profit.
SELECT TOP 10
    city,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY city
ORDER BY total_profit ASC;

-- Sales and profit by state.
SELECT
    state,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY state
ORDER BY total_sales DESC;

-- Sales and profit by region.
SELECT
    region,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY region
ORDER BY total_sales DESC;

-- Insight:
-- Geography should be evaluated by both sales and profit.
-- Some cities generate meaningful sales but still lose money.


/* ============================================================
   7. Time Analysis
   ============================================================ */

-- Validate join between orders and calendar table.
SELECT TOP 10
    ro.order_id,
    ro.order_date,
    ct.[date],
    ct.[year],
    ct.[month],
    ct.[quarter]
FROM dbo.retail_orders AS ro
INNER JOIN dbo.calendar_table AS ct
    ON ro.order_date = ct.[date]
ORDER BY ro.order_date;

-- Yearly sales, profit, quantity, and margin.
SELECT
    ct.[year],
    SUM(ro.quantity) AS total_quantity,
    SUM(ro.sales) AS total_sales,
    SUM(ro.profit) AS total_profit,
    SUM(ro.profit) / NULLIF(SUM(ro.sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders AS ro
INNER JOIN dbo.calendar_table AS ct
    ON ro.order_date = ct.[date]
GROUP BY ct.[year]
ORDER BY ct.[year];

-- Monthly sales and profit trend.
SELECT
    ct.[year],
    ct.[month],
    SUM(ro.quantity) AS total_quantity,
    SUM(ro.sales) AS total_sales,
    SUM(ro.profit) AS total_profit,
    SUM(ro.profit) / NULLIF(SUM(ro.sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders AS ro
INNER JOIN dbo.calendar_table AS ct
    ON ro.order_date = ct.[date]
GROUP BY ct.[year], ct.[month]
ORDER BY ct.[year], ct.[month];

-- Quarterly sales and profit trend.
SELECT
    ct.[year],
    ct.[quarter],
    SUM(ro.quantity) AS total_quantity,
    SUM(ro.sales) AS total_sales,
    SUM(ro.profit) AS total_profit,
    SUM(ro.profit) / NULLIF(SUM(ro.sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders AS ro
INNER JOIN dbo.calendar_table AS ct
    ON ro.order_date = ct.[date]
GROUP BY ct.[year], ct.[quarter]
ORDER BY ct.[year], ct.[quarter];

-- Insight:
-- Sales and profit increased over the four-year period.
-- 2017 had the highest sales and profit, but margin should still be monitored.


/* ============================================================
   8. Discount Analysis
   ============================================================ */

-- Profitability by discount level for Tables.
SELECT
    discount,
    sub_category,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
WHERE sub_category = 'Tables'
GROUP BY discount, sub_category
ORDER BY discount;

-- Profitability by discount level for Technology.
SELECT
    discount,
    category,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
WHERE category = 'Technology'
GROUP BY discount, category
ORDER BY discount;

-- Insight:
-- Tables are profitable at 0% discount.
-- Tables become close to break-even around 20% discount and strongly loss-making
-- at higher discount levels.
-- Technology can tolerate discounts better than Tables, but margin still declines
-- when discount levels increase.


/* ============================================================
   9. Returns Analysis
   ============================================================ */

-- Overall return impact.
SELECT
    returned,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY returned
ORDER BY returned;

-- Return impact by sub-category.
SELECT
    sub_category,
    returned,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY sub_category, returned
ORDER BY total_profit ASC;

-- Return impact for Tables only.
SELECT
    sub_category,
    returned,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
WHERE sub_category = 'Tables'
GROUP BY sub_category, returned
ORDER BY returned;

-- Insight:
-- Returned orders are still profitable overall.
-- Tables have negative profit in both returned and non-returned orders.
-- Returns do not explain the main Furniture/Tables profitability problem.


/* ============================================================
   10. Shipping Analysis
   ============================================================ */

-- Shipping mode performance.
SELECT
    ship_mode,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
GROUP BY ship_mode
ORDER BY total_sales DESC;

-- Delivery duration data-quality check.
-- Do not use this as a final KPI until ship_date parsing is fixed.
SELECT TOP 50
    order_id,
    order_date,
    ship_date,
    ship_mode,
    DATEDIFF(day, order_date, ship_date) AS delivery_days
FROM dbo.retail_orders
ORDER BY delivery_days DESC;

-- Insight:
-- Standard Class is the dominant shipping mode by sales, profit, and order volume.
-- Profit margins are relatively close across shipping modes.
-- Delivery duration should not be used yet because ship_date appears incorrectly parsed.


/* ============================================================
   11. Root Cause Check: Tables by Region and Discount
   ============================================================ */

-- Investigate whether Tables losses are linked to geography and discount level.
SELECT
    sub_category,
    region,
    discount,
    COUNT(*) AS order_lines,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(profit) / NULLIF(SUM(sales), 0) * 100 AS profit_margin_percent
FROM dbo.retail_orders
WHERE sub_category = 'Tables'
GROUP BY sub_category, region, discount
ORDER BY region, discount;

-- Final conclusion:
-- The business is profitable overall, but profitability is uneven.
-- Furniture/Tables losses are mainly connected to discount policy.
-- Returns and shipping mode do not explain the core profit problem.
-- Recommended action: review discount thresholds for Tables and monitor
-- profit margin by product, region, and discount level.
