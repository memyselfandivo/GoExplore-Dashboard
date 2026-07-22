# GoExplore – Data Exploration & Dashboard Preparation

## Project Context

GoExplore is a fictional B2B company that sells outdoor and sports equipment to retailers (webshops and brick-and-mortar stores) in 21 countries. GoExplore doesn't manufacture products itself and doesn't operate its own stores. The previous data scientist left behind only an Excel spreadsheet.

**Stakeholders:** the CEO (dashboard), plus two other managers:
- **Head of European Division:** plans to expand into 4 new countries over the next 3 years (Czech Republic, Norway, Poland, Portugal). Needs market size estimates based on neighboring countries GoExplore already serves.
- **Head of Retailer Connections:** wants to know whether specialty stores (golf shops, eyewear stores) behave differently from general stores (sports stores, outdoor shops). Relevant metrics: average order value, average product price, orders per store.

---

## Source Data – GoExplore.xlsx

The file has 4 tabs:

### `retailers` (563 rows, 21 countries)
| Column | Content |
|--------|--------|
| A | Retailer code |
| B | Retailer name |
| C | Type (8 types: Sports Store, Outdoors Shop, Golf Shop, Eyewear Store, Warehouse Store, Department Store, Equipment Rental Store, Direct Marketing) |
| D | Country |

### `products` (275 rows, 5 product lines)
| Column | Content |
|--------|--------|
| A | Product number |
| B | Product line (Camping Equipment, Mountaineering Equipment, Golf Equipment, Personal Accessories, Outdoor Protection) |
| C | Product type |
| D | Product name |
| E | Product brand |
| F | Product color |
| G | Unit cost (purchase price) |
| H | Unit price (list price) |

### `daily_sales` (149,258 rows, period 2015–2018)
| Column | Content |
|--------|--------|
| A | Retailer code |
| B | Product number |
| C | Order method code |
| D | Date |
| E | Quantity |
| F | Unit price |
| G | Unit sale price (actual selling price) |

### `methods` (12 rows)
| Column | Content |
|--------|--------|
| A | Order method code |
| B | Order method type (Fax, Telephone, Mail, E-mail, Web, Sales visit, Special, Other) |

---

## Columns Already Added in Class

In `daily_sales` (after the original columns A–G):

| Column | Header | Formula |
|--------|--------|--------|
| H | Unit Sale Price | *(already in original data, renamed)* |
| I | Difference | `=G2-H2` (Unit Price minus Unit Sale Price = discount amount) |

*Note: Columns A–I are the actual columns in Google Sheets. The original xlsx had A–G; Google Sheets showed 9 columns because of the columns added in class.*

In the `daily_sales` tab, column D was also filled in as `Order Method` via VLOOKUP:
`=VLOOKUP(C2;methods!$A$2:$B$13;2;FALSE)`

---

## Columns We Added During Exploration

All in `daily_sales`, after column I:

| Column | Header | Formula | Purpose |
|--------|--------|--------|-------|
| J | Revenue | `=F2*H2` | Quantity × Unit Sale Price = revenue per row |
| K | Country | `=VLOOKUP(A2;retailers!$A:$D;4;FALSE)` | Retailer's country |
| L | Month | `=TEXT(E2;"YYYY-MM")` | Month as text, e.g. "2015-01" |
| M | Product Line | `=VLOOKUP(B2;products!$A:$H;2;FALSE)` | Product line from the products tab |
| N | Unit Cost | `=VLOOKUP(B2;products!$A:$H;7;FALSE)` | Purchase price from the products tab |
| O | Gross Margin | `=(H2-N2)*F2` | (Selling price − purchase price) × quantity |
| P | Order ID | `=CONCATENATE(A2;"-";TEXT(E2;"YYYY-MM-DD");"-";C2)` | Proxy order ID (no real order ID field in the dataset) |
| Q | Store Group | `=VLOOKUP(A2;retailers!$A:$E;5;FALSE)` | General / Specialty / Other |

A new column E was also added in `retailers`:

| Column | Header | Formula |
|--------|--------|--------|
| E | Store Group | `=IFS(C2="Golf Shop";"Specialty";C2="Eyewear Store";"Specialty";C2="Equipment Rental Store";"Specialty";C2="Direct Marketing";"Other";TRUE;"General")` |

---

## KPIs and Charts Built

### KPI 1 – Monthly Revenue Growth by Country
**Tab:** `Revenue_Chart`

**Sources:** daily_sales J (Revenue), K (Country), L (Month)

**Build:**
- Helper table in an out-of-the-way column (Z for us, rows 29+) with a QUERY formula for automatic country ranking:
  `=QUERY(daily_sales!A1:L149259;"SELECT K, SUM(J) WHERE K <> '' GROUP BY K ORDER BY SUM(J) DESC LABEL K 'Country', SUM(J) 'Total Revenue'";1)`
- Main table with columns: Month | Total | [Top country 1] | [Top country 2] | [Top country 3]
- Month list: `=SORT(UNIQUE(FILTER(daily_sales!L2:L149259;daily_sales!L2:L149259<>"")))`
- Total revenue per month: `=SUMIF(daily_sales!$L:$L;$A2;daily_sales!$J:$J)`
- Revenue per country (dynamic via header reference): `=SUMIFS(daily_sales!$J:$J;daily_sales!$L:$L;$A2;daily_sales!$K:$K;B$1)`
- Country names in the header row (B1, C1, D1) reference the helper table (e.g. `=Z30`)

**Result:** Top 3 countries = US, UK, Germany

**Chart type:** Line chart (4 lines: Total + 3 countries)

---

### KPI 2 – Gross Margin % by Product Line
**Tab:** `Margin_Chart`

**Sources:** daily_sales J (Revenue), M (Product Line), O (Gross Margin)

**Build:**
- Simple table: Product Line | Avg Margin %
- Product line names copied from column M (not typed, to avoid typos)
- Weighted margin % formula: `=SUMIF(daily_sales!$M:$M;A2;daily_sales!$O:$O)/SUMIF(daily_sales!$M:$M;A2;daily_sales!$J:$J)`
- Formatting: percentage

**Key findings:**
- Margins range from 37–60% – this is product gross margin (purchase vs. selling price only), not net margin. Logistics, warehousing, and sales costs aren't included.
- Mountaineering Equipment only has sales data starting January 2016 (no product line before that)
- Left the time axis out of the chart – margins barely fluctuate over time, so a static comparison is more meaningful

**Chart type:** Bar chart (5 bars, one per product line)

---

### KPI 3 – Average Order Value by Store Group
**Tab:** `AOV_Chart`

**Sources:** daily_sales J (Revenue), P (Order ID), Q (Store Group)

**Important note on Order ID:**
There's no real order ID in the dataset. As a proxy: a retailer ordering through the same channel on the same day = one order. Order ID = `Retailer Code + "-" + Date + "-" + Order Method Code`

**Store group classification:**
- **General:** Sports Store, Outdoors Shop, Department Store, Warehouse Store
- **Specialty:** Golf Shop, Eyewear Store, Equipment Rental Store
- **Other:** Direct Marketing (not a classic store)

**Table structure:** Store Group | Total Revenue | Unique Orders | AOV

- Total Revenue: `=SUMIF(daily_sales!$Q:$Q;A2;daily_sales!$J:$J)`
- Unique Orders: `=SUMPRODUCT(IFERROR((daily_sales!$Q$2:$Q$149259=A2)/COUNTIFS(daily_sales!$P$2:$P$149259;daily_sales!$P$2:$P$149259;daily_sales!$Q$2:$Q$149259;A2);0))`
- AOV: `=B2/C2` (Total Revenue / Unique Orders)

**Chart type:** Bar chart (columns A and D only = Store Group + AOV)

---

### KPI 4 – Retailer Count & Revenue by Country
**Tab:** `Retailers_by_Country`

**Sources:** retailers A/D (Retailer code/Country), daily_sales J (Revenue), K (Country)

**Build:**
- Country list (automatic, no header): `=SORT(FILTER(UNIQUE(retailers!$D$2:$D$563);UNIQUE(retailers!$D$2:$D$563)<>"Country"))`
- Retailer Count: `=COUNTIF(retailers!$D:$D;A2)`
- Total Revenue: `=SUMIF(daily_sales!$K:$K;A2;daily_sales!$J:$J)`
- Gross Margin: `=SUMIF(daily_sales!$K:$K;A2;daily_sales!$O:$O)`
- Grand total row at the end with SUM()

**Chart type:** Combo chart – Retailer Count as bars (left axis), Revenue as a line (right axis)

---

## What We Deliberately Did NOT Do

- **Return Rate KPI:** No returns/complaints data in the dataset – not feasible
- **Avg. Revenue per End Customer:** No end-customer data – only B2B retailers available
- **Channel Mix Chart:** Not yet built, would be the next KPI (order methods from the methods tab + order method code from daily_sales)
- **Market estimate for new countries (CZ, NO, PL, PT):** Separate deliverable, needs external data (GDP, population) – not a dashboard KPI

---

## Next Steps

The original tables (retailers, products, daily_sales, methods) are being loaded into **BigQuery**. There, the calculated fields (Revenue, Country join, Product Line join, Gross Margin, etc.) are created directly in **SQL queries** – instead of as helper columns in Google Sheets.

These query results are embedded as **Connected Sheets** in Google Sheets and form the data basis for the CEO dashboard in **Looker Studio (formerly Data Studio)**.
