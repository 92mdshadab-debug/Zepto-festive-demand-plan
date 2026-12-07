-- (a) Plan table query (exported unedited to sku_plan.csv)
WITH pre_festive AS (
    SELECT sku_id,
           AVG(units_sold) AS avg_pre_units
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive_weeks AS (
    SELECT sku_id,
           AVG(units_sold) AS avg_fest_units
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT s.sku_id,
           s.category,
           fw.avg_fest_units / pf.avg_pre_units AS uplift
    FROM skus s
    JOIN pre_festive pf ON s.sku_id = pf.sku_id
    JOIN festive_weeks fw ON s.sku_id = fw.sku_id
),
cat_uplift AS (
    SELECT category,
           AVG(uplift) AS category_uplift
    FROM sku_uplift
    GROUP BY category
),
current_baseline AS (
    SELECT sku_id,
           COUNT(*) AS clean_weeks,
           AVG(units_sold) AS raw_baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.sku_id,
       s.sku_name,
       s.category,
       cb.clean_weeks,
       ROUND(cb.raw_baseline_units, 2) AS baseline_units,
       ROUND(cu.category_uplift, 4) AS category_uplift,
       ROUND(cb.raw_baseline_units * cu.category_uplift, 0) AS planned_weekly_units,
       co.committed_weekly_units
FROM skus s
JOIN current_baseline cb ON s.sku_id = cb.sku_id
JOIN cat_uplift cu ON s.category = cu.category
JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id;

-- (b) Focus weeks export query (exported unedited to focus_weeks.csv)
WITH festive_totals AS (
    SELECT s.sku_id,
           s.category,
           SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
),
focus_skus AS (
    SELECT sku_id
    FROM (
        SELECT sku_id,
               ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC) AS rn
        FROM festive_totals
    )
    WHERE rn <= 2
)
SELECT ws.week_no,
       ws.sku_id,
       s.sku_name,
       s.category,
       ws.units_sold
FROM weekly_sales ws
JOIN skus s ON ws.sku_id = s.sku_id
JOIN focus_skus fs ON ws.sku_id = fs.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY ws.sku_id, ws.week_no;

-- (c) Category uplift WITHOUT stockout_days = 0 filter (all weeks included)
WITH pre_festive_all AS (
    SELECT sku_id,
           AVG(units_sold) AS avg_pre_units
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive_weeks_all AS (
    SELECT sku_id,
           AVG(units_sold) AS avg_fest_units
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift_all AS (
    SELECT s.sku_id,
           s.category,
           fw.avg_fest_units / pf.avg_pre_units AS uplift
    FROM skus s
    JOIN pre_festive_all pf ON s.sku_id = pf.sku_id
    JOIN festive_weeks_all fw ON s.sku_id = fw.sku_id
)
SELECT category,
       ROUND(AVG(uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift_all
GROUP BY category
ORDER BY category;

-- Comparison comment (clean-week vs all-weeks category_uplift):
-- Dry Fruits & Gifting: 2.0771 (clean) vs 2.0073 (all weeks)
-- Pooja & Decor:        3.0651 (clean) vs 2.8552 (all weeks)
-- Snacks & Beverages:   1.4270 (clean) vs 1.3723 (all weeks)
-- Sweets & Mithai:      2.4028 (clean) vs 2.2939 (all weeks)
-- Why all-weeks uplifts are lower: Stock-outs occur far more frequently during festive weeks
-- (22.5% incidence in weeks 37–40) than during regular pre-festive weeks (6.01% incidence).
-- Because stock-out weeks cap recorded units_sold at partial-week sales (1 - days/7),
-- including them depresses the festive numerator proportionally much more than the
-- pre-festive denominator, artificially pulling down the observed uplift ratio across every category.
