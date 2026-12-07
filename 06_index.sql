-- Query plan BEFORE index creation:
-- (2, 0, 0, 'SCAN weekly_sales')
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

-- Create index on sku_id
CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- Query plan AFTER index creation:
-- (3, 0, 0, 'SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)')
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

-- Why sku_id suits an index:
-- Because weekly_sales has a composite primary key (week_no, sku_id) where week_no is the leading column, filtering solely by sku_id forces a full table scan without a dedicated index on sku_id.
