-- (a) Focus List — Top 2 SKUs per category by total units_sold across weeks 37–40
WITH festive_totals AS (
    SELECT s.sku_id,
           s.sku_name,
           s.category,
           SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_skus AS (
    SELECT sku_id,
           sku_name,
           category,
           festive_units,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC) AS rn
    FROM festive_totals
)
SELECT sku_id,
       sku_name,
       category,
       festive_units,
       rn
FROM ranked_skus
WHERE rn <= 2
ORDER BY category, rn;

-- (b) Running total — Sweets & Mithai weekly units_sold for weeks 33–40
WITH weekly_category AS (
    SELECT ws.week_no,
           SUM(ws.units_sold) AS units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)
SELECT week_no,
       units,
       SUM(units) OVER (ORDER BY week_no) AS running_units
FROM weekly_category
ORDER BY week_no;
