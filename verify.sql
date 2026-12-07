-- Row counts and season breakdown results:
-- skus: 21
-- calendar_weeks: 92
-- weekly_sales: 1760
-- committed_orders: 20
-- Festive weeks: 8
-- Regular weeks: 84

SELECT 'skus' AS table_name, COUNT(*) AS row_count FROM skus;
SELECT 'calendar_weeks' AS table_name, COUNT(*) AS row_count FROM calendar_weeks;
SELECT 'weekly_sales' AS table_name, COUNT(*) AS row_count FROM weekly_sales;
SELECT 'committed_orders' AS table_name, COUNT(*) AS row_count FROM committed_orders;

SELECT season, COUNT(*) AS week_count
FROM calendar_weeks
GROUP BY season
ORDER BY season;
