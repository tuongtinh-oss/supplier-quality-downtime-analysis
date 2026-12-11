# Power BI – Mô hình & measures

**Nguồn dữ liệu:** `data/supplier_quality_raw.xlsx`, đọc qua tham số `DataFile`.

**Mô hình sao**

| Bảng | Vai trò | Xử lý trong Power Query |
|---|---|---|
| `Metrics` | Fact: mỗi dòng là một lần ghi nhận lỗi | Đặt kiểu dữ liệu, bỏ dòng rỗng, `Table.Distinct` để loại 193 dòng trùng |
| `Vendor`, `Plant`, `Material Type`, `Defect Type`, `Category` | Danh mục | Chọn cột, đặt kiểu, bỏ dòng có khóa rỗng |
| `Calendar` | Bảng ngày 2013–2014 | Tạo bằng `List.Dates`, thêm Year / Month / Month Name |

Quan hệ: 1–nhiều từ mỗi bảng danh mục và `Calendar` tới `Metrics`, lọc một chiều.

## Measures

```DAX
Total Downtime (min) = SUM ( Metrics[Downtime (min)] )

Total Defect Qty = SUM ( Metrics[Defect Qty] )

% Downtime = DIVIDE ( [Total Downtime (min)], CALCULATE ( [Total Downtime (min)], ALLSELECTED ( ) ) )

% Defect Qty = DIVIDE ( [Total Defect Qty], CALCULATE ( [Total Defect Qty], ALLSELECTED ( ) ) )

-- So sánh năm lớn nhất đang được chọn với năm liền trước
Downtime YoY % =
VAR cy   = MAX ( 'Calendar'[Year] )
VAR cur  = CALCULATE ( [Total Downtime (min)], 'Calendar'[Year] = cy )
VAR prev = CALCULATE ( [Total Downtime (min)], 'Calendar'[Year] = cy - 1 )
RETURN DIVIDE ( cur - prev, prev )

Impact Downtime Share =
DIVIDE ( CALCULATE ( [Total Downtime (min)], 'Defect Type'[Defect Type] = "Impact" ), [Total Downtime (min)] )

-- Tỷ trọng downtime của 4 nhà cung cấp lớn nhất (đo mức tập trung)
Top 4 Vendor Share =
VAR top4 = TOPN ( 4, VALUES ( Vendor[Vendor] ), [Total Downtime (min)] )
RETURN DIVIDE ( CALCULATE ( [Total Downtime (min)], top4 ), [Total Downtime (min)] )
```

## Bố cục trang "Tổng quan"

| Vùng | Nội dung |
|---|---|
| Trên cùng | Tiêu đề, ghi chú nguồn · slicer Năm, Loại lỗi |
| Hàng KPI | Tổng downtime · Tăng/giảm so với năm trước · % downtime do lỗi Impact · % downtime từ 4 NCC lớn nhất |
| Giữa | Đường downtime theo tháng (2013 vs 2014) · Thanh nhà cung cấp theo downtime |
| Dưới | Thanh loại vật liệu (% số lỗi và % downtime) · Thanh nhà máy theo downtime |
