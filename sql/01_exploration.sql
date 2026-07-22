-- =============================================================================
-- GoExplore – Exploratory Queries
-- WBS Data Science Program | Project: CEO Dashboard
-- =============================================================================
-- Initial exploration of the dataset, before building the KPI calculations.
-- Goal: understand what's in the tables and whether the joins work.
--
-- Daily_sales already contains all calculated fields from Google Sheets:
-- Country, Revenue, Gross_Margin, Product_Line, Store_Group, Order_ID, Month
-- No JOINs needed for KPI 1–3.
-- =============================================================================


-- How many retailers are there per country?
SELECT
    Country,
    COUNT(Retailer_Code) AS retailer_count
FROM `g-dai-8-goexplore-500509.GoExplore.v_Retailers`
GROUP BY Country
ORDER BY retailer_count DESC;


-- How much revenue was made per country?
SELECT
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Country
ORDER BY total_revenue DESC;


-- How much revenue was made per product line?
SELECT
    Product_Line,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line
ORDER BY total_revenue DESC;


-- What's the gross margin per product line?
SELECT
    Product_Line,
    ROUND(SUM(Gross_Margin), 2) AS total_gross_margin
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line
ORDER BY total_gross_margin DESC;


-- How many orders came in through which channel?
SELECT
    Order_Method,
    COUNT(Order_method_code) AS order_count
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Order_Method
ORDER BY order_count DESC;


-- How much revenue was made per store group?
SELECT
    Store_Group,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Store_Group
ORDER BY total_revenue DESC;


-- How much revenue was made per month?
SELECT
    Month,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month
ORDER BY Month;


-- =============================================================================
-- VIEWS – for Connected Sheets in Google Sheets
-- A view saves a query under a name so that Looker Studio
-- or Google Sheets (Connected Sheets) can access it directly.
-- =============================================================================

-- View: Revenue per country and month
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_revenue_p_country` AS
SELECT
    Month,
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month, Country;


-- View: Gross margin per product line
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_gross_margin_p_productline` AS
SELECT
    Product_Line,
    ROUND(SUM(Revenue), 2)      AS total_revenue,
    ROUND(SUM(Gross_Margin), 2) AS total_gross_margin
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line;


-- View: Revenue per store group
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_revenue_p_store_group` AS
SELECT
    Store_Group,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Store_Group IS NOT NULL
GROUP BY Store_Group;


-- View: Retailer count and revenue per country
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_retailer_p_country` AS
SELECT
    r.Country,
    COUNT(DISTINCT r.Retailer_Code)        AS retailer_count,
    ROUND(SUM(ds.Revenue), 2)              AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.v_Retailers` AS r
LEFT JOIN `g-dai-8-goexplore-500509.GoExplore.Daily_sales` AS ds
    ON r.Retailer_Code = ds.Retailer_Code
GROUP BY r.Country;
