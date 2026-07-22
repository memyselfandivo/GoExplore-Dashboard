# GoExplore – CEO Dashboard

Projekt aus meiner Data-Science-Weiterbildung bei der WBS. Ausgangspunkt: ein Excel-Spreadsheet mit Rohdaten von GoExplore, einem fiktiven B2B-Unternehmen für Outdoor- und Sportequipment (Vertrieb über Webshops und Händler in 21 Ländern, keine eigene Produktion). Keine KPIs, keine Vorgaben – der Auftrag war schlicht "Go fix it".

![Dashboard Übersicht](assets/screenshots/dashboard-overview.png)

Der Fokus lag auf dem Dashboard selbst: aus den Rohdaten sinnvolle KPIs ableiten und die Daten so darstellen, dass ein CEO damit Entscheidungen treffen kann. Das war ein Gruppenprojekt mit meinem Kollegen Steven. Ich habe die Daten in Google Sheets exploriert, die KPIs hergeleitet und alles nach BigQuery überführt; Steven hat parallel in Excel gearbeitet (da ist er deutlich stärker als ich) und meine Arbeit für sein System angepasst. Das Dashboard in Looker Studio haben wir dann gemeinsam gestaltet. Details zur Feldableitung stehen in [`docs/GoExplore_Zusammenfassung.md`](docs/GoExplore_Zusammenfassung.md).

## KPIs im Dashboard

| KPI | Wert |
|---|---|
| Gesamtumsatz | $1,25 Mrd. |
| Bruttogewinn | 527,73 Mio. |
| Bruttomarge | 42,17 % |
| Verkaufte Einheiten | 19,8 Mio. |
| Aktive Händler | 289 |
| Ø Umsatz je Händler | 4,3 Mio. |

Weitere abgeleitete KPIs: monatliches Umsatzwachstum nach Land, Bruttomarge % nach Produktlinie, Average Order Value nach Store-Typ (General vs. Specialty), Umsatz- und Absatzverteilung nach Verkaufskanal.

## Dashboard-Ansichten

**Seite 1 – Management-Übersicht** (Screenshot oben): Top-10-Händler, Umsatz nach Kategorie, Rabatt- vs. Normalpreis, Umsatz nach Land.

**Seite 2 – Filter Board:** die gleichen Kennzahlen, aber interaktiv nach Zeitraum und Land filterbar.

![Filter Board](assets/screenshots/filterboard-overview.png)

Länder- und Zeitraum-Filter lassen sich kombinieren, Charts und KPIs aktualisieren sich live:

![Länderauswahl](assets/screenshots/filterboard-country-select.png)
![Zeitraumauswahl](assets/screenshots/filterboard-date-select.png)

Gefiltertes Ergebnis für USA, UK und Deutschland im Jahr 2017:

![Gefiltertes Ergebnis](assets/screenshots/filterboard-filtered.png)

## Wichtigste Erkenntnisse

- Personal Accessories und Camping Equipment tragen zusammen über 55 % des Umsatzes.
- USA ist mit deutlichem Abstand der größte Markt, gefolgt von UK und Deutschland.
- Web ist der dominante Verkaufskanal, deutlich vor Telefon und sonstigen Kanälen.
- Bruttomargen liegen je nach Produktlinie zwischen ca. 37–60 % (reine Produktmarge, ohne Logistik-/Lagerkosten).

## Was ich persönlich interessant fand

- Korea hat vergleichsweise wenige Händler, aber sehr profitable – ein gutes Beispiel dafür, dass Menge und Profitabilität zwei unterschiedliche Geschichten erzählen können.
- Es gibt keine echte Order-ID im Datensatz. Ich habe eine Proxy-Lösung gebaut (Retailer-Code + Datum + Bestellkanal), um trotzdem einzelne Bestellungen zählen zu können – darauf bin ich ziemlich stolz.
- Der Umstieg von Google Sheets nach BigQuery, um die Daten aufzubereiten, lief überraschend unkompliziert.

## Repo-Struktur

```
├── README.md                      ← diese Datei (Überblick + Screenshots)
├── assets/screenshots/            ← Bilder fürs README (PNG, werden auf GitHub direkt gerendert)
├── reports/                       ← volle PDF-Exports des Dashboards (Looker Studio löscht Daten nach 3 Monaten im Free-Plan)
├── data/                          ← Ausgangs-Spreadsheet (GoExplore.xlsx)
├── sql/                           ← meine Vorbereitungs-Queries (Exploration, KPIs) – siehe sql/README.md
└── docs/                          ← Methodik-Dokumentation (Feldableitungen, KPI-Herleitung)
```

**Warum Screenshots im README und PDFs im Repo-Ordner:** GitHub rendert PNG/JPG-Bilder direkt in der README-Vorschau – das macht das Projekt auf den ersten Blick greifbar. PDFs werden in der README-Vorschau nicht inline angezeigt, sondern nur als Datei-Link – deshalb liegen sie als vollständige, downloadbare Dashboard-Exporte in `reports/`, chronologisch benannt (z. B. `GoExplore_Bericht_2026-07.pdf`), damit der Verlauf über die Projektlaufzeit nachvollziehbar bleibt, auch nachdem die Live-Daten in Looker Studio abgelaufen sind.

## Einschränkungen

- Looker Studio läuft im kostenlosen Plan – Live-Datenverbindung wird nach ca. 3 Monaten inaktiv, daher PDF/Screenshot-Archivierung als Ersatz für einen Live-Link.
- Keine Rückgabe-/Reklamationsdaten vorhanden → kein Return-Rate-KPI.
- Reine B2B-Handelsdaten (Retailer), keine Endkundendaten.

---

Ivo & Steven Schlicht · WBS Data-Science-Weiterbildung · Tools: Google Sheets, BigQuery, Looker Studio
