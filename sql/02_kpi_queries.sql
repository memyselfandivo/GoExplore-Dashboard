-- =============================================================================
-- GoExplore – KPI Queries für das CEO Dashboard
-- WBS Data Science Weiterbildung | Projekt: CEO Dashboard
-- =============================================================================
-- Projekt: g-dai-8-goexplore-500509
-- Dataset: GoExplore
-- Tabellen:
--   Daily_sales  – 149.258 Zeilen, Transaktionsdaten 2015–2018
--                  enthält bereits: Country, Revenue, Gross_Margin,
--                  Product_Line, Store_Group, Order_ID, Month
--   v_Retailers  – View auf Retailers mit korrekten Spaltennamen
--   Products     – 275 Zeilen, Produkt-Stammdaten
--   Methods      – 12 Zeilen, Bestellmethoden
-- =============================================================================


-- =============================================================================
-- KPI 1 – MONATLICHER UMSATZ NACH LAND (inkl. Gesamtumsatz-Linie)
-- Zeigt: Revenue pro Monat pro Land + Gesamtumsatz → Liniendiagramm
--
-- UNION ALL kombiniert zwei Queries zu einer Ergebnistabelle:
--   Teil 1: eine Zeile pro Monat × Land (für Länder-Linien)
--   Teil 2: eine Zeile pro Monat mit Country = 'Total' (für Gesamtlinie)
-- Looker Studio zeichnet dann automatisch 4 Linien (3 Länder + Total)
-- =============================================================================

-- Teil 1: Revenue pro Monat und Land
SELECT
    Month,
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Country IS NOT NULL
GROUP BY Month, Country

UNION ALL

-- Teil 2: Gesamtumsatz pro Monat (alle Länder zusammen)
SELECT
    Month,
    'Total'                AS Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
GROUP BY Month

ORDER BY Month, total_revenue DESC;


-- Hilfstabelle: Länder nach Gesamtumsatz sortiert
-- (um Top-3-Länder für das Dashboard zu bestimmen)
SELECT
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales`
WHERE Country IS NOT NULL
GROUP BY Country
ORDER BY total_revenue DESC;


-- =============================================================================
-- KPI 2 – BRUTTOMARGE % NACH PRODUKTLINIE
-- Zeigt: Gross Margin % je Produktlinie → Balkendiagramm
-- Gross Margin %: SUM(Gross_Margin) / SUM(Revenue) – gewichtet nach Umsatz
-- Hinweis: Mountaineering Equipment erst ab Januar 2016 im Sortiment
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
-- KPI 3 – AVERAGE ORDER VALUE (AOV) NACH STORE GROUP
-- Zeigt: AOV für General / Specialty / Direct Marketing → Balkendiagramm
--
-- Order_ID ist bereits in Daily_sales vorhanden (als Proxy berechnet in
-- Google Sheets: Retailer_Code + Datum + Order_method_code)
--
-- Vorgehen: Subquery fasst zuerst alle Zeilen pro Bestellung zusammen,
-- dann berechnen wir den Durchschnitt pro Store Group.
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


-- Detailansicht für Head of Retailer Connections:
-- AOV + Orders pro Store + Avg. Product Price nach Store Type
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
-- KPI 4 – RETAILER COUNT & REVENUE NACH LAND
-- Zeigt: Retailer Count + Revenue je Land → beide als Balken (gruppiert)
-- Zwei Y-Achsen nötig da die Wertebereiche stark unterschiedlich sind
-- (Retailer Count: 0–125 | Revenue: 0–200 Mio.)
-- Startet von v_Retailers damit alle Länder erscheinen, auch ohne Umsatz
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
