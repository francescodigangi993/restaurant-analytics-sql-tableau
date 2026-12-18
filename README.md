# Restaurant analytics: menu engineering and demand patterns (SQL + Tableau)
This project analyses the sales of a seasonal restaurant (April-October 2026) using PostgreSQL and Tableau: which dishes combine high sales and high margin, and how demand varies by month, weekday and shift. The data are synthetic (generated with Claude).

**Live dashboard:** [Tableau Public Dashboard](https://public.tableau.com/app/profile/francesco.di.gangi/viz/Restaurantanalyticsmenuanddemandsyntheticdata/Restaurantanalyticsmenuanddemandsyntheticdata)

![Menu engineering](restaurant-analytics-sql-tableau/images/01_menu_engineering.jpg)

![Demand patterns](restaurant-analytics-sql-tableau/images/02_demand_patterns.jpg)

## Tools
- PostgreSQL 18 and pgAdmin 4
- SQL (CTEs, window functions, `generate_series`)
- Tableau (published on Tableau Public)

## Data
- Synthetic dataset generated with Claude (Anthropic's AI assistant).
I provided the dishes and recipes and asked Claude to generate order data from April to October, with seasonality, higher weekend demand and a weekly closing day (Monday) in April and October. I also provided the ingredient costs and the menu prices. I wrote the SQL views and built the dashboards myself, using Claude as a reviewer.
- Period: Apr 1 - Oct 31 2026 (214 days; 206 with orders; the 8 days
  without orders are all Mondays in April and October).
- 15 dishes, 4,548 orders, 15,733 covers, 33,144 portions, EUR 435,750.50 revenue at list price.
- Tables (Italian names kept): piatti = dishes, ricette = recipes,
  ingredienti = ingredients, ordini = orders, righe_ordine = order lines,
  acquisti = purchases, fornitori = suppliers, sprechi = waste records.

| Table | Meaning | Columns |
|---|---|---|
| `piatti` | dishes | `piatto_id` (PK), `nome`, `categoria`, `prezzo` (menu price, EUR) |
| `ingredienti` | ingredients | `ingrediente_id` (PK), `nome`, `categoria`, `unita` (unit of measure), `costo_unitario` (EUR per unit), `fornitore_id`, `durata_giorni` (shelf life) |
| `ricette` | recipes | `piatto_id`, `ingrediente_id` (composite PK), `quantita_per_porzione` (gross quantity per portion, in `ingredienti.unita`) |
| `ordini` | orders | `ordine_id` (PK), `data`, `ora`, `coperti` (covers), `turno` (pranzo = lunch, cena = dinner) |
| `righe_ordine` | order lines | `riga_id` (PK), `ordine_id`, `piatto_id`, `quantita` (portions) |
| `fornitori` | suppliers (not used) | `fornitore_id` (PK), `nome`, `categoria` |
| `acquisti` | purchases (not used) | `acquisto_id` (PK), `data`, `ingrediente_id`, `fornitore_id`, `quantita`, `prezzo_unitario` |
| `sprechi` | waste (not used) | `spreco_id` (PK), `data`, `ingrediente_id`, `quantita`, `causa` |

Relationships (not enforced by foreign keys): `ricette` -> `piatti` and
`ingredienti`; `righe_ordine` -> `ordini` and `piatti`; `ingredienti` ->
`fornitori`; `acquisti` and `sprechi` -> `ingredienti`.
- acquisti, fornitori and sprechi are loaded but not used in this analysis.

## Method
- Quantities: `ricette.quantita_per_porzione` is the **gross** quantity per
  portion, i.e. the amount purchased before trimming and cooking losses,
  expressed in the unit stored in `ingredienti.unita` (l, kg, pz = pieces).
  `ingredienti.costo_unitario` is the price per one of those units. Yield
  losses are therefore built into the recipe quantities, with no separate
  yield factor. Example: sea bass costs EUR 16.00 per kg (ingredienti); the
  recipe for Spigola al forno uses 0.350 kg per portion (gross weight), i.e.
  EUR 5.60 of the EUR 6.00 cost per portion.
- Cost per portion = sum over the dish's ingredients of
  `quantita_per_porzione x costo_unitario`.
- Each ingredient has a single fixed price for the whole period; purchase
  prices in `acquisti` and the waste records in `sprechi` are not used.
  Only ingredients listed in a recipe are costed; oil, salt and spices are 
  included as recipe ingredients.
- Margin per portion = menu price - ingredient cost (no labour or overheads).
- Menu engineering: a dish is "popular" if its sales share is at least 70%
  of an equal share (4.67%); "high margin" if its margin per portion is at
  or above the sales-weighted average (EUR 10.15).
- Covers per open day, Mondays excluded (184 days); shift mix computed
  on summed covers.
- Views, not tables, so results update when the data change.

## Key findings
1. 8 Stars, 6 Plowhorses, 1 Puzzle (beef tagliata), 0 Dogs. The six
   Plowhorses are the six cheapest dishes (<= EUR 11).
2. Margin per portion and sales are essentially uncorrelated (r = -0.13, n = 15).
3. Covers per open day peak in August (149.8), 5.9x April (25.6); the curve is asymmetric (Sep 87.7 > Jun 73.3).
4. Saturday averages 100.8 covers, 1.9x Tuesday (53.1) (not adjusted for seasonality).
5. Dinner is 68-72% of covers in every month; Thursday is higher (74.9%
   vs 67-70%) (not formally tested).

## Limitations
- Synthetic data: patterns reflect how the data were generated, not a real restaurant.
- Revenue at menu list price (no discounts or complimentary meals).
- Menu prices include VAT, which is not deducted, so revenue and margins are gross of VAT and food cost % is understated.
- Food cost covers ingredients only.
- Margin in euros favours expensive dishes; cheap dishes are not necessarily less efficient in % terms.
- 3 lunch shifts have no orders (Apr 7, 28, 29); no published figure uses per-shift averages.
- No inventory, supplier or waste analysis.
- Dashboard is a Tableau Public snapshot, not a live connection.
- Seasonality and the weekend uplift were requested from the generator, so findings 3-4 show that the method recovers known patterns, not that a real restaurant behaves this way.

## How to reproduce
Tested on PostgreSQL (PostgreSQL 18.1 on x86_64-windows, compiled by msvc-19.44.35221, 64-bit).
1. Create a database and run sql/01_create_tables.sql.
2. Import the CSVs in data/ with pgAdmin (Import/Export Data: CSV, header on,
   delimiter (,), UTF-8), any order (no foreign keys are declared).
3. Run sql/02 to sql/07 in order.
4. Run sql/08_checks.sql: all 24 rows should read OK. sql/09 should return 3 rows.
