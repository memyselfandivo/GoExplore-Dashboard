# SQL – meine Vorbereitungs-Queries

Diese Dateien zeigen meine Datenvorbereitung und KPI-Herleitung in BigQuery: Exploration des Rohdatensatzes, Berechnung der KPIs (Umsatz, Marge, AOV, Retailer-Kennzahlen) und eine finale breite View als Datenquellen-Vorschlag.

Das ist meine Grundlage, die ich für den Dashboard-Bau geliefert habe – das finale Looker-Studio-Dashboard hat Steven zusammengesetzt, teils mit eigenen Queries. Diese Dateien sind also nicht 1:1 die Production-Queries hinter jedem einzelnen Chart, sondern meine Vorarbeit und KPI-Überlegungen.

- `01_exploration.sql` – erste Erkundung des Datensatzes (Umsatz/Retailer pro Land, Marge pro Produktlinie) + Views für Connected Sheets
- `02_kpi_queries.sql` – die vier KPI-Berechnungen (Umsatz nach Land/Monat, Marge % nach Produktlinie, AOV nach Store-Typ, Retailer-Count nach Land)
- `03_wide_format_view.sql` – finale breite View, die alle Tabellen für Looker Studio zusammenführt
