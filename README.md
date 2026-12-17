# FunnelIQ — E-Commerce Conversion Funnel & Revenue Analysis

End-to-end e-commerce funnel analysis covering data cleaning in **Excel**, validation and segmentation in **MySQL**, interactive KPI dashboarding in **Power BI**, and an executive report with prioritized revenue recommendations.

![FunnelIQ Dashboard Overview](C:\Users\Shubham\OneDrive\Desktop\saurabh\FunnelIQ_Project\PowerBI\dashboard_overview.png)

## Project Scope & Headline KPIs

* **Period:** May 1 – October 31, 2026
* **Dataset:** 5,000 raw rows → **4,975 cleaned events** (25 duplicates removed)
* **Scale:** 2,205 sessions | 1,072 unique visitors

| Metric | Value |
| :--- | :---: |
| Total Sessions | 2,205 |
| Total Orders | 116 |
| Total Revenue | \$27,357.61 |
| Purchase Conversion Rate | 5.26% |
| Average Order Value (AOV) | \$235.84 |
| Revenue Per Session (RPS) | \$12.41 |

## Funnel Breakdown (Unique Sessions)

| Stage | Sessions | % of Previous Stage | Drop-Off |
| :--- | :---: | :---: | :---: |
| `session_start` | 2,205 | — | — |
| `view_item` | 1,826 | 82.81% | 17.19% (379 lost) |
| `add_to_cart` | 565 | 30.94% | **69.06% (1,261 lost)** |
| `begin_checkout` | 263 | 46.55% | 53.45% (302 lost) |
| `purchase` | 116 | 44.11% | 55.89% (147 lost) |

## Key Findings

1. **Product-to-cart is the largest leak:** `view_item → add_to_cart` loses **1,261 sessions (69.06%)**—more than **8×** the sessions lost during checkout (147).
2. **Mobile drives volume, Desktop converts at \~2× the rate:** Mobile brings **70.57%** of sessions (1,556) and **59.43%** of revenue (\$16,259.09), but converts at **4.24%** (\$10.45 RPS) vs. Desktop's **8.54%** (\$19.09 RPS). Inside checkout, Mobile drops **61.63%** of shoppers (172 → 66; 106 of the 147 abandoned checkouts), despite a higher AOV (\$246.35 vs. \$223.58).
3. **Channel efficiency ≠ traffic volume:** Organic Search (\$7,190.11; 558 sessions) and Paid Search (\$6,891.83; 537 sessions) lead total revenue, while **Referral** leads efficiency (**6.71%** CVR, **\$19.36** RPS, \$288.71 AOV). **Social** trails (**3.51%** CVR, \$9.42 RPS), pulled down by `Social_Retargeting` (3.03% CVR, \$7.71 RPS).
4. **Category journeys diverge:** **Groceries** leads revenue (\$6,120.07; 7.40% view-to-purchase), **Electronics** stalls at add-to-cart (26.07%; 79/303) yet generates \$5,028.77, and **Fitness** adds to cart well (32.76%; 95/290) but finishes weakest (\$3,016.46; 5.17% view-to-purchase).
5. **September peaked before an October dip on steady traffic:** **September 2026** hit 26 orders (6.86% CVR, \$5,862.53; 379 sessions) before **October 2026** dropped to 17 orders (4.43% CVR, \$4,005.98; 384 sessions).

## Prioritized Recommendations (6-Month Illustrative Impact)

*Projections assume downstream rates hold constant; do not sum rows directly because Mobile users overlap with product-page traffic.*

| Priority | Action | Target Shift | Est. 6-Month Impact |
| :--- | :--- | :--- | :--- |
| **High** | Redesign product pages (shipping/returns clarity, trust cues, sticky Add-to-Cart, Electronics bundles) | +3 pts `view_item → add_to_cart` (30.94% → 33.94%) | \~55 extra carts → \~11 orders (\~\$2,650) |
| **High** | Streamline Mobile checkout (guest/express pay, autofill, speed audit) | +1 pt Mobile CVR (4.24% → 5.24%) | \~15–16 orders (\~\$3,833) |
| **Medium** | Audit/pause weak `Social_Retargeting` and test shifting \~50% (\~82 sessions) toward `Search_Brand` or `Referral` | \$7.71 → \$13.96–\$19.36 RPS | \~\$513–\$955 (requires ad-spend data for ROI) |

## Data Cleaning & Limitations

* Removed **25 duplicate rows** (5,000 → 4,975) and logged steps in Excel (`Cleaning_Log`).
* Converted blank numeric cells to true SQL `NULL` values, trimmed whitespace, and standardized casing on `traffic_source` and `marketing_campaign`.
* Backfilled **4 blank-device orders (\$708.03)** at the session level (leaving 6 zero-order sessions labeled `Unknown`).
* **Limitations:** No ad-spend/CAC data (ROI/ROAS cannot be measured directly); 6-month window limits seasonality claims; smaller segments (e.g., `Tablet`: 5 orders, `Referral`: 11 orders) carry higher variance.

## Tools & Repository Structure

**Stack:** Microsoft Excel · MySQL · Power BI (Power Query & DAX)

```text
FunnelIQ-Project/
├── data/
│   ├── raw_website_events.csv
│   └── cleaned_website_events_final.csv
├── excel/
│   └── FunnelIQ_Cleaning_Workbook.xlsx
├── sql/
│   └── funnel_analysis.sql
├── powerbi/
│   ├── FunnelIQ_Dashboard.pbix
│   └── dashboard_overview.png
├── report/
│   └── FunnelIQ_Analysis.pdf
├── README.md
└── AI_USAGE.md
```

## Author

**Saurabh Saroj** — December 2026