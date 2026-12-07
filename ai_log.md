# AI-Assisted Workflow Log

## 1. Exact Prompt Used (Task, Context, Constraints, Format)

### Task
Draft the Context, Insight, and Recommendation sections of a one-page executive stocking-risk decision memo for Zepto category leads ahead of the four-week festive season (weeks 89–92), using only the verified metrics supplied in the data table below.

### Context
- **Scope:** 20 active SKUs across four categories (Sweets & Mithai, Pooja & Decor, Dry Fruits & Gifting, Snacks & Beverages), plus 1 new launch (SKU 21, Millet Ladoo Gift Box 300 g) with zero sales history and no confirmed lead time.
- **Historical Stock-out Incidence:** Festive weeks = 22.5% (18 of 80 SKU-weeks); Regular weeks = 6.01% (101 of 1,680 SKU-weeks).
- **Category Totals (Committed vs. Planned Weekly Units):**
  - Sweets & Mithai: 9,800 committed vs. 10,290 planned (-490 units, -4.76%)
  - Pooja & Decor: 7,030 committed vs. 7,356 planned (-326 units, -4.43%)
  - Dry Fruits & Gifting: 6,090 committed vs. 5,894 planned (+196 units, +3.33%)
  - Snacks & Beverages: 10,250 committed vs. 10,116 planned (+134 units, +1.32%)
- **Hold-back Accuracy (Weeks 73–84 clean baseline vs. Weeks 85–88 actuals):** Dry Fruits & Gifting -3.37%, Pooja & Decor -2.77%, Snacks & Beverages -1.15%, Sweets & Mithai +2.12%.
- **Focus SKUs (8 items; target cover probability >= 0.80; full-cover = planned + 2 × planned_sd):**
  - SKU 19 (Ghee 1 L, Sweets & Mithai): cover_probability = 0.26, status = Top-up needed, topup_units = 777, shape_flag = OK (gap 0.43 × SD)
  - SKU 1 (Kaju Katli 250 g, Sweets & Mithai): cover_probability = 0.29, status = Top-up needed, topup_units = 535, shape_flag = OK (gap 0.00 × SD)
  - SKU 17 (Incense Sticks 6 packs, Pooja & Decor): cover_probability = 0.47, status = Top-up needed, topup_units = 429, shape_flag = OK (gap 0.03 × SD)
  - SKU 11 (Cola 2 L, Snacks & Beverages): cover_probability = 0.66, status = Top-up needed, topup_units = 249, shape_flag = OK (gap 0.36 × SD)
  - SKU 13 (Diya Set 12 pcs, Pooja & Decor): cover_probability = 0.74, status = Top-up needed, topup_units = 127, shape_flag = OK (gap 0.32 × SD)
  - SKU 10 (Potato Chips Family Pack, Snacks & Beverages): cover_probability = 0.82, status = Covered, topup_units = 0, shape_flag = OK
  - SKU 6 (Cashew Nuts 500 g, Dry Fruits & Gifting): cover_probability = 0.84, status = Covered, topup_units = 0, shape_flag = OK
  - SKU 20 (Dates 500 g, Dry Fruits & Gifting): cover_probability = 0.94, status = Covered, topup_units = 0, shape_flag = OK
  - Total Top-up Required across 5 SKUs: 2,117 units.

### Constraints
1. Do not recompute, round differently, or alter any number from the input table.
2. Keep the combined word count of Headline, Context, Insight, and Recommendation strictly under 250 words.
3. Explicitly name the comparison benchmark for every metric (e.g., "committed units vs. planned units", "cover probability vs. 0.80 target").
4. Never invent operational or root-cause explanations not present in the data; state "cause unknown" where applicable.
5. Avoid promotional or hyperbolic adjectives (such as "massive", "skyrocketing", "severe", or "critical").
6. Explicitly report that zero Focus SKUs triggered `shape_flag = Review` (noting Ghee 1 L had the largest mean-minus-median gap at 0.43 × SD).
7. Every recommendation bullet must begin with an action verb and specify an owner role and a due date.

### Format
Return plain Markdown using exact level-2 headings (`## Context`, `## Insight`, `## Recommendation`) with concise prose for Context and Insight, and action-verb bullet points for Recommendation.

---

## 2. Iterative Refinements: First-Draft Flaws & Prompt Fixes

1. **Flaw 1 — Invented Root Cause & Exaggerated Tone:**
   - *What went wrong in Draft 1:* The initial AI draft wrote that Sweets & Mithai suffered *"severe supply chain bottlenecks and skyrocketing festive gifting demand"* and claimed Ghee 1 L had *"heavy right-skewness requiring caution."* Both statements fabricated causes not in the dataset, used banned hype words ("severe", "skyrocketing"), and contradicted the `shape_flag = OK` result (0.43 × SD < 0.50 × SD threshold).
   - *Prompt revision that fixed it:* Added **Constraints 4, 5, and 6** explicitly prohibiting invented causes (requiring `"cause unknown"` when unrecorded), banning hype adjectives, and mandating an explicit statement that no Focus SKU triggered `shape_flag = Review` (with Ghee 1 L at 0.43 × SD).

2. **Flaw 2 — Unanchored Comparisons & Missing Owner/Due-Date Metadata:**
   - *What went wrong in Draft 1:* The first draft stated *"Sweets & Mithai is short by 490 units"* without naming the benchmark (`committed vs. planned`), omitted the regular-week baseline when citing the 22.5% festive stock-out rate, and phrased recommendations passively (*"Supplier orders should be increased for 5 SKUs"*) without an owner role or due date.
   - *Prompt revision that fixed it:* Added **Constraints 3 and 7** requiring every comparison to name both sides of the benchmark and requiring every recommendation bullet to start with an imperative action verb paired with a specific owner role and deadline.

---

## 3. Validation Note

- **Title:** Zepto Festive Demand Plan — SQL, Python & Spreadsheet Stocking-Risk Review (Decision Memo & Risk Model Validation)
- **Sources:** Deterministic SQLite database (`zepto_festive.db`, seed `2026`), SQL outputs (`01_foundations.sql` through `06_index.sql`), unedited CSV exports (`sku_plan.csv`, `focus_weeks.csv`), Python cross-check output (`python_check_output.txt`), and spreadsheet workbook (`zepto_festive_stocking_risk.xlsx`).
- **AI Usage:** Used an AI chat assistant solely to draft prose for `Context`, `Insight`, and `Recommendation` in `docs/decision_memo.md` from a pre-verified table of numbers; all SQL queries, Python cross-checks, and Excel formulas were authored and verified independently without AI numerical calculation.
- **Manual Checks Actually Performed:**
  1. Verified SQLite table row counts (`21` SKUs, `92` calendar weeks, `1,760` sales rows, `20` committed orders) and seasonal week counts (`8` Festive vs. `84` Regular).
  2. Confirmed `python3 cross_check.py` matched all 20 SKU clean baselines, 2 seasonal stock-out rates (`22.5%` and `6.01%`), and 4 category uplifts (`2.0771`, `3.0651`, `1.4270`, `2.4028`) with `0` failures (`ALL CHECKS PASSED`).
  3. Reconciled all 8 Focus SKUs in `Focus Stats` (`Matches Part A? = Yes` across all rows), checked conditional formatting on `cover_probability` (`< 0.80` vs. `>= 0.80`), verified total top-up units (`2,117`), and confirmed the memo word count (`245` body words / `249` total words across the first four sections, within the 250-word cap).
- **Changes Made:** Tightened AI-generated prose to remove unverified causal claims, added explicit comparison benchmarks (`committed vs. planned`, `22.5% vs. 6.01%`), inserted exact `shape_flag` metrics (`0.43 × SD` max), and formatted recommendations with action verbs, owner roles, and deadlines.
- **Analysis Limits:** Historical stock-out weeks hide true uncensored demand (`cause unknown`); category-average uplifts assume uniform SKU elasticity within categories; SKU 21 lacks historical sales and confirmed lead time; and the single-week normal cover model ignores multi-week demand correlation and cross-SKU substitution.
