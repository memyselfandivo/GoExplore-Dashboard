-- =============================================================================
-- GoExplore – Wide Format Table für Looker Studio Dashboard
-- WBS Data Science Weiterbildung | Projekt: CEO Dashboard
-- =============================================================================
-- Diese Tabelle dient als einzige Datenquelle für alle Charts in Looker Studio.
-- Sie kombiniert alle relevanten Felder aus Daily_sales, v_Retailers und Products.
--
-- Als View speichern: Save → Save as View → "v_all_inclusive"
-- =============================================================================

SELECT
    -- Datum & Zeit
    ds.Date,
    ds.Month,

    -- Geografie
    ds.Country,
    CASE
        WHEN ds.Country IN ('Austria', 'Belgium', 'Denmark', 'Finland', 'France',
                            'Germany', 'Italy', 'Netherlands', 'Spain', 'Sweden',
                            'Switzerland', 'United Kingdom')   THEN 'Europe'
        WHEN ds.Country IN ('Brazil', 'Canada', 'Mexico', 'United States')
                                                               THEN 'Americas'
        WHEN ds.Country IN ('Australia', 'China', 'Japan', 'Korea', 'Singapore')
                                                               THEN 'Asia-Pacific'
        ELSE 'Other'
    END                                                        AS Continent,

    -- Retailer
    ds.Retailer_Code,
    r.Retailer_Name,
    r.Type                                                     AS Store_Type,
    ds.Store_Group,

    -- Produkt
    ds.Product_number,
    p.Product                                                  AS Product,
    p.Product_brand                                            AS Product_brand,
    p.Product_type                                             AS Product_type,
    ds.Product_Line,

    -- Bestelldetails
    ds.Order_ID,
    ds.Order_method_code,
    ds.Order_Method,
    ds.Quantity,

    -- Preise & Kosten
    ds.Unit_price,
    ds.Unit_sale_price,
    ds.Difference                                              AS Discount_amount,
    ds.Unit_Cost,

    -- Finanzkennzahlen
    ds.Revenue,
    ds.Gross_Margin,
    ROUND(ds.Gross_Margin / NULLIF(ds.Revenue, 0), 4)         AS Profit_margin

FROM `g-dai-8-goexplore-500509.GoExplore.Daily_sales` AS ds
LEFT JOIN `g-dai-8-goexplore-500509.GoExplore.v_Retailers` AS r
    ON CAST(ds.Retailer_Code AS STRING) = CAST(r.Retailer_Code AS STRING)
LEFT JOIN `g-dai-8-goexplore-500509.GoExplore.Products` AS p
    ON CAST(ds.Product_number AS STRING) = CAST(p.Product_number AS STRING);
