# Power BI Dashboard — Build Guide

A `.pbix` file is a proprietary binary format that can only be created inside the Power BI
Desktop application itself, so it isn't something that can be generated outside of it. A fully
built, interactive equivalent is already included in this repo as `dashboard/index.html` (see
the screenshots in the main README) — open it in any browser, no installation required.

This guide gives you everything needed to build the *same* dashboard natively in Power BI
Desktop in under an hour, if that's the deliverable you need for a specific application: the
data model, every DAX measure, and the exact page/visual layout described in the project plan.

## 1. Load the data

Power BI Desktop → **Get Data → Text/CSV** → import all three files from `/data`:
- `customers_clean.csv`
- `orders_clean.csv`
- `marketing_clean.csv`

## 2. Data model relationships

| From | Column | To | Column | Cardinality |
|---|---|---|---|---|
| orders_clean | Customer_ID | customers_clean | Customer_ID | Many-to-1 |

`marketing_clean` has no direct key to orders/customers in this dataset (campaigns aren't
tagged to individual orders) — it's used as a standalone table for the Marketing Analytics
page, joined only via the shared `Acquisition_Channel` field.

## 3. Recommended calculated columns (add in Power Query or DAX)

```DAX
Net_Revenue = orders_clean[Quantity] * orders_clean[Unit_Price] * (1 - orders_clean[Discount]) - orders_clean[Shipping_Cost]

Order_Month = FORMAT(orders_clean[Order_Date], "YYYY-MM")
```

## 4. Core DAX measures

```DAX
Total Revenue =
CALCULATE(
    SUM(orders_clean[Net_Revenue]),
    orders_clean[Order_Status] <> "Cancelled"
)

Total Orders =
CALCULATE(
    DISTINCTCOUNT(orders_clean[Order_ID]),
    orders_clean[Order_Status] <> "Cancelled"
)

Total Customers = DISTINCTCOUNT(customers_clean[Customer_ID])

Average Order Value = DIVIDE([Total Revenue], [Total Orders])

Total Cost =
SUMX(orders_clean, orders_clean[Shipping_Cost]) + SUM(marketing_clean[Campaign_Cost])

Net Profit = [Total Revenue] - [Total Cost]

Return Rate % =
DIVIDE(
    CALCULATE(COUNTROWS(orders_clean), orders_clean[Return_Status] = "Returned"),
    COUNTROWS(orders_clean)
)

Average Delivery Time =
CALCULATE(AVERAGE(orders_clean[Delivery_Time_Days]), orders_clean[Order_Status] <> "Cancelled")

Repeat Customers =
CALCULATE(
    DISTINCTCOUNT(orders_clean[Customer_ID]),
    FILTER(
        VALUES(orders_clean[Customer_ID]),
        CALCULATE(DISTINCTCOUNT(orders_clean[Order_ID])) >= 2
    )
)

Repeat Purchase Rate % =
DIVIDE([Repeat Customers], DISTINCTCOUNT(orders_clean[Customer_ID]))

Monthly Revenue Growth % =
VAR CurrMonth = [Total Revenue]
VAR PrevMonth = CALCULATE([Total Revenue], DATEADD(orders_clean[Order_Date], -1, MONTH))
RETURN DIVIDE(CurrMonth - PrevMonth, PrevMonth)

CLV (Avg) = DIVIDE([Total Revenue], [Total Customers])

Campaign ROI % =
DIVIDE(
    SUMX(marketing_clean, marketing_clean[Conversions] * [Average Order Value]) - SUM(marketing_clean[Campaign_Cost]),
    SUM(marketing_clean[Campaign_Cost])
)

Conversion Rate % = DIVIDE(SUM(marketing_clean[Conversions]), SUM(marketing_clean[Clicks]))

Cost per Acquisition = DIVIDE(SUM(marketing_clean[Campaign_Cost]), SUM(marketing_clean[Conversions]))

Average Rating = AVERAGE(orders_clean[Rating])
```

## 5. Page-by-page build

### Page 1 — Executive Summary
- KPI cards: Total Revenue, Total Orders, Total Customers, Net Profit, AOV, Return Rate
- Line chart: Revenue Trend by month
- Line chart: Profit Trend by month (`[Total Revenue] - [Total Cost]` by month)
- Slicers: Date range, Customer Segment, Country

### Page 2 — Customer Analytics
- Donut chart: Customers by `Customer_Segment`
- Bar chart: Age distribution (bucket `Age` into bins: 18-24, 25-34, 35-44, 45-54, 55+)
- Donut chart: Gender split
- Table: Top 20 customers by `[Total Revenue]` (sorted, with Customer_ID, Segment, Loyalty_Status)
- Card: `[CLV (Avg)]`
- Bar chart: Repeat vs. one-time customers (use `Repeat Customers` measure vs. Total Customers)

### Page 3 — Sales Analytics
- Bar chart: Revenue by Category
- Bar chart: Revenue by Brand (top 15)
- Filled map or bar chart: Revenue by City/Country
- Line chart: Monthly Trend (Revenue + Orders, dual axis)
- Scatter/bar: Discount band (bucketed) vs. average margin

### Page 4 — Marketing Analytics
- Bar chart: `[Campaign ROI %]` by Campaign_Name
- KPI cards: `[Conversion Rate %]`, `[Cost per Acquisition]`
- Bar chart: Revenue by Acquisition_Channel (from customers_clean, joined conceptually — use
  a disconnected table or bridge table if you want a live filter between marketing and orders)
- Funnel visual: Impressions → Clicks → Conversions

### Page 5 — Operations Dashboard
- Line/bar: `[Average Delivery Time]` by month
- Bar chart: `[Return Rate %]` by Category
- Histogram: `[Average Rating]` distribution
- Donut: Order_Status breakdown (Delivered / Cancelled / Returned / Processing)

## 6. Suggested visual polish
- Use a consistent 2–3 color palette (e.g. navy `#2563eb`, amber `#f59e0b`, slate gray backgrounds)
- Add drill-through from Executive Summary cards to the relevant detail page
- Add a top-of-page slicer bar synced across all pages (Date, Segment, Country)
- Export each finished page as PNG into `/images` (e.g. `dashboard_executive_summary.png`) for the README

## 7. What to include as screenshots in this repo
Once built, export at minimum:
- `images/dashboard_executive_summary.png`
- `images/dashboard_customer_analytics.png`
- `images/dashboard_sales_analytics.png`

These get embedded directly in the main `README.md` so recruiters can see the dashboard
without opening Power BI.
