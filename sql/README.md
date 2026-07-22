# SQL – my prep queries

These files show my data preparation and KPI derivation in BigQuery: exploring the raw dataset, calculating the KPIs (revenue, margin, AOV, retailer metrics), and a final wide view as a data source proposal.

This is the groundwork I delivered for the dashboard build – the final Looker Studio dashboard was assembled by Steven, partly with his own queries. So these files aren't a 1:1 match of the production queries behind every single chart, but rather my prep work and KPI reasoning.

- `01_exploration.sql` – initial exploration of the dataset (revenue/retailers by country, margin by product line) + views for Connected Sheets
- `02_kpi_queries.sql` – the four KPI calculations (revenue by country/month, margin % by product line, AOV by store type, retailer count by country)
- `03_wide_format_view.sql` – final wide view that combines all tables for Looker Studio
