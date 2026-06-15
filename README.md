# Pharmaceutical Sales Analysis & Dashboard

An end-to-end data analysis project on **6 years of daily pharmaceutical sales (2014–2019)**, covering 8 drug categories. The data was cleaned and analyzed in **MySQL**, then visualized in an interactive **Power BI** dashboard.

## Project Overview

This project takes raw daily pharmaceutical sales data, cleans and explores it with SQL, and presents the key business insights in an interactive dashboard. It demonstrates a typical analyst workflow: **database → cleaning → analysis → visualization.**

- **Dataset:** 2,106 rows of daily sales, 2014–2019
- **Drug categories (8):** M01AB, M01AE, N02BA, N02BE, N05B, N05C, R03, R06
- **Tools:** MySQL (cleaning + analysis), Power BI (dashboard)

## What I Did

### 1. Data Cleaning & Quality Checks (MySQL)
- Converted the raw text date column into a proper `DATE` type using `STR_TO_DATE`
- Checked the daily date sequence for gaps using a **window function** (`LAG`)
- Checked every drug column for **NULL, zero, and negative** values
- Investigated the sparse `N05C` category (high percentage of zero-sales days)
- Verified there were no duplicate dates
- Calculated summary statistics (min, max, average, standard deviation) per drug

All queries are in [`pharma_analysis.sql`](pharma_analysis.sql).

### 2. Interactive Dashboard (Power BI)
Built a one-page dashboard with:
- **KPI card** – total sales across all categories
- **Sales trend over time** – line chart by year
- **Sales by drug category** – bar chart (sorted)
- **Seasonal pattern** – sales by month
- **Year slicer** – filters the whole dashboard interactively

To prepare the data for the category and seasonal charts, I **unpivoted** the 8 drug columns into a tidy `Drug` / `Sales` structure.

## Key Insights

- **N02BE is the dominant category**, accounting for the large majority of total sales (~63K) — far ahead of the second category, N05B (~18K).
- **N05C is negligible**, with many zero-sales days — consistent with what the SQL quality checks revealed.
- **Clear seasonality:** sales are higher in the winter months and dip in the summer (months 6–8), which is relevant for inventory planning.
- **N02BE peaked in 2016** (~13.5K) and gradually declined toward 2019.

## Dashboard Preview

![Dashboard](dashboard.png)

## Files

| File | Description |
|------|-------------|
| `pharma_analysis.sql` | All MySQL cleaning and analysis queries |
| `pharma_data.csv` | Cleaned dataset exported from MySQL (Power BI source) |
| `Pharma_Sales_Dashboard.pbix` | Power BI dashboard file |
| `dashboard.png` | Dashboard screenshot |

## Tech Stack

- **MySQL** – data cleaning, quality checks, analysis (joins, window functions, aggregations)
- **Power BI** – data transformation (unpivot), interactive dashboard

## Future Work

- Add a **Python time-series forecasting** layer (e.g., predicting future N02BE sales from the 6-year history) to extend this from descriptive analytics into predictive analytics.
- Connect Power BI directly to MySQL (live connection) instead of a CSV export.

---

*Built as part of my data analyst / data science portfolio.*
