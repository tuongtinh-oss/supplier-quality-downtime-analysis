# Phân tích chất lượng nhà cung cấp & downtime sản xuất

> **Tóm tắt:** Xếp hạng nhà cung cấp theo *số lượng lỗi* sẽ chọn sai đối tượng cần xử lý. Đo theo **thời gian dừng máy**, chỉ **4 nhà cung cấp gây ~41% downtime**, và **bao bì Corrugate** (~4% số lỗi) gây **~38% downtime**. Downtime năm 2014 tăng 22% chủ yếu do **nhà cung cấp cũ xấu đi**, không phải do nhà cung cấp mới.

**Công cụ:** SQL Server (CTE, window function, view) · Python (pandas, matplotlib) · Power BI (DAX)
**Dữ liệu:** Quality Analysis sample (Obvience/Microsoft): 6.145 bản ghi lỗi nguyên vật liệu, 01/2013–12/2014, 24 nhà máy, 318 nhà cung cấp

---

## Dashboard Power BI

![Dashboard Power BI](images/00_powerbi_dashboard.jpg)

Mở `powerbi/supplier_quality_dashboard.pbix` bằng Power BI Desktop. Bản `powerbi/supplier_quality.pbip` là định dạng Power BI Project (mô hình viết bằng TMDL, báo cáo bằng PBIR) để xem thay đổi trên Git. Khi mở trên máy khác, đổi tham số **DataFile** (Transform data → Manage parameters) sang đường dẫn file `data/supplier_quality_raw.xlsx` trên máy đó rồi bấm Refresh.

Mô hình sao: bảng fact `Metrics` (đã loại dòng trùng trong Power Query) + 5 bảng danh mục + bảng `Calendar`. Các measure DAX chính: `Total Downtime (min)`, `Downtime YoY %`, `Impact Downtime Share`, `Top 4 Vendor Share`, `% Downtime`, `% Defect Qty`.

## 1. Bối cảnh (Business Statement)

Một doanh nghiệp sản xuất có 24 nhà máy, mua nguyên vật liệu từ hơn 300 nhà cung cấp. Nguyên vật liệu lỗi có thể làm **dừng dây chuyền**. Năm 2014 downtime tăng, và Giám đốc vận hành cần biết **nên ưu tiên xử lý nhà cung cấp / vật liệu / nhà máy nào trước**.

**Người dùng báo cáo:** COO, giám đốc nhà máy, bộ phận mua hàng.

## 2. Mục tiêu & câu hỏi phân tích

| Nhánh | Câu hỏi |
|---|---|
| Xu hướng | Downtime biến động thế nào theo tháng, 2014 so với 2013? |
| Loại lỗi | Số lượng lỗi có phản ánh đúng thiệt hại (downtime) không? |
| Nhà cung cấp | Bao nhiêu nhà cung cấp gây ra phần lớn downtime? |
| Vật liệu | Vật liệu nào gây dừng máy nhiều nhất, từ nhà cung cấp nào? |
| Giả thuyết | Downtime 2014 tăng có phải do đưa thêm nhà cung cấp mới? |

## 3. Dữ liệu & xử lý

Mô hình sao: 1 bảng fact `Metrics` + 6 bảng danh mục (Vendor, Plant, Material Type, Category, Defect Type, Date).

| Trường | Ý nghĩa |
|---|---|
| Date | Ngày ghi nhận lỗi |
| Vendor ID / Plant ID | Nhà cung cấp / nhà máy |
| Material Type ID | Loại nguyên vật liệu |
| Defect Type ID | Loại lỗi: Impact (ảnh hưởng sản xuất), Rejected (trả lại), No Impact |
| Defect Qty | Số lượng lỗi |
| Downtime (min) | Số phút dây chuyền phải dừng |

**Kiểm tra chất lượng dữ liệu** ([`sql/01_data_quality_checks.sql`](sql/01_data_quality_checks.sql)):
- 193 dòng trùng hoàn toàn → loại bỏ (−947 phút, ~0,7%, không đổi thứ hạng).
- 2 nhà cung cấp có 2 mã (`roundphase`, `Quotefix`) → gộp theo tên.
- Không có số lượng nhập kho → **không tính được tỷ lệ lỗi (ppm)**; bài dùng tổng downtime làm thước đo.

## 4. Kết quả phân tích

### 4.1 Downtime 2014 tăng ~22%, đỉnh tháng 10
![Downtime theo tháng](images/01_downtime_theo_thang.png)

### 4.2 Số lượng lỗi không phản ánh đúng thiệt hại
Ba loại lỗi có số lượng gần bằng nhau, nhưng lỗi **Impact gây ~76% downtime**. Vì vậy chọn **downtime** làm thước đo chính.

![Loại lỗi](images/02_loai_loi.png)

### 4.3 Pareto: 22/318 nhà cung cấp gây 80% downtime
**Reddoit** đứng đầu downtime (~19%) nhưng chỉ xếp **hạng 31** theo số lượng lỗi. Ngược lại, Solholdings dẫn đầu số lượng lỗi nhưng không nằm trong top downtime.

![Pareto nhà cung cấp](images/03_pareto_nha_cung_cap.png)

### 4.4 Corrugate: ~4% số lỗi nhưng ~38% downtime
![Loại vật liệu](images/04_loai_vat_lieu.png)

### 4.5 Gốc rễ: 4 nhà cung cấp chiếm ~95% downtime Corrugate
97% downtime của Reddoit đến từ Corrugate, dồn vào 2 nhà máy **Springfield, IL** và **Cincinnati, OH**. Đây cũng là 2 nhà máy có downtime cao nhất. Plustax (hạng 2) là trường hợp khác: downtime đến từ Batteries và Controllers.

![Nhà cung cấp × vật liệu](images/05_ncc_x_vat_lieu.png)

### 4.6 Giả thuyết "do nhà cung cấp mới": bác bỏ
| Nhóm (năm 2014) | Số NCC | % downtime 2014 |
|---|---|---|
| Nhà cung cấp cũ (đã có từ 2013) | 131 | 91% |
| Nhà cung cấp mới năm 2014 | 156 | 9% |

Downtime tăng do một nhóm nhà cung cấp cũ xấu đi: J-lax, Planethouse, Quotelane, scotquote, Sanin, xx-bam (downtime tăng gấp 2–10 lần).

## 5. Kết luận & đề xuất

1. **Đổi KPI chấm điểm nhà cung cấp** từ "số lượng lỗi" sang **"downtime gây ra"** (hoặc kết hợp có trọng số).
2. **Ưu tiên Corrugate:** làm việc cải tiến chất lượng (CAPA) với Reddoit, Sanlab, xx-way, scotquote. Nếu giảm 30% downtime Corrugate thì tổng downtime giảm ~11%.
3. **Springfield & Cincinnati:** tăng kiểm tra đầu vào với lô Corrugate của Reddoit; cân nhắc thêm nguồn cung thứ hai.
4. **Cảnh báo sớm** cho nhà cung cấp cũ khi downtime tháng vượt bình quân 3 tháng gần nhất.
5. **Bổ sung dữ liệu:** số lượng nhập theo lô (để tính tỷ lệ lỗi) và mã sự cố (để tránh ghi trùng).

**Giới hạn:** dữ liệu mô phỏng cho mục đích học tập. Đỉnh tháng 10/2014 (nhà máy Skokie đóng góp nhiều nhất) cần thêm thông tin vận hành để giải thích.

## 6. Cấu trúc thư mục

```
├── data/supplier_quality_raw.xlsx       # dữ liệu gốc
├── sql/
│   ├── 00_create_tables.sql             # tạo bảng SQL Server
│   ├── 01_data_quality_checks.sql       # kiểm tra dữ liệu + view sạch
│   └── 02_analysis.sql                  # truy vấn trả lời từng câu hỏi
├── notebooks/supplier_quality_analysis.ipynb   # phân tích đầy đủ bằng Python
├── powerbi/
│   ├── supplier_quality_dashboard.pbix  # dashboard Power BI
│   ├── supplier_quality.pbip            # cùng dashboard ở dạng Power BI Project (TMDL + PBIR)
│   └── dax_measures.md                  # giải thích measures DAX
└── images/                              # biểu đồ dùng trong README
```

**Chạy lại:** `pip install pandas openpyxl matplotlib` → mở notebook trong thư mục `notebooks/` và chạy toàn bộ.
