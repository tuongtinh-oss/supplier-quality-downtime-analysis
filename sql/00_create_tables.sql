/* =====================================================================
   Supplier Quality & Downtime - Tạo bảng (SQL Server)
   Nạp dữ liệu: SSMS > Tasks > Import Data (nguồn Excel) từ
   data/supplier_quality_raw.xlsx, mỗi sheet vào một bảng cùng tên bên dưới.
   ===================================================================== */
CREATE DATABASE SupplierQuality;
GO
USE SupplierQuality;
GO

CREATE TABLE dbo.dim_vendor (
    [Vendor ID]   INT PRIMARY KEY,
    [Vendor]      NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_plant (
    [Plant ID]    INT PRIMARY KEY,
    [Plant]       NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_material_type (
    [Material Type ID] INT PRIMARY KEY,
    [Material Type]    NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_category (
    [Sub Category ID]  INT PRIMARY KEY,
    [Sub Category]     NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_defect_type (
    [Defect Type ID]   INT PRIMARY KEY,
    [Defect Type]      NVARCHAR(50) NOT NULL,
    [Sort]             INT
);

-- Bảng fact: mỗi dòng là một lần ghi nhận lỗi nguyên vật liệu đầu vào
CREATE TABLE dbo.fact_defect (
    [Date]             DATE NOT NULL,
    [Sub Category ID]  INT,
    [Plant ID]         INT,
    [Vendor ID]        INT,
    [Material ID]      INT,
    [Defect Type ID]   INT,
    [Material Type ID] INT,
    [Defect ID]        INT,
    [Defect Qty]       BIGINT,
    [Downtime (min)]   INT
);
