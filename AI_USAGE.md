# AI Usage Disclosure

This document outlines how AI assistance was used during the FunnelIQ E-Commerce Funnel Analysis project and how outputs were independently verified.

## Where AI Was Used

* **Data Cleaning Guidance:** Reviewing duplicate-removal workflow, `NULL` handling for blank numeric exports, and session-level device backfill logic.
* **SQL & DAX Support:** Debugging MySQL query syntax, Power Query step ordering (`Replaced Value` before `Changed Type`), and DAX measure formatting (`CALCULATE`, `DISTINCTCOUNT`, `DIVIDE`).
* **Dashboard & Report Structuring:** Layout suggestions, report outlining, and editing wording for `README.md`, `FunnelIQ_Analysis.pdf`, and project documentation.

## Human Verification & Ownership

* Executed all cleaning steps in Excel and verified raw vs. cleaned row counts (5,000 → 4,975; 25 duplicates removed).
* Imported, queried, and validated outputs directly in MySQL, including checking edge cases such as blank `device_type` rows and session-level denominator alignment for Revenue Per Session.
* Built the Power BI data model, DAX measures, visuals, and slicers inside `FunnelIQ_Dashboard.pbix` and reconciled headline KPIs directly against MySQL totals (2,205 sessions, 5.26% CVR, \$27,357.61 revenue, \$235.84 AOV).
* Confirmed all recommendations and caveats (e.g., overlapping projections, missing ad-spend/CAC data, small subgroup sample sizes) reflect the actual dataset.