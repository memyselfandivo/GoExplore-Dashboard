# GoExplore – Daten-Exploration & Dashboard-Vorbereitung

## Projektkontext

GoExplore ist ein fiktives B2B-Unternehmen das Outdoor- und Sportequipment an Retailer (Webshops und stationäre Stores) in 21 Ländern vertreibt. GoExplore stellt keine Produkte selbst her und betreibt keine eigenen Stores. Der Vorgänger-Datenwissenschaftler hat nur ein Excel-Spreadsheet hinterlassen.

**Auftraggeber:** CEO (Dashboard), plus zwei weitere Manager:
- **Head of European Division:** Will in den nächsten 3 Jahren in 4 neue Länder expandieren (Tschechien, Norwegen, Polen, Portugal). Benötigt Marktgrößenschätzungen basierend auf Nachbarländern die GoExplore bereits bedient.
- **Head of Retailer Connections:** Will wissen ob Specialty Stores (Golf Shops, Eyewear Stores) sich anders verhalten als General Stores (Sports Stores, Outdoors Shops). Relevante Metriken: Average Order Value, Average Product Price, Orders/Store.

---

## Ausgangsdaten – GoExplore.xlsx

Die Datei hat 4 Tabs:

### `retailers` (563 Zeilen, 21 Länder)
| Spalte | Inhalt |
|--------|--------|
| A | Retailer code |
| B | Retailer name |
| C | Type (8 Typen: Sports Store, Outdoors Shop, Golf Shop, Eyewear Store, Warehouse Store, Department Store, Equipment Rental Store, Direct Marketing) |
| D | Country |

### `products` (275 Zeilen, 5 Produktlinien)
| Spalte | Inhalt |
|--------|--------|
| A | Product number |
| B | Product line (Camping Equipment, Mountaineering Equipment, Golf Equipment, Personal Accessories, Outdoor Protection) |
| C | Product type |
| D | Product name |
| E | Product brand |
| F | Product color |
| G | Unit cost (Einkaufspreis) |
| H | Unit price (Katalogpreis) |

### `daily_sales` (149.258 Zeilen, Zeitraum 2015–2018)
| Spalte | Inhalt |
|--------|--------|
| A | Retailer code |
| B | Product number |
| C | Order method code |
| D | Date |
| E | Quantity |
| F | Unit price |
| G | Unit sale price (tatsächlicher Verkaufspreis) |

### `methods` (12 Zeilen)
| Spalte | Inhalt |
|--------|--------|
| A | Order method code |
| B | Order method type (Fax, Telephone, Mail, E-mail, Web, Sales visit, Special, Other) |

---

## Spalten die im Unterricht bereits hinzugefügt wurden

In `daily_sales` (nach den ursprünglichen Spalten A–G):

| Spalte | Header | Formel |
|--------|--------|--------|
| H | Unit Sale Price | *(bereits in Originaldaten, Umbenennung)* |
| I | Difference | `=G2-H2` (Unit Price minus Unit Sale Price = Rabattbetrag) |

*Hinweis: Die Spaltenbezeichnungen A–I sind die tatsächlichen Spalten in Google Sheets. Das Original-xlsx hatte A–G, Google Sheets zeigte 9 Spalten durch die im Unterricht hinzugefügten Spalten.*

Im `daily_sales`-Tab wurde außerdem Spalte D als `Order Method` per VLOOKUP befüllt:
`=VLOOKUP(C2;methods!$A$2:$B$13;2;FALSE)`

---

## Spalten die wir in der Exploration hinzugefügt haben

Alle in `daily_sales`, nach Spalte I:

| Spalte | Header | Formel | Zweck |
|--------|--------|--------|-------|
| J | Revenue | `=F2*H2` | Quantity × Unit Sale Price = Umsatz pro Zeile |
| K | Country | `=VLOOKUP(A2;retailers!$A:$D;4;FALSE)` | Land des Retailers |
| L | Month | `=TEXT(E2;"YYYY-MM")` | Monat als Text z.B. "2015-01" |
| M | Product Line | `=VLOOKUP(B2;products!$A:$H;2;FALSE)` | Produktlinie aus products-Tab |
| N | Unit Cost | `=VLOOKUP(B2;products!$A:$H;7;FALSE)` | Einkaufspreis aus products-Tab |
| O | Gross Margin | `=(H2-N2)*F2` | (Verkaufspreis − Einkaufspreis) × Menge |
| P | Order ID | `=CONCATENATE(A2;"-";TEXT(E2;"YYYY-MM-DD");"-";C2)` | Proxy-Order-ID (kein echtes Order-ID-Feld im Datensatz) |
| Q | Store Group | `=VLOOKUP(A2;retailers!$A:$E;5;FALSE)` | General / Specialty / Other |

In `retailers` wurde außerdem eine neue Spalte E hinzugefügt:

| Spalte | Header | Formel |
|--------|--------|--------|
| E | Store Group | `=IFS(C2="Golf Shop";"Specialty";C2="Eyewear Store";"Specialty";C2="Equipment Rental Store";"Specialty";C2="Direct Marketing";"Other";TRUE;"General")` |

---

## KPIs und erstellte Charts

### KPI 1 – Monatliches Umsatzwachstum nach Land
**Tab:** `Revenue_Chart`

**Quellen:** daily_sales J (Revenue), K (Country), L (Month)

**Aufbau:**
- Hilfstabelle in einer abgelegenen Spalte (bei uns Spalte Z, Zeilen 29+) mit QUERY-Formel für automatisches Country-Ranking:
  `=QUERY(daily_sales!A1:L149259;"SELECT K, SUM(J) WHERE K <> '' GROUP BY K ORDER BY SUM(J) DESC LABEL K 'Country', SUM(J) 'Total Revenue'";1)`
- Haupttabelle mit Spalten: Month | Total | [Top-Land 1] | [Top-Land 2] | [Top-Land 3]
- Monatsliste: `=SORT(UNIQUE(FILTER(daily_sales!L2:L149259;daily_sales!L2:L149259<>"")))`
- Total Revenue pro Monat: `=SUMIF(daily_sales!$L:$L;$A2;daily_sales!$J:$J)`
- Revenue pro Land (dynamisch über Header-Referenz): `=SUMIFS(daily_sales!$J:$J;daily_sales!$L:$L;$A2;daily_sales!$K:$K;B$1)`
- Ländernamen in Header-Zeile (B1, C1, D1) verweisen auf die Hilfstabelle (z.B. `=Z30`)

**Ergebnis:** Top 3 Länder = USA, UK, Deutschland

**Chart-Typ:** Liniendiagramm (4 Linien: Total + 3 Länder)

---

### KPI 2 – Bruttomarge % nach Produktlinie
**Tab:** `Margin_Chart`

**Quellen:** daily_sales J (Revenue), M (Product Line), O (Gross Margin)

**Aufbau:**
- Einfache Tabelle: Produktlinie | Avg Margin %
- Produktlinien-Namen aus Spalte M kopiert (nicht getippt, um Tippfehler zu vermeiden)
- Formel für gewichtete Marge %: `=SUMIF(daily_sales!$M:$M;A2;daily_sales!$O:$O)/SUMIF(daily_sales!$M:$M;A2;daily_sales!$J:$J)`
- Formatierung: Prozent

**Wichtige Erkenntnisse:**
- Margen liegen zwischen 37–60% – das ist Produkt-Bruttomarge (nur Einkaufs- vs. Verkaufspreis), keine Nettomarge. Logistik, Lager, Sales-Kosten sind nicht enthalten.
- Mountaineering Equipment hat erst ab Januar 2016 Verkaufsdaten (vorher kein Sortiment)
- Im Chart die Zeitachse weggelassen – Margen schwanken kaum über Zeit, daher statischer Vergleich aussagekräftiger

**Chart-Typ:** Balkendiagramm (5 Balken, ein pro Produktlinie)

---

### KPI 3 – Average Order Value nach Store Group
**Tab:** `AOV_Chart`

**Quellen:** daily_sales J (Revenue), P (Order ID), Q (Store Group)

**Wichtiger Hinweis zum Order ID:**
Im Datensatz gibt es keine echte Order-ID. Als Proxy gilt: ein Retailer der am gleichen Tag über denselben Kanal bestellt = eine Bestellung. Order ID = `Retailer Code + "-" + Datum + "-" + Order Method Code`

**Store-Group-Klassifizierung:**
- **General:** Sports Store, Outdoors Shop, Department Store, Warehouse Store
- **Specialty:** Golf Shop, Eyewear Store, Equipment Rental Store
- **Other:** Direct Marketing (kein klassischer Store)

**Aufbau der Tabelle:** Store Group | Total Revenue | Unique Orders | AOV

- Total Revenue: `=SUMIF(daily_sales!$Q:$Q;A2;daily_sales!$J:$J)`
- Unique Orders: `=SUMPRODUCT(IFERROR((daily_sales!$Q$2:$Q$149259=A2)/COUNTIFS(daily_sales!$P$2:$P$149259;daily_sales!$P$2:$P$149259;daily_sales!$Q$2:$Q$149259;A2);0))`
- AOV: `=B2/C2` (Total Revenue / Unique Orders)

**Chart-Typ:** Balkendiagramm (nur Spalten A und D = Store Group + AOV)

---

### KPI 4 – Retailer Count & Revenue nach Land
**Tab:** `Retailers_by_Country`

**Quellen:** retailers A/D (Retailer code/Country), daily_sales J (Revenue), K (Country)

**Aufbau:**
- Länderliste (automatisch, ohne Header): `=SORT(FILTER(UNIQUE(retailers!$D$2:$D$563);UNIQUE(retailers!$D$2:$D$563)<>"Country"))`
- Retailer Count: `=COUNTIF(retailers!$D:$D;A2)`
- Total Revenue: `=SUMIF(daily_sales!$K:$K;A2;daily_sales!$J:$J)`
- Gross Margin: `=SUMIF(daily_sales!$K:$K;A2;daily_sales!$O:$O)`
- Grand Total Zeile am Ende mit SUM()

**Chart-Typ:** Kombinationsdiagramm – Retailer Count als Balken (linke Achse), Revenue als Linie (rechte Achse)

---

## Was wir bewusst NICHT gemacht haben

- **Return Rate KPI:** Kein Rückgabe-/Reklamationsdaten im Datensatz – nicht umsetzbar
- **Avg. Revenue pro Endkunde:** Keine Endkundendaten – nur B2B-Retailer vorhanden
- **Channel Mix Chart:** Noch nicht erstellt, wäre der nächste KPI (Bestellmethoden aus methods-Tab + Order method code aus daily_sales)
- **Marktschätzung für neue Länder (CZ, NO, PL, PT):** Separates Deliverable, braucht externe Daten (BIP, Bevölkerung) – kein Dashboard-KPI

---

## Nächste Schritte

Die Originaltabellen (retailers, products, daily_sales, methods) werden nach **BigQuery** geladen. Dort werden per **SQL-Queries** die berechneten Felder (Revenue, Country-Join, Product Line-Join, Gross Margin etc.) direkt in den Queries erstellt – anstatt als Hilfsspalten in Google Sheets.

Diese Query-Ergebnisse werden als **Connected Sheets** in Google Sheets eingebunden und bilden die Datenbasis für das CEO-Dashboard in **Looker Studio (ehemals Data Studio)**.
