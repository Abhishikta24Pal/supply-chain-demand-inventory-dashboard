# Supply Chain Demand & Inventory Analytics Dashboard

A Power BI project that looks at demand, stock levels and forecast accuracy across five warehouses. It flags products that are running short, overstocked or sitting on the shelf too long, and compares the forecast with actual sales.

I built it to practise the full analyst workflow, from messy data to clear recommendations.
Along with Power BI, I have practiced on the same dataset in BigQuery and Tableau

![Overview](docs/01_OVERVIEW.png)

## Key findings

- **85% of the stock value (₹1.12 crore) sits in 59 product-warehouse combinations** that hold more than 90 days of sales.
- **78 combinations (26%) are out of stock** but still have demand. Another 62 are at risk of running short.
- **24 combinations have had no delivery for 90+ days**, worth ₹15.3 lakh. Almost all of them are also in excess.
- **Forecast accuracy is 71.3%.** Electronics is forecast 18% too high and Grocery 5.6% too low.
- **The forecast is getting worse over time:** MAPE rose from about 36% (Jan 2025) to about 79% (Oct 2026).

Full write-up with recommendations: [Insights and Recommendations (PDF)](docs/Analytics.pdf)

## Dashboard pages

| Inventory Alerts | Alert Details |
|---|---|
| ![Inventory Alerts](docs/02_INVENTORY_ALERTS.png) | ![Alert Details](docs/03_ALERT_DETAILS.png) |

| Forecast Accuracy | Data Model |
|---|---|
| ![Forecast Accuracy](docs/04_FORECAST_ACCURACY.png) | ![Data Model](docs/00_DATA_MODEL.png) |

## About the data

The data is **synthetic**. Real supply chain data is confidential, so I wrote a Python script that generates 22 months of sales, inventory and forecast data (Jan 2025 to Oct 2026) for 60 products across 5 warehouses (about 76,500 rows).

I deliberately built in problems such as duplicates, missing values, inconsistent text and impossible values, so I could practise real cleaning. I also built in stockouts, overstock and slow-moving items so the dashboard had patterns to find. The numbers are made up, so the findings do not describe a real business. The method is what matters.

## Tools

- **Python:** generates the dataset
- **SQL (SQLite):** profiles the data and cleans it
- **Power Query:** sets data types, fills gaps and adds columns
- **Power BI and DAX:** data model, measures and the dashboard

Additional Used:
- **BigQuery:** the same cleaned data loaded into a cloud warehouse, with SQL queries reproducing key metrics
- **Tableau:** Created dashboard "Forecast Accuracy: Supply Chain Analytics"


## How it works

1. **Profile** the raw data with SQL to count each problem (`sql/01_data_profiling.sql`)
2. **Clean** it with SQL into new tables and export them to CSV (`sql/02_data_cleaning.sql`)
3. **Shape** it in Power Query (data types, filling missing dates, inventory age, revenue)
4. **Model** it as a star schema: three dimension tables (product, warehouse, date) and three fact tables (sales, inventory, forecast)
5. **Measure** it with DAX, then build the dashboard

### What I cleaned

| Problem found | Count | What I did |
|---|---|---|
| Duplicate sales rows | 934 | Kept one row per sale ID |
| Product IDs with wrong case or spaces | 2,167 | Standardised (192 variants became 60 products) |
| Missing quantity or warehouse in sales | 312 + 309 | Removed, because they cannot be estimated reliably |
| Negative quantities or stock | 186 sales, 47 stock | Treated as sign errors and made positive |
| Extreme quantities (over 1,000 units) | 3 | Removed as typos |
| Messy category names | 10 spellings, 6 real categories | Standardised |
| One product filed in the wrong category | 1 | Moved to the correct category |
| Missing unit cost | 2 | Filled with the category average |
| Duplicate inventory and forecast rows | 20 + 20 | Kept one per month, product and warehouse |
| Missing forecast values | 33 | Removed |
| Missing last-received dates | 33 | Filled from the previous month for the same product and warehouse |

### Key measures

| Measure | What it tells you |
|---|---|
| Stock Units / Stock Value | Stock at the latest snapshot (not added up across months) |
| Inventory Turnover | Cost of goods sold divided by average inventory value, scaled to a year |
| MAE | Average miss in units between forecast and actual |
| MAPE | Average miss as a percentage |
| WAPE | Total miss divided by total actual sales (fairer for low-volume products) |
| Forecast Bias % | Positive means forecast too high, negative means too low |
| Shortage / Excess / Aged flags | Per product and warehouse, based on the rules below |

### Alert rules (my assumptions)

- **Shortage risk:** stock is lower than average daily sales multiplied by the supplier's delivery time
- **Stockout:** zero stock but sales in the last 90 days
- **Excess:** more than 90 days of stock
- **Aged:** more than 90 days since the last delivery

Daily sales is the average of the last 90 days. Seasonality is ignored. Negative values are treated as entry errors, which I would normally confirm with the data owner.

## Extra: 

## BigQuery:
I also loaded the cleaned CSVs into Google BigQuery (free sandbox) and wrote three queries in `sql/03_bigquery_queries.sql`: sales by category, forecast accuracy by category (MAE, MAPE, bias) and month-over-month demand using a window function. The results match the Power BI dashboard.

## Tableau:
Tableau Public version of the forecast accuracy views: 
https://public.tableau.com/views/SupplyChainForecastAccuracy/ForecastAccuracySupplyChainAnalytics?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link


![BigQuery results](docs/05_bigquery_results.png)

To try it: create a dataset called `supply_chain`, upload the five CSVs from `data/clean/` as tables with the same names (schema auto-detect), then run the queries.

## Project structure

```
├── python/      data generator script
├── data/
│   ├── supply_chain_data/   raw generated data (CSV and SQLite database)
│   └── clean/               cleaned tables used by Power BI
├── sql/         profiling, cleaning queries and BigQuery queries
├── powerbi/     Power BI report file (.pbix)
└── docs/        screenshots and the insights PDF
```

## Run it yourself

1. `pip install pandas numpy`
2. `python python/generate_supply_chain_data.py` creates the raw data
3. Open `supply_chain.db` in DB Browser for SQLite and run `sql/01_data_profiling.sql`, then `sql/02_data_cleaning.sql`
4. Export the five `clean_` tables as CSV into `data/clean/`
5. Open `powerbi/Supply_Chain_Dashboard.pbix` in Power BI Desktop. Go to **Home → Transform data**, select the `DataFolder` query and change its path to the full path of your `data/clean/` folder. Then click **Close & Apply**.

## Author

Abhishikta Pal