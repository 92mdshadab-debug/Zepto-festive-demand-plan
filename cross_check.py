import sqlite3


def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows


# ---- write your code below this line ----

rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")


def clean_values(rows, sku_id, first_week, last_week):
    vals = []
    for r in rows:
        if (
            r["sku_id"] == sku_id
            and first_week <= r["week_no"] <= last_week
            and r["stockout_days"] == 0
        ):
            vals.append(r["units_sold"])
    return vals


def mean_of(values):
    return sum(values) / len(values)


failures = 0
lines = []

sku_ids = []
sku_to_cat = {}
for r in rows:
    sid = r["sku_id"]
    if sid not in sku_to_cat:
        sku_ids.append(sid)
        sku_to_cat[sid] = r["category"]
sku_ids.sort()

sql_baselines = {}
for r in fetch_rows("""
    SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0
    GROUP BY sku_id
"""):
    sql_baselines[r["sku_id"]] = r["b"]

for sid in sku_ids:
    clean_vals = clean_values(rows, sid, 77, 88)
    py_base = round(mean_of(clean_vals), 2)
    sql_base = sql_baselines[sid]
    if py_base == sql_base:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(
        f"SKU {sid} | clean weeks {len(clean_vals)} | baseline {py_base} | SQL {sql_base} | {status}"
    )

season_total = {}
season_stockout = {}
for r in rows:
    sec = r["season"]
    season_total[sec] = season_total.get(sec, 0) + 1
    if r["stockout_days"] > 0:
        season_stockout[sec] = season_stockout.get(sec, 0) + 1

expected_incidence = {"Festive": 22.5, "Regular": 6.01}
for sec in sorted(season_total.keys()):
    inc_pct = round(season_stockout.get(sec, 0) * 100.0 / season_total[sec], 2)
    if inc_pct != expected_incidence[sec]:
        failures += 1
    lines.append(f"{sec} | stock-out incidence {inc_pct}%")

cat_uplifts = {}
for sid in sku_ids:
    pre_vals = clean_values(rows, sid, 25, 36)
    fest_vals = clean_values(rows, sid, 37, 40)
    if len(pre_vals) > 0 and len(fest_vals) > 0:
        u = mean_of(fest_vals) / mean_of(pre_vals)
        cat = sku_to_cat[sid]
        if cat not in cat_uplifts:
            cat_uplifts[cat] = []
        cat_uplifts[cat].append(u)

sql_uplifts = {}
for r in fetch_rows("""
    WITH bp AS (
        SELECT sku_id, AVG(units_sold) AS a
        FROM weekly_sales
        WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0
        GROUP BY sku_id
    ),
    fp AS (
        SELECT sku_id, AVG(units_sold) AS a
        FROM weekly_sales
        WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0
        GROUP BY sku_id
    )
    SELECT s.category, AVG(fp.a / bp.a) AS u
    FROM skus s
    JOIN bp ON s.sku_id = bp.sku_id
    JOIN fp ON s.sku_id = fp.sku_id
    GROUP BY s.category
"""):
    sql_uplifts[r["category"]] = r["u"]

for cat in sorted(cat_uplifts.keys()):
    py_u = mean_of(cat_uplifts[cat])
    sql_u = sql_uplifts[cat]
    if abs(py_u - sql_u) >= 0.0001:
        status = "MISMATCH"
        failures += 1
    else:
        status = "OK"
    lines.append(
        f"{cat} | uplift {round(py_u, 4)} | SQL {round(sql_u, 4)} | {status}"
    )

if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))
