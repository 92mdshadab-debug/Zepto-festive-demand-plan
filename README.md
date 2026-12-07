# Zepto Festive Demand Plan — SQL, Python & Spreadsheet Stocking-Risk Review

End-to-end demand forecasting and stocking-risk analysis for Zepto's 4-week festive window (weeks 89–92) across 20 active SKUs and 1 new launch.

## Repository Structure
- `generate_data.py` & `zepto_festive.db` — Deterministic SQLite database generator (seed `2026`) and generated database.
- `verify.sql` — Table row counts and seasonal week breakdown.
- `01_foundations.sql` — Core filtering, sorting, pattern matching, null handling, and tax calculations.
- `02_aggregation_joins.sql` — Category volume aggregations, SKU history completeness (`LEFT JOIN`), and seasonal stock-out incidence (`22.5%` Festive vs. `6.01%` Regular).
- `03_ranking_windows.sql` — Top-2 Focus SKU selection per category (`ROW_NUMBER()`) and cumulative Sweets & Mithai demand (`SUM() OVER`).
- `04_plan.sql`, `sku_plan.csv`, `focus_weeks.csv` — Clean-week baseline and uplift demand plan, Focus SKU clean weekly series, and clean vs. all-weeks uplift comparison.
- `05_holdback.sql` — Hold-back validation comparing weeks 73–84 clean baselines against weeks 85–88 actuals.
- `06_index.sql` — Query plan comparison (`EXPLAIN QUERY PLAN`) before and after indexing `weekly_sales(sku_id)`.
- `cross_check.py` & `python_check_output.txt` — Pure-Python independent verification of all SQL baselines, stock-out rates, and category uplifts (`ALL CHECKS PASSED`).
- `zepto_festive_stocking_risk.xlsx` — Multi-tab workbook (`Plan`, `Focus Weeks`, `Category View`, `Focus Stats`) with dynamic formulas, `VLOOKUP`, normal cover probabilities, and conditional formatting.
- `docs/decision_memo.md` — Executive stocking-risk memo and analysis limitations.
- `ai_log.md` — Structured AI prompt log, draft flaw corrections, and validation note.
