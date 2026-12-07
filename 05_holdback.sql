-- Hold-back check: clean baseline in weeks 73–84 vs actual all-rows average in weeks 85–88
WITH hb_baseline AS (
    SELECT sku_id,
           AVG(units_sold) AS baseline_73_84
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
      AND stockout_days = 0
    GROUP BY sku_id
),
hb_actual AS (
    SELECT sku_id,
           AVG(units_sold) AS actual_85_88
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
)
SELECT s.category,
       COUNT(s.sku_id) AS sku_count,
       ROUND(AVG((a.actual_85_88 - b.baseline_73_84) * 100.0 / b.baseline_73_84), 2) AS avg_gap_pct
FROM skus s
JOIN hb_baseline b ON s.sku_id = b.sku_id
JOIN hb_actual a ON s.sku_id = a.sku_id
GROUP BY s.category
ORDER BY s.category;
