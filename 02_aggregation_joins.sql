-- (a) Category totals with INNER JOIN and HAVING > 300000
SELECT s.category,
       SUM(ws.units_sold) AS total_units,
       SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;

-- (b) SKU week counts with LEFT JOIN so new launch (0 weeks) appears first
SELECT s.sku_id,
       s.sku_name,
       s.category,
       COUNT(ws.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name, s.category
ORDER BY sku_weeks ASC, s.sku_id ASC;

-- (c) Stock-out incidence by season using two CTEs and JOIN to calendar_weeks
WITH total_by_season AS (
    SELECT cw.season,
           COUNT(*) AS total_sku_weeks
    FROM weekly_sales ws
    JOIN calendar_weeks cw ON ws.week_no = cw.week_no
    GROUP BY cw.season
),
stockout_by_season AS (
    SELECT cw.season,
           COUNT(*) AS affected_sku_weeks
    FROM weekly_sales ws
    JOIN calendar_weeks cw ON ws.week_no = cw.week_no
    WHERE ws.stockout_days > 0
    GROUP BY cw.season
)
SELECT t.season,
       t.total_sku_weeks,
       s.affected_sku_weeks,
       ROUND(s.affected_sku_weeks * 100.0 / t.total_sku_weeks, 2) AS incidence_pct
FROM total_by_season t
JOIN stockout_by_season s ON t.season = s.season
ORDER BY t.season;
