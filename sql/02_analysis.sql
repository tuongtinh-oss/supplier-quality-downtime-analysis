/* =====================================================================
   02 - Truy vấn phân tích (chạy trên dbo.vw_defect_clean)
   ===================================================================== */

-- Q1. Downtime và số lỗi theo năm
SELECT nam,
       COUNT(*)               AS so_ban_ghi,
       SUM(defect_qty)        AS defect_qty,
       SUM(downtime)          AS downtime_phut,
       COUNT(DISTINCT vendor) AS so_ncc
FROM dbo.vw_defect_clean
GROUP BY nam
ORDER BY nam;

-- Q2. Tỷ trọng số lượng lỗi và downtime theo loại lỗi
SELECT defect_type,
       ROUND(100.0 * SUM(defect_qty) / SUM(SUM(defect_qty)) OVER (), 1) AS pct_defect_qty,
       ROUND(100.0 * SUM(downtime)   / SUM(SUM(downtime))   OVER (), 1) AS pct_downtime
FROM dbo.vw_defect_clean
GROUP BY defect_type
ORDER BY pct_downtime DESC;

-- Q3. Pareto nhà cung cấp theo downtime (tỷ trọng lũy kế)
WITH v AS (
    SELECT vendor, SUM(downtime) AS downtime, SUM(defect_qty) AS defect_qty
    FROM dbo.vw_defect_clean
    GROUP BY vendor
),
ranked AS (
    SELECT vendor, downtime, defect_qty,
           ROW_NUMBER() OVER (ORDER BY downtime DESC, vendor)                 AS hang_downtime,
           RANK()       OVER (ORDER BY defect_qty DESC)                       AS hang_so_loi,
           100.0 * downtime / SUM(downtime) OVER ()                           AS pct_downtime,
           100.0 * SUM(downtime) OVER (ORDER BY downtime DESC, vendor
                                       ROWS UNBOUNDED PRECEDING)
                 / SUM(downtime) OVER ()                                      AS pct_luy_ke
    FROM v
)
SELECT hang_downtime, vendor, downtime, ROUND(pct_downtime, 1) AS pct_downtime,
       ROUND(pct_luy_ke, 1) AS pct_luy_ke, hang_so_loi
FROM ranked
WHERE hang_downtime <= 25
ORDER BY hang_downtime;

-- Q4. Loại vật liệu: tỷ trọng số lỗi và downtime
SELECT material_type,
       ROUND(100.0 * SUM(defect_qty) / SUM(SUM(defect_qty)) OVER (), 1) AS pct_defect_qty,
       ROUND(100.0 * SUM(downtime)   / SUM(SUM(downtime))   OVER (), 1) AS pct_downtime
FROM dbo.vw_defect_clean
GROUP BY material_type
ORDER BY pct_downtime DESC;

-- Q5. Drill-down: downtime Corrugate theo nhà cung cấp
SELECT vendor,
       SUM(downtime) AS downtime,
       ROUND(100.0 * SUM(downtime) / SUM(SUM(downtime)) OVER (), 1) AS pct_corrugate
FROM dbo.vw_defect_clean
WHERE material_type = 'Corrugate'
GROUP BY vendor
HAVING SUM(downtime) > 0
ORDER BY downtime DESC;

-- Q6. Kiểm định giả thuyết: downtime 2014 của NCC mới và NCC cũ
WITH vendor_2013 AS (
    SELECT DISTINCT vendor FROM dbo.vw_defect_clean WHERE nam = 2013
)
SELECT CASE WHEN o.vendor IS NULL THEN N'NCC mới 2014' ELSE N'NCC cũ' END AS nhom,
       COUNT(DISTINCT d.vendor) AS so_ncc,
       SUM(d.downtime)          AS downtime,
       ROUND(100.0 * SUM(d.downtime) / SUM(SUM(d.downtime)) OVER (), 1) AS pct_downtime_2014
FROM dbo.vw_defect_clean d
LEFT JOIN vendor_2013 o ON d.vendor = o.vendor
WHERE d.nam = 2014
GROUP BY CASE WHEN o.vendor IS NULL THEN N'NCC mới 2014' ELSE N'NCC cũ' END;

-- Q7. NCC cũ có downtime tăng mạnh nhất 2013 -> 2014
SELECT vendor,
       SUM(CASE WHEN nam = 2013 THEN downtime ELSE 0 END) AS dt_2013,
       SUM(CASE WHEN nam = 2014 THEN downtime ELSE 0 END) AS dt_2014,
       SUM(CASE WHEN nam = 2014 THEN downtime ELSE 0 END)
     - SUM(CASE WHEN nam = 2013 THEN downtime ELSE 0 END) AS tang_them
FROM dbo.vw_defect_clean
GROUP BY vendor
HAVING SUM(CASE WHEN nam = 2013 THEN downtime ELSE 0 END) > 0
ORDER BY tang_them DESC;
