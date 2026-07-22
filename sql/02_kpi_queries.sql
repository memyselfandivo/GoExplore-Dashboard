-- =============================================================================
-- GoExplore – KPI Queries for the CEO Dashboard
-- WBS Data Science Program | Project: CEO Dashboard
-- =============================================================================
-- Project: g-dai-8-goexplore-500509
-- Dataset: GoExplore
-- Tables:
--   Daily_sales  – 149,258 rows, transaction data 2015–2018
--                  already contains: Country, Revenue, Gross_Margin,
--                  Product_Line, Store_Group, Order_ID, Month
--   v_Retailers  – view on Retailers with correct column names
--   Products     – 275 rows, product master data
--   Methods      – 12 rows, order methods
-- =============================================================================


-- =============================================================================
-- KPI 1 – MONTHLY REVENUE BY COUNTRY (incl. total revenue line)
-- Shows: revenue per month per country + total revenue → line chart
--
-- UNION ALL combines two queries into one result table:
--   Part 1: one row per month × country (for country lines)
--   Part 2: one row per month with Country = 'Total' (for the total line)
-- Looker Studio then automatically draws 4 lines (3 countries + Total)
-- =============================================================================

-- Part 1: Revenue per month and country
SELECT
    Month,
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Country IS NOT NULL
GROUP BY Month, Country

UNION ALL

-- Part 2: Total revenue per month (all countries combined)
SELECT
    Month,
    'Total'                AS Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month

ORDER BY Month, total_revenue DESC;


-- Helper table: countries sorted by total revenue
-- (to determine the top 3 countries for the dashboard)
SELECT
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Country IS NOT NULL
GROUP BY Country
ORDER BY total_revenue DESC;


-- =============================================================================
-- KPI 2 – GROSS MARGIN % BY PRODUCT LINE
-- Shows: gross margin % per product line → bar chart
-- Gross Margin %: SUM(Gross_Margin) / SUM(Revenue) – weighted by revenue
-- Note: Mountaineering Equipment only in the lineup starting January 2016
-- =============================================================================

SELECT
    Product_Line,
    ROUND(SUM(Revenue), 2)                          AS total_revenue,
    ROUND(SUM(Gross_Margin), 2)                     AS total_gross_margin,
    ROUND(SUM(Gross_Margin) / SUM(Revenue), 4)      AS gross_margin_pct
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Product_Line IS NOT NULL
GROUP BY Product_Line
ORDER BY gross_margin_pct DESC;


-- =============================================================================
-- KPI 3 – AVERAGE ORDER VALUE (AOV) BY STORE GROUP
-- Shows: AOV for General / Specialty / Direct Marketing → bar chart
--
-- Order_ID already exists in Daily_sales (calculated as a proxy in
-- Google Sheets: Retailer_Code + Date + Order_method_code)
--
-- Approach: subquery first aggregates all rows per order,
-- then we calculate the average per store group.
-- =============================================================================

SELECT
    Store_Group,
    COUNT(DISTINCT Order_ID)                                    AS unique_orders,
    ROUND(SUM(Revenue), 2)                                      AS total_revenue,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Order_ID), 2)          AS avg_order_value
FROM (
    SELECT
        Order_ID,
        Store_Group,
        SUM(Revenue) AS Revenue
    FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
    WHERE Store_Group IS NOT NULL
    GROUP BY Order_ID, Store_Group
) AS orders_per_group
GROUP BY Store_Group
ORDER BY avg_order_value DESC;


-- Detail view for the Head of Retailer Connections:
-- AOV + orders per store + avg. product price by store type
SELECT
    Store_Group,
    COUNT(DISTINCT Retailer_Code)                               AS retailer_count,
    COUNT(DISTINCT Order_ID)                                    AS total_orders,
    ROUND(COUNT(DISTINCT Order_ID) / COUNT(DISTINCT Retailer_Code), 1) AS orders_per_store,
    ROUND(AVG(Unit_sale_price), 2)                             AS avg_product_price,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Order_ID), 2)          AS avg_order_value
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Store_Group IS NOT NULL
GROUP BY Store_Group
ORDER BY avg_order_value DESC;


-- =============================================================================
-- KPI 4 – RETAILER COUNT & REVENUE BY COUNTRY
-- Shows: retailer count + revenue per country → both as grouped bars
-- Two Y-axes needed since the value ranges differ a lot
-- (Retailer Count: 0–125 | Revenue: 0–200M)
-- Starts from v_Retailers so all countries appear, even without revenue
-- =============================================================================

SELECT
    r.Country,
    COUNT(DISTINCT r.Retailer_Code)        AS retailer_count,
    ROUND(SUM(ds.Revenue), 2)              AS total_revenue,
    ROUND(SUM(ds.Gross_Margin), 2)         AS total_gross_margin,
    ROUND(SUM(ds.Revenue) / COUNT(DISTINCT r.Retailer_Code), 2) AS revenue_per_retailer
FROM `g-dai-8-goexplore-500509.GoExplore.v_Retailers` AS r
LEFT JOIN `g-dai-8-goexplore-500509.GoExplore.Daily_sales` AS ds
    ON r.Retailer_Code = ds.Retailer_Code
GROUP BY r.Country
ORDER BY total_revenue DESC;
