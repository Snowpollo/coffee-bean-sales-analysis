# Coffee Bean Sales Analysis

End-to-end analysis of an online coffee bean retailer's orders (Jan 2019 – Aug 2022):
data cleaning in Python, analysis in PostgreSQL, and a two-page Power BI dashboard.

![Dashboard overview](images/dashboard_overview.png.png)

## Business questions
1. Which coffee types and roasts drive revenue and profit?
2. How has revenue changed over time?
3. Which countries bring in the most revenue?
4. Do loyalty card holders spend more or buy more often?
5. How many customers come back, and who are the top customers?
6. Which bag sizes generate the most revenue?

## Data
- Source: [name where the dataset came from]
- 3 tables: orders (1,000 lines, 957 orders), customers (1,000), products (48)
- Customers in the US, Ireland and the UK
- The dataset has no time of day, so intraday patterns could not be analysed
- Profit appears to be a fixed percentage per coffee type, and units sold are
  almost equal across bag sizes, which suggests simulated data

## Tools
Python (pandas, SciPy, matplotlib) · PostgreSQL · Power BI (DAX) · Git

## Process
1. **Cleaning (Python):** dropped 8 empty lookup columns left over from the Excel version,
   restored 25 US postcodes that had lost their leading zero, standardised column names,
   expanded coffee and roast codes. See `notebooks/01_data_cleaning.ipynb`.
2. **Database (PostgreSQL):** three tables with primary and foreign keys. A surrogate key
   is used on orders because neither order_id nor order_id + product_id is unique.
   See `sql/01_create_tables.sql`.
3. **Analysis (SQL):** CTEs, window functions (LAG, running totals, RANK), a joined view.
   See `sql/02_analysis.sql`.
4. **Statistics (Python):** tested the loyalty card findings. See `notebooks/02_analysis.ipynb`.
5. **Dashboard (Power BI):** star schema with a date table and DAX measures.

![Data model](images/data_model.png.png)

## Key findings
- Total revenue $45,134 and profit $4,520, a margin of about 10%.
- Liberica earns 27% of revenue but 35% of profit (13% margin); Robusta earns 20% of
  revenue but only 12% of profit (6% margin).
- Revenue is flat to slightly down: January–July revenue fell about 7% from 2019 to 2022.
  Monthly revenue is volatile with no clear seasonality.
- 97% of customers bought only once. The 25 repeat customers spend about 3x more each.
- Loyalty card holders show no higher repeat rate (2.9% vs 2.6%, p = 0.84) and a lower
  median order ($28.60 vs $33.75, p = 0.014), though the difference in average order
  value is not statistically significant (p = 0.16).
- The 2.5 kg bag generates 53% of revenue.
- The US provides 79% of revenue, in line with its share of customers.

## Recommendations
- Focus on getting first-time buyers to return (follow-up offers, subscriptions),
  since repeat buyers are worth about 3x more.
- Review the loyalty programme, which shows no effect on repeat buying.
- Prioritise Liberica in promotion, and review pricing or costs for Robusta.

## Limitations
- 2022 covers January to August only; comparisons use the same months in each year.
- Profit margins look rule-based, so profit analysis is indicative only.
- Low order counts per month make monthly changes noisy.

## Folder structure
data/ · notebooks/ · sql/ · dashboard/ · images/ · excel-version/

## Dashboard
![Customers and products](images/dashboard_customers.png.png)