/* =====================================================================
   01 - Kiểm tra chất lượng dữ liệu trước khi phân tích
   ===================================================================== */

-- 1. Số dòng và khoảng thời gian
SELECT COUNT(*)      AS so_dong,
       MIN([Date])   AS ngay_dau,
       MAX([Date])   AS ngay_cuoi
FROM dbo.fact_defect;

-- 2. Dòng trùng hoàn toàn (không có mã sự cố để phân biệt)
WITH grp AS (
    SELECT [Date], [Sub Category ID], [Plant ID], [Vendor ID], [Material ID],
           [Defect Type ID], [Material Type ID], [Defect ID], [Defect Qty], [Downtime (min)],
           COUNT(*) AS so_lan
    FROM dbo.fact_defect
    GROUP BY [Date], [Sub Category ID], [Plant ID], [Vendor ID], [Material ID],
             [Defect Type ID], [Material Type ID], [Defect ID], [Defect Qty], [Downtime (min)]
    HAVING COUNT(*) > 1
)
SELECT SUM(so_lan - 1)                    AS so_dong_du,
       SUM((so_lan - 1) * [Downtime (min)]) AS downtime_trong_dong_du
FROM grp;

-- 3. Một tên nhà cung cấp gắn nhiều mã
SELECT [Vendor], COUNT(*) AS so_ma
FROM dbo.dim_vendor
GROUP BY [Vendor]
HAVING COUNT(*) > 1;

-- 4. Khóa ngoại không khớp danh mục
SELECT 'Vendor' AS danh_muc, COUNT(*) AS so_dong_khong_khop
FROM dbo.fact_defect f LEFT JOIN dbo.dim_vendor d ON f.[Vendor ID] = d.[Vendor ID]
WHERE d.[Vendor ID] IS NULL
UNION ALL
SELECT 'Plant', COUNT(*)
FROM dbo.fact_defect f LEFT JOIN dbo.dim_plant d ON f.[Plant ID] = d.[Plant ID]
WHERE d.[Plant ID] IS NULL
UNION ALL
SELECT 'Material Type', COUNT(*)
FROM dbo.fact_defect f LEFT JOIN dbo.dim_material_type d ON f.[Material Type ID] = d.[Material Type ID]
WHERE d.[Material Type ID] IS NULL;

GO
-- 5. View sạch dùng cho phân tích và Power BI: bỏ dòng trùng, gắn tên danh mục
CREATE VIEW dbo.vw_defect_clean AS
WITH dedup AS (
    SELECT DISTINCT [Date], [Sub Category ID], [Plant ID], [Vendor ID], [Material ID],
           [Defect Type ID], [Material Type ID], [Defect ID], [Defect Qty], [Downtime (min)]
    FROM dbo.fact_defect
)
SELECT f.[Date],
       YEAR(f.[Date])     AS nam,
       MONTH(f.[Date])    AS thang,
       v.[Vendor]         AS vendor,      -- gộp theo tên (2 tên có 2 mã)
       p.[Plant]          AS plant,
       m.[Material Type]  AS material_type,
       c.[Sub Category]   AS sub_category,
       t.[Defect Type]    AS defect_type,
       f.[Defect Qty]     AS defect_qty,
       f.[Downtime (min)] AS downtime
FROM dedup f
JOIN dbo.dim_vendor        v ON f.[Vendor ID]        = v.[Vendor ID]
JOIN dbo.dim_plant         p ON f.[Plant ID]         = p.[Plant ID]
JOIN dbo.dim_material_type m ON f.[Material Type ID] = m.[Material Type ID]
JOIN dbo.dim_category      c ON f.[Sub Category ID]  = c.[Sub Category ID]
JOIN dbo.dim_defect_type   t ON f.[Defect Type ID]   = t.[Defect Type ID];
