-- =============================================================================
-- GoExplore – Exploratory Queries
-- WBS Data Science Weiterbildung | Projekt: CEO Dashboard
-- =============================================================================
-- Erste Erkundung des Datensatzes, bevor die KPI-Berechnungen gebaut wurden.
-- Ziel: verstehen was in den Tabellen steckt und ob die Joins funktionieren.
--
-- Daily_sales enthält bereits alle berechneten Felder aus Google Sheets:
-- Country, Revenue, Gross_Margin, Product_Line, Store_Group, Order_ID, Month
-- Für KPI 1–3 sind daher keine JOINs nötig.
-- =============================================================================


-- Wie viele Retailer gibt es pro Land?
SELECT
    Country,
    COUNT(Retailer_Code) AS retailer_count
FROM `g-dai-8-goexplore-500509.GoExplore.v_Retailers`
GROUP BY Country
ORDER BY retailer_count DESC;


-- Wie viel Umsatz wurde pro Land gemacht?
SELECT
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Country
ORDER BY total_revenue DESC;


-- Wie viel Umsatz wurde pro Produktlinie gemacht?
SELECT
    Product_Line,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line
ORDER BY total_revenue DESC;


-- Wie ist die Bruttomarge pro Produktlinie?
SELECT
    Product_Line,
    ROUND(SUM(Gross_Margin), 2) AS total_gross_margin
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line
ORDER BY total_gross_margin DESC;


-- Wie viele Bestellungen kamen über welchen Kanal rein?
SELECT
    Order_Method,
    COUNT(Order_method_code) AS order_count
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Order_Method
ORDER BY order_count DESC;


-- Wie viel Umsatz wurde pro Store Group gemacht?
SELECT
    Store_Group,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Store_Group
ORDER BY total_revenue DESC;


-- Wie viel Umsatz wurde pro Monat gemacht?
SELECT
    Month,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month
ORDER BY Month;


-- =============================================================================
-- VIEWS – für Connected Sheets in Google Sheets
-- Eine View speichert einen Query unter einem Namen, so dass Looker Studio
-- oder Google Sheets (Connected Sheets) direkt darauf zugreifen kann.
-- =============================================================================

-- View: Umsatz pro Land und Monat
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_revenue_p_country` AS
SELECT
    Month,
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month, Country;


-- View: Bruttomarge pro Produktlinie
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_gross_margin_p_productline` AS
SELECT
    Product_Line,
    ROUND(SUM(Revenue), 2)      AS total_revenue,
    ROUND(SUM(Gross_Margin), 2) AS total_gross_margin
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Product_Line;


-- View: Revenue pro Store Group
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_revenue_p_store_group` AS
SELECT
    Store_Group,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Store_Group IS NOT NULL
GROUP BY Store_Group;


-- View: Retailer Count und Umsatz pro Land
CREATE OR REPLACE VIEW `g-dai-8-goexplore-500509.GoExplore.v_retailer_p_country` AS
SELECT
    r.Country,
    COUNT(DISTINCT r.Retailer_Code)        AS retailer_count,
    ROUND(SUM(ds.Revenue), 2)              AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.v_Retailers` AS r
LEFT JOIN `g-dai-8-goexplore-500509.GoExplore.Daily_sales` AS ds
    ON r.Retailer_Code = ds.Retailer_Code
GROUP BY r.Country;
