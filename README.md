# GoExplore – CEO Dashboard

Project from my Data Science further education at WBS. Starting point: an Excel spreadsheet with raw data from GoExplore, a fictional B2B company selling outdoor and sports equipment (distributed through webshops and retailers in 21 countries, no own production). No KPIs, no requirements – the brief was simply "Go fix it."

![Dashboard Overview](assets/screenshots/dashboard-overview.png)

The focus was on the dashboard itself: deriving meaningful KPIs from the raw data and presenting them so a CEO can make decisions with them. This was a group project with my colleague Steven. I explored the data in Google Sheets, derived the KPIs, and moved everything into BigQuery; Steven worked in Excel in parallel (he's a lot stronger there than I am) and adapted my work for his system. We then designed the dashboard in Looker Studio together. Details on the field derivation are in [`docs/GoExplore_Summary.md`](docs/GoExplore_Summary.md).

## KPIs in the Dashboard

| KPI | Value |
|---|---|
| Total Revenue | $1.25B |
| Gross Profit | $527.73M |
| Gross Margin | 42.17% |
| Units Sold | 19.8M |
| Active Retailers | 289 |
| Avg. Revenue per Retailer | $4.3M |

Further derived KPIs: monthly revenue growth by country, gross margin % by product line, average order value by store type (General vs. Specialty), revenue and sales distribution by order channel.

## Dashboard Views

**Page 1 – Management Overview** (screenshot above): top 10 retailers, revenue by category, discounted vs. list price, revenue by country.

**Page 2 – Filter Board:** the same metrics, but interactively filterable by time period and country.

![Filter Board](assets/screenshots/filterboard-overview.png)

Country and time period filters can be combined, with charts and KPIs updating live:

![Country selection](assets/screenshots/filterboard-country-select.png)
![Date range selection](assets/screenshots/filterboard-date-select.png)

Filtered result for the US, UK, and Germany in 2017:

![Filtered result](assets/screenshots/filterboard-filtered.png)

## Key Findings

- Personal Accessories and Camping Equipment together account for over 55% of revenue.
- The US is by far the largest market, followed by the UK and Germany.
- Web is the dominant sales channel, well ahead of phone and other channels.
- Gross margins range from roughly 37–60% depending on product line (pure product margin, excluding logistics/warehousing costs).

## What I Personally Found Interesting

- Korea has relatively few retailers, but very profitable ones – a good example of how volume and profitability can tell two different stories.
- There's no real order ID in the dataset. I built a proxy solution (retailer code + date + order channel) to still be able to count individual orders – I'm pretty proud of that one.
- Moving the data prep from Google Sheets to BigQuery went surprisingly smoothly.

## Repo Structure

```
├── README.md                      ← this file (overview + screenshots)
├── assets/screenshots/            ← images for the README (PNG, rendered directly on GitHub)
├── reports/                       ← full PDF exports of the dashboard (Looker Studio's free tier drops live data after 3 months)
├── data/                          ← source spreadsheet (GoExplore.xlsx)
├── sql/                           ← my prep queries (exploration, KPIs) – see sql/README.md
└── docs/                          ← methodology documentation (field derivation, KPI logic)
```

**Why screenshots in the README and PDFs in the repo folder:** GitHub renders PNG/JPG images directly in the README preview – that makes the project tangible at a glance. PDFs aren't shown inline in the README preview, only as a file link – so they live as full, downloadable dashboard exports in `reports/`, named chronologically (e.g. `GoExplore_Report_2026-07.pdf`), so the history stays traceable over the project's lifetime, even after the live data in Looker Studio has expired.

## Limitations

- Looker Studio runs on the free plan – the live data connection goes stale after about 3 months, hence the PDF/screenshot archive as a substitute for a live link.
- No returns/refunds data available → no return-rate KPI.
- Pure B2B trade data (retailers), no end-customer data.

---

Ivo & Steven Schlicht · WBS Data Science further education · Tools: Google Sheets, BigQuery, Looker Studio
