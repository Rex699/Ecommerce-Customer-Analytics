# E-commerce Customer Analytics & Business Intelligence Dashboard

An end-to-end analytics project analyzing customer behavior, revenue drivers, and retention
for a synthetic e-commerce business — built to mirror the workflow of a real business/data
analyst engagement: **SQL → Python → Power BI → business recommendations.**

## Business Problem

An e-commerce company wants to understand customer behavior, improve retention, increase
revenue, and optimize marketing campaigns using transaction data.

## Objective

Analyze customer purchasing behavior across 35,000 orders and 9,000 customers and deliver
actionable, data-backed business recommendations.

## Tools Used

`SQL` · `Python (Pandas, NumPy, Matplotlib, Seaborn)` · `Power BI` · `Excel-compatible CSVs` · `GitHub`

## Repository Structure

```
Ecommerce-Customer-Analytics/
│
├── data/
│   ├── customers.csv / customers_clean.csv
│   ├── orders.csv / orders_clean.csv
│   ├── marketing.csv / marketing_clean.csv
│   └── rfm_segments.csv
│
├── sql/
│   ├── schema.sql          # Table definitions, indexes, revenue view
│   └── analysis.sql        # 13 business analysis queries
│
├── python/
│   ├── data_cleaning.ipynb # Validation, type fixes, outliers, feature engineering
│   ├── eda.ipynb           # KPIs, trends, category/segment/demographic analysis
│   └── rfm_analysis.ipynb  # RFM segmentation, cohort retention, early-adopter analysis
│
├── dashboard/
│   └── PowerBI_Build_Guide.md   # DAX measures + page-by-page build instructions
│
├── images/                 # All charts exported from the notebooks
│
├── BUSINESS_INSIGHTS.md    # Data-backed findings & recommendations
└── README.md
```

## Dataset

Synthetic but behaviorally realistic — built so that patterns actually exist in the data rather
than being random noise (e.g., Premium customers get smaller discounts, Electronics has a higher
return rate, slower delivery correlates with lower ratings).

| Table | Rows | Description |
|---|---|---|
| `customers` | 9,000 | Demographics, segment, acquisition channel, loyalty tier |
| `orders` | 35,000 | Line-item orders: category, brand, pricing, discount, delivery, rating, returns |
| `marketing` | 60 | Campaign-level spend, impressions, clicks, conversions |

## Headline KPIs

| KPI | Value |
|---|---|
| Total Revenue | $9.74M |
| Total Orders | 29,979 (fulfilled) |
| Total Customers | 9,000 |
| Average Order Value | $324.92 |
| Return Rate | 19.1% |
| Avg. Delivery Time | 4.5 days |
| Repeat Purchase Rate | ~81% |

## Analysis Workflow

**1. SQL (`/sql`)** — schema design, top customers, monthly trends, repeat-customer rate,
category revenue, return analysis, segmentation, channel performance, top products, AOV, CLV,
retention rate, payment distribution, top cities.

**2. Python (`/python`)** — data cleaning & validation, full EDA with visualizations, RFM
customer segmentation, monthly cohort retention heatmap, early-adopter vs. repeat-purchase
analysis, and a simple revenue forecast baseline.

**3. Dashboard (`/dashboard`)** — a live, interactive 5-page BI dashboard (`dashboard/index.html`,
built with real project data) covering Executive Summary, Customer Analytics, Sales Analytics,
Marketing Analytics, and Operations. A full Power BI build guide (`PowerBI_Build_Guide.md`) is
also included with every DAX measure and page layout, for anyone who wants the same dashboard
natively in Power BI Desktop.

**Open `dashboard/index.html` directly in any browser** — or enable **GitHub Pages** on this repo
(Settings → Pages → deploy from `main` / `/dashboard`) to get a shareable live link for your resume.

### Dashboard Preview

| Executive Summary | Customer Analytics |
|---|---|
| ![Executive Summary](images/dashboard_executive_summary.png) | ![Customer Analytics](images/dashboard_customer_analytics.png) |

| Sales Analytics | Marketing Analytics |
|---|---|
| ![Sales Analytics](images/dashboard_sales_analytics.png) | ![Marketing Analytics](images/dashboard_marketing_analytics.png) |

| Operations |
|---|
| ![Operations](images/dashboard_operations.png) |

## Key Business Insights

See [`BUSINESS_INSIGHTS.md`](./BUSINESS_INSIGHTS.md) for the full write-up. Highlights:

- **Premium customers (~18% of the base) generate 43% of total revenue.**
- **Electronics is the top revenue category but also has the highest return rate (~22%).**
- **Discounts above 30% cut margin roughly in half** compared to low/no-discount orders.
- **Delivery time and customer rating are inversely related** — slower shipping, lower ratings.
- **Customers who order within 30 days of signup are meaningfully more likely to become repeat buyers.**

## How to Reproduce

```bash
# 1. Clone the repo
git clone https://github.com/<your-username>/Ecommerce-Customer-Analytics.git
cd Ecommerce-Customer-Analytics

# 2. Set up SQL (any PostgreSQL-compatible engine, or DuckDB for a local file-based option)
psql -f sql/schema.sql
psql -f sql/analysis.sql

# 3. Run the Python analysis
pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook python/data_cleaning.ipynb   # run first — produces *_clean.csv
jupyter notebook python/eda.ipynb
jupyter notebook python/rfm_analysis.ipynb

# 4. Build the Power BI dashboard
# Open Power BI Desktop and follow dashboard/PowerBI_Build_Guide.md
```

## Author's Note

This project was built end-to-end (synthetic data generation → SQL → Python → dashboard design →
business recommendations) to demonstrate the full analytics lifecycle expected in Data Analyst,
Business Intelligence, and Analytics Consulting roles at retail, e-commerce, and Big 4 / GCC firms.
