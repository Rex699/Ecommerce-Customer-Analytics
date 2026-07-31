# Business Insights & Recommendations

All figures below are computed directly from the cleaned dataset (see `/python` notebooks and
`/sql/analysis.sql` for full reproducibility). Revenue figures are **net revenue** (post-discount,
post-shipping-cost, excluding cancelled orders).

## Headline numbers

| KPI | Value |
|---|---|
| Total Revenue | $9,740,829 |
| Total Orders | 29,979 |
| Total Customers | 9,000 |
| Average Order Value | $324.92 |
| Return Rate | 19.1% |
| Average Delivery Time | 4.5 days |
| Repeat Purchase Rate | ~81% of purchasing customers ordered more than once |

## Key Findings

**1. Premium customers are ~18% of the base but generate 43% of revenue.**
Regular and Premium segments together account for nearly 88% of total revenue, while Budget
customers — the largest group by discount sensitivity — contribute just 12%.
*Recommendation:* prioritize retention programs (loyalty perks, early access) for Premium/Regular
tiers rather than spreading retention budget evenly across all segments.

**2. Electronics drives the most revenue — and the most returns.**
Electronics leads all categories in net revenue but also has the highest return rate (~22%),
noticeably above categories like Books (~15%) and Grocery (~16%).
*Recommendation:* investigate Electronics-specific return drivers (sizing/fit isn't the issue here,
so likely product-quality or expectation mismatch) before scaling paid promotion of this category further.

**3. Heavy discounting compresses margin sharply.**
Margin proxy (net revenue ÷ gross sale value) drops from ~83% on orders with 0–10% discount to
just ~35% on orders with 40%+ discount — a clear, close-to-linear decline.
*Recommendation:* cap blanket discounting above ~30% except for clearly identified clearance/dead-stock SKUs.

**4. Delivery speed and customer satisfaction are directly linked.**
Average rating declines as delivery time increases, consistent across the delivery-time range in the data.
*Recommendation:* treat delivery time as a lever for CSAT, not just a logistics cost metric — faster
shipping tiers may pay for themselves through retention and rating-driven conversion.

**5. Acquisition channel quality varies more than expected.**
Revenue per customer ranges from ~$1,165 (Paid Ads) down to ~$1,025 (Organic Search), with Social
Media, Referral, Direct, and Email clustered closely in between (~$1,050–$1,090). Paid Ads customers
are currently the highest-value acquisition channel by this metric — note this should be weighed
against acquisition *cost* per channel (available in `marketing.csv`) before reallocating spend, since
revenue per customer alone doesn't capture CAC.
*Recommendation:* pair this with `Cost per Acquisition` from the marketing table to compute true ROI
per channel, not just revenue per customer.

**6. Early engagement predicts loyalty.**
Customers who place their first order within 30 days of signing up show a materially higher
repeat-purchase rate than customers who wait longer to make their first purchase (see `rfm_analysis.ipynb`,
section 6, for the exact split on this dataset).
*Recommendation:* invest in a structured first-30-day onboarding flow (welcome offer, curated
recommendations, abandoned-signup nudges).

**7. RFM segmentation reveals concentrated value in "Champions" and "Loyal Customers."**
These two segments are a minority of the customer base but account for a disproportionate share
of total monetary value (see `rfm_analysis.ipynb` for exact segment sizes and revenue splits).
*Recommendation:* build a targeted win-back campaign for the "At Risk" segment before they slide
into "Lost" — they still have meaningful historical spend.

## Caveats

This is a **synthetic dataset** built to be internally consistent and behaviorally realistic
(segment → discount sensitivity → return rate → rating, etc.), not real transactional data. It's
designed to support a believable, defensible end-to-end analytics narrative for a portfolio —
treat the specific magnitudes as illustrative rather than as real market benchmarks.
