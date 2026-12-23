-- =============================================================
-- DATABASE: PersonalFinance
-- Đề tài: Quản lý ngân quỹ & chi tiêu cá nhân (bản đơn giản)
-- =============================================================

CREATE DATABASE [QLNQ_CTCN];
GO

USE [QLNQ_CTCN];
GO

-- =============================================================
-- 1. NGƯỜI DÙNG
-- =============================================================
CREATE TABLE [dbo].[nguoi_dung] (
    [ma_nguoi_dung]          UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_nguoi_dung_ma DEFAULT NEWSEQUENTIALID(),
    [ten_dang_nhap]          NVARCHAR(50)  NOT NULL,
    [ten_dang_nhap_chuan]    NVARCHAR(50)  NOT NULL,     -- UPPER(ten_dang_nhap)
    [email]                  NVARCHAR(150) NOT NULL,
    [email_chuan]            NVARCHAR(150) NOT NULL,     -- UPPER(email)
    [mat_khau_bam]           NVARCHAR(500) NULL,         -- BCrypt hash
    [ho_ten]                 NVARCHAR(150) NULL,
    [so_dien_thoai]          NVARCHAR(20)  NULL,
    [ngay_sinh]              DATE          NULL,
    [gioi_tinh]              NVARCHAR(10)  NULL,
    [dia_chi]                NVARCHAR(250) NULL,
    [anh_dai_dien]           NVARCHAR(500) NULL,
    [vai_tro]                VARCHAR(20)   NOT NULL CONSTRAINT DF_nguoi_dung_vai_tro DEFAULT 'USER',
    [trang_thai]             BIT           NOT NULL CONSTRAINT DF_nguoi_dung_trang_thai DEFAULT 1,
    [so_lan_dang_nhap_sai]   INT           NOT NULL CONSTRAINT DF_nguoi_dung_sai DEFAULT 0,
    [khoa_den]               DATETIMEOFFSET NULL,
    [dang_nhap_lan_cuoi]     DATETIME2     NULL,
    -- Đặt lại mật khẩu (gộp)
    [ma_dat_lai_mat_khau]    NVARCHAR(200) NULL,         -- SHA256 hex
    [het_han_dat_lai]        DATETIME2     NULL,
    -- Audit + soft delete
    [ngay_tao]               DATETIME2     NOT NULL CONSTRAINT DF_nguoi_dung_ngay_tao DEFAULT SYSUTCDATETIME(),
    [ngay_cap_nhat]          DATETIME2     NULL,
    [da_xoa]                 BIT           NOT NULL CONSTRAINT DF_nguoi_dung_da_xoa DEFAULT 0,
    CONSTRAINT [PK_nguoi_dung] PRIMARY KEY ([ma_nguoi_dung]),
    CONSTRAINT [CK_nguoi_dung_vai_tro]
        CHECK ([vai_tro] IN ('ADMIN','MANAGER','USER'))
);
GO
CREATE UNIQUE INDEX [UX_nguoi_dung_ten_dang_nhap_chuan]
    ON [nguoi_dung]([ten_dang_nhap_chuan]) WHERE [da_xoa] = 0;
CREATE UNIQUE INDEX [UX_nguoi_dung_email_chuan]
    ON [nguoi_dung]([email_chuan]) WHERE [da_xoa] = 0;
CREATE INDEX [IX_nguoi_dung_vai_tro]
    ON [nguoi_dung]([vai_tro]) WHERE [da_xoa] = 0;
GO

-- =============================================================
-- 2. DANH MỤC
-- =============================================================
CREATE TABLE [dbo].[danh_muc] (
    [ma_danh_muc]        UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_danh_muc_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]      UNIQUEIDENTIFIER NULL,          -- NULL = danh mục hệ thống
    [ten_danh_muc]       NVARCHAR(100) NOT NULL,
    [ten_danh_muc_chuan] NVARCHAR(100) NOT NULL,
    [loai]               VARCHAR(3)    NOT NULL,         -- THU / CHI
    [mo_ta]              NVARCHAR(255) NULL,
    [bieu_tuong]         NVARCHAR(50)  NULL,             -- tên icon Material
    [mau_sac]            NVARCHAR(20)  NULL,             -- hex color
    [thu_tu]             INT           NOT NULL CONSTRAINT DF_danh_muc_thu_tu DEFAULT 0,
    [hoat_dong]          BIT           NOT NULL CONSTRAINT DF_danh_muc_hoat_dong DEFAULT 1,
    [la_he_thong]        BIT           NOT NULL CONSTRAINT DF_danh_muc_he_thong DEFAULT 0,
    [ngay_tao]           DATETIME2     NOT NULL CONSTRAINT DF_danh_muc_ngay_tao DEFAULT SYSUTCDATETIME(),
    [ngay_cap_nhat]      DATETIME2     NULL,
    [da_xoa]             BIT           NOT NULL CONSTRAINT DF_danh_muc_da_xoa DEFAULT 0,
    CONSTRAINT [PK_danh_muc] PRIMARY KEY ([ma_danh_muc]),
    CONSTRAINT [FK_danh_muc_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [CK_danh_muc_loai] CHECK ([loai] IN ('THU','CHI'))
);
GO
CREATE UNIQUE INDEX [UX_danh_muc_he_thong]
    ON [danh_muc]([ten_danh_muc_chuan], [loai])
    WHERE [ma_nguoi_dung] IS NULL AND [da_xoa] = 0;
CREATE UNIQUE INDEX [UX_danh_muc_nguoi_dung]
    ON [danh_muc]([ma_nguoi_dung], [ten_danh_muc_chuan], [loai])
    WHERE [ma_nguoi_dung] IS NOT NULL AND [da_xoa] = 0;
CREATE INDEX [IX_danh_muc_nguoi_dung_loai]
    ON [danh_muc]([ma_nguoi_dung], [loai]) WHERE [da_xoa] = 0;
GO

-- =============================================================
-- 3. GIAO DỊCH
-- =============================================================
CREATE TABLE [dbo].[giao_dich] (
    [ma_giao_dich]            UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_giao_dich_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]           UNIQUEIDENTIFIER NOT NULL,
    [ma_danh_muc]             UNIQUEIDENTIFIER NOT NULL,
    [loai]                    VARCHAR(3)     NOT NULL,                 -- THU / CHI
    [so_tien]                 DECIMAL(18,2)  NOT NULL,
    [ngay_giao_dich]          DATETIME2      NOT NULL,
    [mo_ta]                   NVARCHAR(500)  NULL,
    [phuong_thuc_thanh_toan]  NVARCHAR(50)   NULL,
    [dia_diem]                NVARCHAR(200)  NULL,
    [nhan]                    NVARCHAR(500)  NULL,                     -- tags, phân tách dấu phẩy
    [ngay_tao]                DATETIME2      NOT NULL CONSTRAINT DF_giao_dich_ngay_tao DEFAULT SYSUTCDATETIME(),
    [ngay_cap_nhat]           DATETIME2      NULL,
    [da_xoa]                  BIT            NOT NULL CONSTRAINT DF_giao_dich_da_xoa DEFAULT 0,
    CONSTRAINT [PK_giao_dich] PRIMARY KEY ([ma_giao_dich]),
    CONSTRAINT [FK_giao_dich_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [FK_giao_dich_danh_muc]
        FOREIGN KEY ([ma_danh_muc]) REFERENCES [danh_muc]([ma_danh_muc]) ON DELETE NO ACTION,
    CONSTRAINT [CK_giao_dich_loai]    CHECK ([loai] IN ('THU','CHI')),
    CONSTRAINT [CK_giao_dich_so_tien] CHECK ([so_tien] > 0)
);
GO
CREATE INDEX [IX_giao_dich_nguoi_dung_ngay]
    ON [giao_dich]([ma_nguoi_dung], [ngay_giao_dich] DESC) WHERE [da_xoa] = 0;
CREATE INDEX [IX_giao_dich_nguoi_dung_danh_muc]
    ON [giao_dich]([ma_nguoi_dung], [ma_danh_muc]) WHERE [da_xoa] = 0;
CREATE INDEX [IX_giao_dich_loai]
    ON [giao_dich]([loai]) WHERE [da_xoa] = 0;
GO

-- =============================================================
-- 4. NGÂN SÁCH
-- =============================================================
CREATE TABLE [dbo].[ngan_sach] (
    [ma_ngan_sach]     UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_ngan_sach_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]    UNIQUEIDENTIFIER NOT NULL,
    [ma_danh_muc]      UNIQUEIDENTIFIER NOT NULL,
    [so_tien]          DECIMAL(18,2)   NOT NULL,
    [thang]            TINYINT         NOT NULL,
    [nam]              SMALLINT        NOT NULL,
    [nguong_canh_bao]  DECIMAL(5,2)    NOT NULL CONSTRAINT DF_ngan_sach_nguong DEFAULT 80.00,
    [da_gui_canh_bao]  BIT             NOT NULL CONSTRAINT DF_ngan_sach_da_gui DEFAULT 0,
    [ghi_chu]          NVARCHAR(255)   NULL,
    [ngay_tao]         DATETIME2       NOT NULL CONSTRAINT DF_ngan_sach_ngay_tao DEFAULT SYSUTCDATETIME(),
    [ngay_cap_nhat]    DATETIME2       NULL,
    [da_xoa]           BIT             NOT NULL CONSTRAINT DF_ngan_sach_da_xoa DEFAULT 0,
    CONSTRAINT [PK_ngan_sach] PRIMARY KEY ([ma_ngan_sach]),
    CONSTRAINT [FK_ngan_sach_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [FK_ngan_sach_danh_muc]
        FOREIGN KEY ([ma_danh_muc]) REFERENCES [danh_muc]([ma_danh_muc]) ON DELETE NO ACTION,
    CONSTRAINT [CK_ngan_sach_so_tien] CHECK ([so_tien] > 0),
    CONSTRAINT [CK_ngan_sach_thang]   CHECK ([thang] BETWEEN 1 AND 12),
    CONSTRAINT [CK_ngan_sach_nam]     CHECK ([nam]   BETWEEN 2000 AND 2100),
    CONSTRAINT [CK_ngan_sach_nguong]  CHECK ([nguong_canh_bao] BETWEEN 0 AND 100)
);
GO
CREATE UNIQUE INDEX [UX_ngan_sach_nguoi_dung_danh_muc_ky]
    ON [ngan_sach]([ma_nguoi_dung], [ma_danh_muc], [thang], [nam])
    WHERE [da_xoa] = 0;
CREATE INDEX [IX_ngan_sach_nguoi_dung_ky]
    ON [ngan_sach]([ma_nguoi_dung], [nam], [thang]) WHERE [da_xoa] = 0;
GO

-- =============================================================
-- 5. NHẮC NHỞ
-- =============================================================
CREATE TABLE [dbo].[nhac_nho] (
    [ma_nhac_nho]         UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_nhac_nho_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]       UNIQUEIDENTIFIER NOT NULL,
    [tieu_de]             NVARCHAR(200)  NOT NULL,
    [mo_ta]               NVARCHAR(500)  NULL,
    [so_tien]             DECIMAL(18,2)  NULL,
    [ma_danh_muc]         UNIQUEIDENTIFIER NULL,
    [thoi_gian_nhac]      DATETIME2      NOT NULL,
    [kieu_lap]            VARCHAR(15)    NOT NULL CONSTRAINT DF_nhac_nho_kieu_lap DEFAULT 'KHONG',
    [khoang_lap]          INT            NOT NULL CONSTRAINT DF_nhac_nho_khoang_lap DEFAULT 1,
    [lap_den]             DATETIME2      NULL,
    [hoat_dong]           BIT            NOT NULL CONSTRAINT DF_nhac_nho_hoat_dong DEFAULT 1,
    [da_hoan_thanh]       BIT            NOT NULL CONSTRAINT DF_nhac_nho_hoan_thanh DEFAULT 0,
    [lan_nhac_cuoi]       DATETIME2      NULL,
    [lan_nhac_tiep_theo]  DATETIME2      NULL,
    [ngay_tao]            DATETIME2      NOT NULL CONSTRAINT DF_nhac_nho_ngay_tao DEFAULT SYSUTCDATETIME(),
    [ngay_cap_nhat]       DATETIME2      NULL,
    [da_xoa]              BIT            NOT NULL CONSTRAINT DF_nhac_nho_da_xoa DEFAULT 0,
    CONSTRAINT [PK_nhac_nho] PRIMARY KEY ([ma_nhac_nho]),
    CONSTRAINT [FK_nhac_nho_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [FK_nhac_nho_danh_muc]
        FOREIGN KEY ([ma_danh_muc]) REFERENCES [danh_muc]([ma_danh_muc]) ON DELETE NO ACTION,
    CONSTRAINT [CK_nhac_nho_kieu_lap]
        CHECK ([kieu_lap] IN ('KHONG','HANG_NGAY','HANG_TUAN','HANG_THANG','HANG_NAM'))
);
GO
CREATE INDEX [IX_nhac_nho_nguoi_dung_tiep_theo]
    ON [nhac_nho]([ma_nguoi_dung], [lan_nhac_tiep_theo])
    WHERE [da_xoa] = 0 AND [hoat_dong] = 1;
CREATE INDEX [IX_nhac_nho_den_han]
    ON [nhac_nho]([lan_nhac_tiep_theo])
    WHERE [da_xoa] = 0 AND [hoat_dong] = 1 AND [da_hoan_thanh] = 0;
GO

-- =============================================================
-- 6. THÔNG BÁO
-- =============================================================
CREATE TABLE [dbo].[thong_bao] (
    [ma_thong_bao]       UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_thong_bao_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]      UNIQUEIDENTIFIER NOT NULL,
    [tieu_de]            NVARCHAR(200)  NOT NULL,
    [noi_dung]           NVARCHAR(1000) NOT NULL,
    [loai]               VARCHAR(30)    NOT NULL CONSTRAINT DF_thong_bao_loai DEFAULT 'THONG_TIN',
    [loai_tham_chieu]    VARCHAR(50)    NULL,             -- NGAN_SACH / NHAC_NHO / GIAO_DICH
    [ma_tham_chieu]      UNIQUEIDENTIFIER NULL,
    [da_doc]             BIT            NOT NULL CONSTRAINT DF_thong_bao_da_doc DEFAULT 0,
    [ngay_doc]           DATETIME2      NULL,
    [ngay_tao]           DATETIME2      NOT NULL CONSTRAINT DF_thong_bao_ngay_tao DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_thong_bao] PRIMARY KEY ([ma_thong_bao]),
    CONSTRAINT [FK_thong_bao_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE CASCADE,
    CONSTRAINT [CK_thong_bao_loai]
        CHECK ([loai] IN ('THONG_TIN','CANH_BAO','NGAN_SACH','NHAC_NHO','HE_THONG'))
);
GO
CREATE INDEX [IX_thong_bao_nguoi_dung]
    ON [thong_bao]([ma_nguoi_dung], [ngay_tao] DESC);
CREATE INDEX [IX_thong_bao_nguoi_dung_chua_doc]
    ON [thong_bao]([ma_nguoi_dung], [da_doc]) WHERE [da_doc] = 0;
GO

-- =============================================================
-- 7. NHẬT KÝ THAO TÁC (AUDIT LOG)
-- =============================================================
CREATE TABLE [dbo].[nhat_ky] (
    [ma_nhat_ky]     UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_nhat_ky_ma DEFAULT NEWSEQUENTIALID(),
    [ma_nguoi_dung]  UNIQUEIDENTIFIER NULL,
    [ten_dang_nhap]  NVARCHAR(50)  NULL,
    [hanh_dong]      VARCHAR(50)   NOT NULL,             -- TAO / CAP_NHAT / XOA / DANG_NHAP / DANG_XUAT / XUAT_BAO_CAO
    [loai_doi_tuong] VARCHAR(50)   NOT NULL,             -- NGUOI_DUNG / DANH_MUC / GIAO_DICH / ...
    [ma_doi_tuong]   UNIQUEIDENTIFIER NULL,
    [gia_tri_cu]     NVARCHAR(MAX) NULL,                 -- JSON
    [gia_tri_moi]    NVARCHAR(MAX) NULL,                 -- JSON
    [dia_chi_ip]     NVARCHAR(50)  NULL,
    [ngay_tao]       DATETIME2     NOT NULL CONSTRAINT DF_nhat_ky_ngay_tao DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_nhat_ky] PRIMARY KEY ([ma_nhat_ky]),
    CONSTRAINT [FK_nhat_ky_nguoi_dung]
        FOREIGN KEY ([ma_nguoi_dung]) REFERENCES [nguoi_dung]([ma_nguoi_dung]) ON DELETE NO ACTION
);
GO
CREATE INDEX [IX_nhat_ky_nguoi_dung_ngay]
    ON [nhat_ky]([ma_nguoi_dung], [ngay_tao] DESC);
CREATE INDEX [IX_nhat_ky_doi_tuong]
    ON [nhat_ky]([loai_doi_tuong], [ma_doi_tuong]);
GO

-- =============================================================
-- NHÓM 1: NGƯỜI DÙNG & XÁC THỰC
-- =============================================================

CREATE PROCEDURE [dbo].[sp_nguoi_dung_lay_theo_ten_dang_nhap]
    @ten_dang_nhap NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_nguoi_dung]        AS MaNguoiDung,
        [ten_dang_nhap]        AS TenDangNhap,
        [email]                AS Email,
        [mat_khau_bam]         AS MatKhauBam,
        [ho_ten]               AS HoTen,
        [so_dien_thoai]        AS SoDienThoai,
        [anh_dai_dien]         AS AnhDaiDien,
        [vai_tro]              AS VaiTro,
        [trang_thai]           AS TrangThai,
        [so_lan_dang_nhap_sai] AS SoLanDangNhapSai,
        [khoa_den]             AS KhoaDen,
        [dang_nhap_lan_cuoi]   AS DangNhapLanCuoi,
        [ngay_tao]             AS NgayTao,
        [da_xoa]               AS DaXoa
    FROM [nguoi_dung]
    WHERE [ten_dang_nhap_chuan] = UPPER(@ten_dang_nhap) AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_lay_theo_ma]
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_nguoi_dung]      AS MaNguoiDung,
        [ten_dang_nhap]      AS TenDangNhap,
        [email]              AS Email,
        [ho_ten]             AS HoTen,
        [so_dien_thoai]      AS SoDienThoai,
        [ngay_sinh]          AS NgaySinh,
        [gioi_tinh]          AS GioiTinh,
        [dia_chi]            AS DiaChi,
        [anh_dai_dien]       AS AnhDaiDien,
        [vai_tro]            AS VaiTro,
        [trang_thai]         AS TrangThai,
        [dang_nhap_lan_cuoi] AS DangNhapLanCuoi,
        [ngay_tao]           AS NgayTao,
        [ngay_cap_nhat]      AS NgayCapNhat,
        [da_xoa]             AS DaXoa
    FROM [nguoi_dung]
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_lay_theo_email]
    @email NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_nguoi_dung] AS MaNguoiDung,
        [ten_dang_nhap] AS TenDangNhap,
        [email]         AS Email,
        [ho_ten]        AS HoTen,
        [trang_thai]    AS TrangThai
    FROM [nguoi_dung]
    WHERE [email_chuan] = UPPER(@email) AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_tao_moi]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @ten_dang_nhap NVARCHAR(50),
    @email         NVARCHAR(150),
    @mat_khau_bam  NVARCHAR(500),
    @ho_ten        NVARCHAR(150) = NULL,
    @so_dien_thoai NVARCHAR(20)  = NULL,
    @vai_tro       VARCHAR(20)   = 'USER'
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM [nguoi_dung]
               WHERE [ten_dang_nhap_chuan] = UPPER(@ten_dang_nhap) AND [da_xoa] = 0)
        THROW 50001, N'Tên đăng nhập đã tồn tại.', 1;

    IF EXISTS (SELECT 1 FROM [nguoi_dung]
               WHERE [email_chuan] = UPPER(@email) AND [da_xoa] = 0)
        THROW 50002, N'Email đã tồn tại.', 1;

    INSERT INTO [nguoi_dung]
        ([ma_nguoi_dung],[ten_dang_nhap],[ten_dang_nhap_chuan],[email],[email_chuan],
         [mat_khau_bam],[ho_ten],[so_dien_thoai],[vai_tro])
    VALUES
        (@ma_nguoi_dung, @ten_dang_nhap, UPPER(@ten_dang_nhap),
         @email, UPPER(@email), @mat_khau_bam, @ho_ten, @so_dien_thoai, @vai_tro);
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_cap_nhat]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @ho_ten        NVARCHAR(150) = NULL,
    @so_dien_thoai NVARCHAR(20)  = NULL,
    @ngay_sinh     DATE          = NULL,
    @gioi_tinh     NVARCHAR(10)  = NULL,
    @dia_chi       NVARCHAR(250) = NULL,
    @anh_dai_dien  NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [ho_ten]        = COALESCE(@ho_ten, [ho_ten]),
        [so_dien_thoai] = COALESCE(@so_dien_thoai, [so_dien_thoai]),
        [ngay_sinh]     = COALESCE(@ngay_sinh, [ngay_sinh]),
        [gioi_tinh]     = COALESCE(@gioi_tinh, [gioi_tinh]),
        [dia_chi]       = COALESCE(@dia_chi, [dia_chi]),
        [anh_dai_dien]  = COALESCE(@anh_dai_dien, [anh_dai_dien]),
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_xoa_mem]
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [da_xoa]        = 1,
        [trang_thai]    = 0,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_doi_mat_khau]
    @ma_nguoi_dung    UNIQUEIDENTIFIER,
    @mat_khau_bam_moi NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [mat_khau_bam]  = @mat_khau_bam_moi,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_cap_nhat_dang_nhap_cuoi]
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [dang_nhap_lan_cuoi]   = SYSUTCDATETIME(),
        [so_lan_dang_nhap_sai] = 0,
        [khoa_den]             = NULL
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_tang_so_lan_sai]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @so_giay_khoa  INT = 900
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [so_lan_dang_nhap_sai] = [so_lan_dang_nhap_sai] + 1,
        [khoa_den] = CASE
                        WHEN [so_lan_dang_nhap_sai] + 1 >= 5
                            THEN DATEADD(SECOND, @so_giay_khoa, SYSDATETIMEOFFSET())
                        ELSE [khoa_den]
                     END
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung;
END;
GO

-- Đặt lại mật khẩu (gộp token vào bảng nguoi_dung)
CREATE PROCEDURE [dbo].[sp_nguoi_dung_tao_ma_dat_lai]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @ma_bam        NVARCHAR(200),
    @het_han       DATETIME2
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nguoi_dung]
    SET [ma_dat_lai_mat_khau] = @ma_bam,
        [het_han_dat_lai]     = @het_han,
        [ngay_cap_nhat]       = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_lay_theo_ma_dat_lai]
    @ma_bam NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_nguoi_dung]       AS MaNguoiDung,
        [ten_dang_nhap]       AS TenDangNhap,
        [email]               AS Email,
        [het_han_dat_lai]     AS HetHanDatLai,
        [trang_thai]          AS TrangThai
    FROM [nguoi_dung]
    WHERE [ma_dat_lai_mat_khau] = @ma_bam AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_xac_thuc_ma_dat_lai]
    @ma_bam           NVARCHAR(200),
    @mat_khau_bam_moi NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ma_nguoi_dung UNIQUEIDENTIFIER;
    DECLARE @het_han DATETIME2;

    SELECT @ma_nguoi_dung = [ma_nguoi_dung], @het_han = [het_han_dat_lai]
    FROM [nguoi_dung]
    WHERE [ma_dat_lai_mat_khau] = @ma_bam AND [da_xoa] = 0;

    IF @ma_nguoi_dung IS NULL
        THROW 50011, N'Mã đặt lại mật khẩu không hợp lệ.', 1;

    IF @het_han IS NULL OR @het_han < SYSUTCDATETIME()
        THROW 50012, N'Mã đặt lại mật khẩu đã hết hạn.', 1;

    UPDATE [nguoi_dung]
    SET [mat_khau_bam]        = @mat_khau_bam_moi,
        [ma_dat_lai_mat_khau] = NULL,
        [het_han_dat_lai]     = NULL,
        [so_lan_dang_nhap_sai] = 0,
        [khoa_den]             = NULL,
        [ngay_cap_nhat]       = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung;
END;
GO

CREATE PROCEDURE [dbo].[sp_nguoi_dung_tim_kiem]
    @trang      INT = 1,
    @kich_thuoc INT = 20,
    @tu_khoa    NVARCHAR(150) = '',
    @vai_tro    VARCHAR(20) = NULL,
    @trang_thai BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;
    DECLARE @kw NVARCHAR(160) = N'%' + ISNULL(@tu_khoa, N'') + N'%';

    SELECT
        [ma_nguoi_dung]      AS MaNguoiDung,
        [ten_dang_nhap]      AS TenDangNhap,
        [email]              AS Email,
        [ho_ten]             AS HoTen,
        [so_dien_thoai]      AS SoDienThoai,
        [vai_tro]            AS VaiTro,
        [trang_thai]         AS TrangThai,
        [dang_nhap_lan_cuoi] AS DangNhapLanCuoi,
        [ngay_tao]           AS NgayTao,
        COUNT(*) OVER()      AS TongSoBanGhi
    FROM [nguoi_dung]
    WHERE [da_xoa] = 0
      AND (@vai_tro    IS NULL OR [vai_tro] = @vai_tro)
      AND (@trang_thai IS NULL OR [trang_thai] = @trang_thai)
      AND ([ten_dang_nhap] LIKE @kw OR [email] LIKE @kw OR ISNULL([ho_ten], N'') LIKE @kw)
    ORDER BY [ngay_tao] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

-- =============================================================
-- NHÓM 2: DANH MỤC
-- =============================================================

CREATE PROCEDURE [dbo].[sp_danh_muc_tao]
    @ma_danh_muc   UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER = NULL,
    @ten_danh_muc  NVARCHAR(100),
    @loai          VARCHAR(3),
    @mo_ta         NVARCHAR(255) = NULL,
    @bieu_tuong    NVARCHAR(50)  = NULL,
    @mau_sac       NVARCHAR(20)  = NULL,
    @thu_tu        INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [danh_muc]
        ([ma_danh_muc],[ma_nguoi_dung],[ten_danh_muc],[ten_danh_muc_chuan],
         [loai],[mo_ta],[bieu_tuong],[mau_sac],[thu_tu],[la_he_thong],[hoat_dong])
    VALUES
        (@ma_danh_muc, @ma_nguoi_dung, @ten_danh_muc, UPPER(@ten_danh_muc),
         @loai, @mo_ta, @bieu_tuong, @mau_sac, @thu_tu,
         CASE WHEN @ma_nguoi_dung IS NULL THEN 1 ELSE 0 END, 1);
END;
GO

CREATE PROCEDURE [dbo].[sp_danh_muc_cap_nhat]
    @ma_danh_muc   UNIQUEIDENTIFIER,
    @ten_danh_muc  NVARCHAR(100) = NULL,
    @mo_ta         NVARCHAR(255) = NULL,
    @bieu_tuong    NVARCHAR(50)  = NULL,
    @mau_sac       NVARCHAR(20)  = NULL,
    @thu_tu        INT           = NULL,
    @hoat_dong     BIT           = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [danh_muc]
    SET [ten_danh_muc]       = COALESCE(@ten_danh_muc, [ten_danh_muc]),
        [ten_danh_muc_chuan] = COALESCE(UPPER(@ten_danh_muc), [ten_danh_muc_chuan]),
        [mo_ta]              = COALESCE(@mo_ta, [mo_ta]),
        [bieu_tuong]         = COALESCE(@bieu_tuong, [bieu_tuong]),
        [mau_sac]            = COALESCE(@mau_sac, [mau_sac]),
        [thu_tu]             = COALESCE(@thu_tu, [thu_tu]),
        [hoat_dong]          = COALESCE(@hoat_dong, [hoat_dong]),
        [ngay_cap_nhat]      = SYSUTCDATETIME()
    WHERE [ma_danh_muc] = @ma_danh_muc
      AND [da_xoa] = 0
      AND [la_he_thong] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_danh_muc_xoa_mem]
    @ma_danh_muc UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [danh_muc]
    SET [da_xoa]        = 1,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_danh_muc] = @ma_danh_muc
      AND [da_xoa] = 0
      AND [la_he_thong] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_danh_muc_lay_theo_ma]
    @ma_danh_muc UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_danh_muc]     AS MaDanhMuc,
        [ma_nguoi_dung]   AS MaNguoiDung,
        [ten_danh_muc]    AS TenDanhMuc,
        [loai]            AS Loai,
        [mo_ta]           AS MoTa,
        [bieu_tuong]      AS BieuTuong,
        [mau_sac]         AS MauSac,
        [thu_tu]          AS ThuTu,
        [hoat_dong]       AS HoatDong,
        [la_he_thong]     AS LaHeThong,
        [ngay_tao]        AS NgayTao,
        [ngay_cap_nhat]   AS NgayCapNhat
    FROM [danh_muc]
    WHERE [ma_danh_muc] = @ma_danh_muc AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_danh_muc_lay_tat_ca]
    @ma_nguoi_dung UNIQUEIDENTIFIER = NULL,
    @loai          VARCHAR(3) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_danh_muc]   AS MaDanhMuc,
        [ma_nguoi_dung] AS MaNguoiDung,
        [ten_danh_muc]  AS TenDanhMuc,
        [loai]          AS Loai,
        [mo_ta]         AS MoTa,
        [bieu_tuong]    AS BieuTuong,
        [mau_sac]       AS MauSac,
        [thu_tu]        AS ThuTu,
        [hoat_dong]     AS HoatDong,
        [la_he_thong]   AS LaHeThong
    FROM [danh_muc]
    WHERE [da_xoa] = 0
      AND ([ma_nguoi_dung] IS NULL OR [ma_nguoi_dung] = @ma_nguoi_dung)
      AND (@loai IS NULL OR [loai] = @loai)
    ORDER BY [la_he_thong] DESC, [thu_tu], [ten_danh_muc];
END;
GO

CREATE PROCEDURE [dbo].[sp_danh_muc_tim_kiem]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @trang         INT = 1,
    @kich_thuoc    INT = 20,
    @tu_khoa       NVARCHAR(150) = '',
    @loai          VARCHAR(3) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;
    DECLARE @kw NVARCHAR(160) = N'%' + ISNULL(@tu_khoa, N'') + N'%';

    SELECT
        [ma_danh_muc]   AS MaDanhMuc,
        [ma_nguoi_dung] AS MaNguoiDung,
        [ten_danh_muc]  AS TenDanhMuc,
        [loai]          AS Loai,
        [mo_ta]         AS MoTa,
        [bieu_tuong]    AS BieuTuong,
        [mau_sac]       AS MauSac,
        [thu_tu]        AS ThuTu,
        [hoat_dong]     AS HoatDong,
        [la_he_thong]   AS LaHeThong,
        [ngay_tao]      AS NgayTao,
        COUNT(*) OVER() AS TongSoBanGhi
    FROM [danh_muc]
    WHERE [da_xoa] = 0
      AND ([ma_nguoi_dung] IS NULL OR [ma_nguoi_dung] = @ma_nguoi_dung)
      AND (@loai IS NULL OR [loai] = @loai)
      AND ([ten_danh_muc] LIKE @kw)
    ORDER BY [la_he_thong] DESC, [thu_tu], [ten_danh_muc]
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

-- =============================================================
-- NHÓM 3: GIAO DỊCH
-- =============================================================

CREATE PROCEDURE [dbo].[sp_giao_dich_tao]
    @ma_giao_dich           UNIQUEIDENTIFIER,
    @ma_nguoi_dung          UNIQUEIDENTIFIER,
    @ma_danh_muc            UNIQUEIDENTIFIER,
    @loai                   VARCHAR(3),
    @so_tien                DECIMAL(18,2),
    @ngay_giao_dich         DATETIME2,
    @mo_ta                  NVARCHAR(500) = NULL,
    @phuong_thuc_thanh_toan NVARCHAR(50)  = NULL,
    @dia_diem               NVARCHAR(200) = NULL,
    @nhan                   NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [giao_dich]
        ([ma_giao_dich],[ma_nguoi_dung],[ma_danh_muc],[loai],[so_tien],
         [ngay_giao_dich],[mo_ta],[phuong_thuc_thanh_toan],[dia_diem],[nhan])
    VALUES
        (@ma_giao_dich, @ma_nguoi_dung, @ma_danh_muc, @loai, @so_tien,
         @ngay_giao_dich, @mo_ta, @phuong_thuc_thanh_toan, @dia_diem, @nhan);
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_cap_nhat]
    @ma_giao_dich           UNIQUEIDENTIFIER,
    @ma_nguoi_dung          UNIQUEIDENTIFIER,
    @ma_danh_muc            UNIQUEIDENTIFIER = NULL,
    @loai                   VARCHAR(3)       = NULL,
    @so_tien                DECIMAL(18,2)    = NULL,
    @ngay_giao_dich         DATETIME2        = NULL,
    @mo_ta                  NVARCHAR(500)    = NULL,
    @phuong_thuc_thanh_toan NVARCHAR(50)     = NULL,
    @dia_diem               NVARCHAR(200)    = NULL,
    @nhan                   NVARCHAR(500)    = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [giao_dich]
    SET [ma_danh_muc]            = COALESCE(@ma_danh_muc, [ma_danh_muc]),
        [loai]                   = COALESCE(@loai, [loai]),
        [so_tien]                = COALESCE(@so_tien, [so_tien]),
        [ngay_giao_dich]         = COALESCE(@ngay_giao_dich, [ngay_giao_dich]),
        [mo_ta]                  = COALESCE(@mo_ta, [mo_ta]),
        [phuong_thuc_thanh_toan] = COALESCE(@phuong_thuc_thanh_toan, [phuong_thuc_thanh_toan]),
        [dia_diem]               = COALESCE(@dia_diem, [dia_diem]),
        [nhan]                   = COALESCE(@nhan, [nhan]),
        [ngay_cap_nhat]          = SYSUTCDATETIME()
    WHERE [ma_giao_dich] = @ma_giao_dich
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_xoa_mem]
    @ma_giao_dich  UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [giao_dich]
    SET [da_xoa]        = 1,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_giao_dich] = @ma_giao_dich
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_lay_theo_ma]
    @ma_giao_dich  UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        g.[ma_giao_dich]           AS MaGiaoDich,
        g.[ma_nguoi_dung]          AS MaNguoiDung,
        g.[ma_danh_muc]            AS MaDanhMuc,
        d.[ten_danh_muc]           AS TenDanhMuc,
        g.[loai]                   AS Loai,
        g.[so_tien]                AS SoTien,
        g.[ngay_giao_dich]         AS NgayGiaoDich,
        g.[mo_ta]                  AS MoTa,
        g.[phuong_thuc_thanh_toan] AS PhuongThucThanhToan,
        g.[dia_diem]               AS DiaDiem,
        g.[nhan]                   AS Nhan,
        g.[ngay_tao]               AS NgayTao,
        g.[ngay_cap_nhat]          AS NgayCapNhat
    FROM [giao_dich] g
    LEFT JOIN [danh_muc] d ON d.[ma_danh_muc] = g.[ma_danh_muc]
    WHERE g.[ma_giao_dich] = @ma_giao_dich
      AND g.[ma_nguoi_dung] = @ma_nguoi_dung
      AND g.[da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_tim_kiem]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @trang         INT = 1,
    @kich_thuoc    INT = 20,
    @tu_ngay       DATETIME2 = NULL,
    @den_ngay      DATETIME2 = NULL,
    @loai          VARCHAR(3) = NULL,
    @ma_danh_muc   UNIQUEIDENTIFIER = NULL,
    @tu_khoa       NVARCHAR(200) = '',
    @so_tien_min   DECIMAL(18,2) = NULL,
    @so_tien_max   DECIMAL(18,2) = NULL,
    @sap_xep       VARCHAR(30) = 'ngay_giao_dich',
    @chieu         VARCHAR(4)  = 'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;
    DECLARE @kw NVARCHAR(210) = N'%' + ISNULL(@tu_khoa, N'') + N'%';

    ;WITH CTE AS (
        SELECT g.[ma_giao_dich]           AS MaGiaoDich,
               g.[ma_danh_muc]            AS MaDanhMuc,
               d.[ten_danh_muc]           AS TenDanhMuc,
               g.[loai]                   AS Loai,
               g.[so_tien]                AS SoTien,
               g.[ngay_giao_dich]         AS NgayGiaoDich,
               g.[mo_ta]                  AS MoTa,
               g.[phuong_thuc_thanh_toan] AS PhuongThucThanhToan,
               g.[nhan]                   AS Nhan,
               COUNT(*) OVER()            AS TongSoBanGhi
        FROM [giao_dich] g
        LEFT JOIN [danh_muc] d ON d.[ma_danh_muc] = g.[ma_danh_muc]
        WHERE g.[ma_nguoi_dung] = @ma_nguoi_dung
          AND g.[da_xoa] = 0
          AND (@tu_ngay    IS NULL OR g.[ngay_giao_dich] >= @tu_ngay)
          AND (@den_ngay   IS NULL OR g.[ngay_giao_dich] <= @den_ngay)
          AND (@loai       IS NULL OR g.[loai] = @loai)
          AND (@ma_danh_muc IS NULL OR g.[ma_danh_muc] = @ma_danh_muc)
          AND (@so_tien_min IS NULL OR g.[so_tien] >= @so_tien_min)
          AND (@so_tien_max IS NULL OR g.[so_tien] <= @so_tien_max)
          AND (ISNULL(g.[mo_ta], N'') LIKE @kw OR ISNULL(g.[nhan], N'') LIKE @kw)
    )
    SELECT *
    FROM CTE
    ORDER BY
        CASE WHEN @chieu = 'ASC'  AND @sap_xep = 'ngay_giao_dich' THEN [NgayGiaoDich] END ASC,
        CASE WHEN @chieu = 'DESC' AND @sap_xep = 'ngay_giao_dich' THEN [NgayGiaoDich] END DESC,
        CASE WHEN @chieu = 'ASC'  AND @sap_xep = 'so_tien'        THEN [SoTien]       END ASC,
        CASE WHEN @chieu = 'DESC' AND @sap_xep = 'so_tien'        THEN [SoTien]       END DESC,
        [NgayGiaoDich] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_tong_hop_theo_danh_muc]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @tu_ngay       DATETIME2,
    @den_ngay      DATETIME2,
    @loai          VARCHAR(3) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        g.[ma_danh_muc]  AS MaDanhMuc,
        d.[ten_danh_muc] AS TenDanhMuc,
        d.[mau_sac]      AS MauSac,
        d.[bieu_tuong]   AS BieuTuong,
        g.[loai]         AS Loai,
        SUM(g.[so_tien]) AS TongSoTien,
        COUNT(*)         AS SoGiaoDich
    FROM [giao_dich] g
    LEFT JOIN [danh_muc] d ON d.[ma_danh_muc] = g.[ma_danh_muc]
    WHERE g.[ma_nguoi_dung] = @ma_nguoi_dung
      AND g.[da_xoa] = 0
      AND g.[ngay_giao_dich] >= @tu_ngay
      AND g.[ngay_giao_dich] <= @den_ngay
      AND (@loai IS NULL OR g.[loai] = @loai)
    GROUP BY g.[ma_danh_muc], d.[ten_danh_muc], d.[mau_sac], d.[bieu_tuong], g.[loai]
    ORDER BY SUM(g.[so_tien]) DESC;
END;
GO

CREATE PROCEDURE [dbo].[sp_giao_dich_bao_cao_theo_thang]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @nam           SMALLINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        MONTH(g.[ngay_giao_dich]) AS Thang,
        YEAR(g.[ngay_giao_dich])  AS Nam,
        SUM(CASE WHEN g.[loai] = 'THU' THEN g.[so_tien] ELSE 0 END) AS TongThu,
        SUM(CASE WHEN g.[loai] = 'CHI' THEN g.[so_tien] ELSE 0 END) AS TongChi,
        SUM(CASE WHEN g.[loai] = 'THU' THEN g.[so_tien] ELSE -g.[so_tien] END) AS ChenhLech,
        COUNT(*) AS SoGiaoDich
    FROM [giao_dich] g
    WHERE g.[ma_nguoi_dung] = @ma_nguoi_dung
      AND g.[da_xoa] = 0
      AND YEAR(g.[ngay_giao_dich]) = @nam
    GROUP BY YEAR(g.[ngay_giao_dich]), MONTH(g.[ngay_giao_dich])
    ORDER BY Thang;
END;
GO

-- =============================================================
-- NHÓM 4: NGÂN SÁCH
-- =============================================================

CREATE PROCEDURE [dbo].[sp_ngan_sach_tao]
    @ma_ngan_sach    UNIQUEIDENTIFIER,
    @ma_nguoi_dung   UNIQUEIDENTIFIER,
    @ma_danh_muc     UNIQUEIDENTIFIER,
    @so_tien         DECIMAL(18,2),
    @thang           TINYINT,
    @nam             SMALLINT,
    @nguong_canh_bao DECIMAL(5,2) = 80.00,
    @ghi_chu         NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [ngan_sach]
        ([ma_ngan_sach],[ma_nguoi_dung],[ma_danh_muc],[so_tien],
         [thang],[nam],[nguong_canh_bao],[ghi_chu])
    VALUES
        (@ma_ngan_sach, @ma_nguoi_dung, @ma_danh_muc, @so_tien,
         @thang, @nam, @nguong_canh_bao, @ghi_chu);
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_cap_nhat]
    @ma_ngan_sach    UNIQUEIDENTIFIER,
    @ma_nguoi_dung   UNIQUEIDENTIFIER,
    @so_tien         DECIMAL(18,2) = NULL,
    @nguong_canh_bao DECIMAL(5,2)  = NULL,
    @ghi_chu         NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [ngan_sach]
    SET [so_tien]         = COALESCE(@so_tien, [so_tien]),
        [nguong_canh_bao] = COALESCE(@nguong_canh_bao, [nguong_canh_bao]),
        [ghi_chu]         = COALESCE(@ghi_chu, [ghi_chu]),
        [ngay_cap_nhat]   = SYSUTCDATETIME()
    WHERE [ma_ngan_sach] = @ma_ngan_sach
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_xoa_mem]
    @ma_ngan_sach  UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [ngan_sach]
    SET [da_xoa]        = 1,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_ngan_sach] = @ma_ngan_sach
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_lay_theo_ma]
    @ma_ngan_sach  UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_ngan_sach]     AS MaNganSach,
        [ma_nguoi_dung]    AS MaNguoiDung,
        [ma_danh_muc]      AS MaDanhMuc,
        [so_tien]          AS SoTien,
        [thang]            AS Thang,
        [nam]              AS Nam,
        [nguong_canh_bao]  AS NguongCanhBao,
        [da_gui_canh_bao]  AS DaGuiCanhBao,
        [ghi_chu]          AS GhiChu,
        [ngay_tao]         AS NgayTao,
        [ngay_cap_nhat]    AS NgayCapNhat
    FROM [ngan_sach]
    WHERE [ma_ngan_sach] = @ma_ngan_sach
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_tim_kiem]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @trang         INT = 1,
    @kich_thuoc    INT = 20,
    @thang         TINYINT  = NULL,
    @nam           SMALLINT = NULL,
    @ma_danh_muc   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;
    ;WITH CTE AS (
        SELECT b.[ma_ngan_sach]    AS MaNganSach,
               b.[ma_danh_muc]     AS MaDanhMuc,
               c.[ten_danh_muc]    AS TenDanhMuc,
               b.[so_tien]         AS SoTien,
               b.[thang]           AS Thang,
               b.[nam]             AS Nam,
               b.[nguong_canh_bao] AS NguongCanhBao,
               b.[da_gui_canh_bao] AS DaGuiCanhBao,
               b.[ghi_chu]         AS GhiChu,
               b.[ngay_tao]        AS NgayTao,
               ISNULL((
                   SELECT SUM(g.[so_tien])
                   FROM [giao_dich] g
                   WHERE g.[ma_nguoi_dung] = b.[ma_nguoi_dung]
                     AND g.[ma_danh_muc]   = b.[ma_danh_muc]
                     AND g.[loai] = 'CHI'
                     AND g.[da_xoa] = 0
                     AND MONTH(g.[ngay_giao_dich]) = b.[thang]
                     AND YEAR(g.[ngay_giao_dich])  = b.[nam]
               ), 0) AS DaChi,
               COUNT(*) OVER() AS TongSoBanGhi
        FROM [ngan_sach] b
        LEFT JOIN [danh_muc] c ON c.[ma_danh_muc] = b.[ma_danh_muc]
        WHERE b.[ma_nguoi_dung] = @ma_nguoi_dung
          AND b.[da_xoa] = 0
          AND (@thang IS NULL OR b.[thang] = @thang)
          AND (@nam   IS NULL OR b.[nam]   = @nam)
          AND (@ma_danh_muc IS NULL OR b.[ma_danh_muc] = @ma_danh_muc)
    )
    SELECT *,
           CASE WHEN [SoTien] > 0
                THEN CAST([DaChi] * 100.0 / [SoTien] AS DECIMAL(6,2))
                ELSE 0 END AS TyLeSuDung
    FROM CTE
    ORDER BY [Nam] DESC, [Thang] DESC, [NgayTao] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_kiem_tra_canh_bao]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @thang         TINYINT,
    @nam           SMALLINT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        b.[ma_ngan_sach]    AS MaNganSach,
        b.[ma_danh_muc]     AS MaDanhMuc,
        c.[ten_danh_muc]    AS TenDanhMuc,
        b.[so_tien]         AS SoTien,
        b.[nguong_canh_bao] AS NguongCanhBao,
        b.[da_gui_canh_bao] AS DaGuiCanhBao,
        ISNULL(SUM(g.[so_tien]), 0) AS DaChi,
        CASE WHEN b.[so_tien] > 0
             THEN CAST(ISNULL(SUM(g.[so_tien]), 0) * 100.0 / b.[so_tien] AS DECIMAL(6,2))
             ELSE 0 END AS TyLeSuDung
    FROM [ngan_sach] b
    LEFT JOIN [danh_muc] c ON c.[ma_danh_muc] = b.[ma_danh_muc]
    LEFT JOIN [giao_dich] g
        ON g.[ma_nguoi_dung] = b.[ma_nguoi_dung]
       AND g.[ma_danh_muc]   = b.[ma_danh_muc]
       AND g.[loai] = 'CHI'
       AND g.[da_xoa] = 0
       AND MONTH(g.[ngay_giao_dich]) = b.[thang]
       AND YEAR(g.[ngay_giao_dich])  = b.[nam]
    WHERE b.[ma_nguoi_dung] = @ma_nguoi_dung
      AND b.[thang] = @thang
      AND b.[nam]   = @nam
      AND b.[da_xoa] = 0
    GROUP BY b.[ma_ngan_sach], b.[ma_danh_muc], c.[ten_danh_muc],
             b.[so_tien], b.[nguong_canh_bao], b.[da_gui_canh_bao]
    HAVING ISNULL(SUM(g.[so_tien]), 0) * 100.0 / b.[so_tien] >= b.[nguong_canh_bao];
END;
GO

CREATE PROCEDURE [dbo].[sp_ngan_sach_danh_dau_da_gui_canh_bao]
    @ma_ngan_sach UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [ngan_sach]
    SET [da_gui_canh_bao] = 1,
        [ngay_cap_nhat]   = SYSUTCDATETIME()
    WHERE [ma_ngan_sach] = @ma_ngan_sach;
END;
GO

-- =============================================================
-- NHÓM 5: NHẮC NHỞ
-- =============================================================

CREATE PROCEDURE [dbo].[sp_nhac_nho_tao]
    @ma_nhac_nho    UNIQUEIDENTIFIER,
    @ma_nguoi_dung  UNIQUEIDENTIFIER,
    @tieu_de        NVARCHAR(200),
    @mo_ta          NVARCHAR(500) = NULL,
    @so_tien        DECIMAL(18,2) = NULL,
    @ma_danh_muc    UNIQUEIDENTIFIER = NULL,
    @thoi_gian_nhac DATETIME2,
    @kieu_lap       VARCHAR(15) = 'KHONG',
    @khoang_lap     INT = 1,
    @lap_den        DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [nhac_nho]
        ([ma_nhac_nho],[ma_nguoi_dung],[tieu_de],[mo_ta],[so_tien],[ma_danh_muc],
         [thoi_gian_nhac],[kieu_lap],[khoang_lap],[lap_den],[lan_nhac_tiep_theo])
    VALUES
        (@ma_nhac_nho, @ma_nguoi_dung, @tieu_de, @mo_ta, @so_tien, @ma_danh_muc,
         @thoi_gian_nhac, @kieu_lap, @khoang_lap, @lap_den, @thoi_gian_nhac);
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_cap_nhat]
    @ma_nhac_nho    UNIQUEIDENTIFIER,
    @ma_nguoi_dung  UNIQUEIDENTIFIER,
    @tieu_de        NVARCHAR(200) = NULL,
    @mo_ta          NVARCHAR(500) = NULL,
    @so_tien        DECIMAL(18,2) = NULL,
    @ma_danh_muc    UNIQUEIDENTIFIER = NULL,
    @thoi_gian_nhac DATETIME2     = NULL,
    @kieu_lap       VARCHAR(15)   = NULL,
    @khoang_lap     INT           = NULL,
    @lap_den        DATETIME2     = NULL,
    @hoat_dong      BIT           = NULL,
    @da_hoan_thanh  BIT           = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nhac_nho]
    SET [tieu_de]            = COALESCE(@tieu_de, [tieu_de]),
        [mo_ta]              = COALESCE(@mo_ta, [mo_ta]),
        [so_tien]            = COALESCE(@so_tien, [so_tien]),
        [ma_danh_muc]        = COALESCE(@ma_danh_muc, [ma_danh_muc]),
        [thoi_gian_nhac]     = COALESCE(@thoi_gian_nhac, [thoi_gian_nhac]),
        [kieu_lap]           = COALESCE(@kieu_lap, [kieu_lap]),
        [khoang_lap]         = COALESCE(@khoang_lap, [khoang_lap]),
        [lap_den]            = COALESCE(@lap_den, [lap_den]),
        [hoat_dong]          = COALESCE(@hoat_dong, [hoat_dong]),
        [da_hoan_thanh]      = COALESCE(@da_hoan_thanh, [da_hoan_thanh]),
        [lan_nhac_tiep_theo] = CASE
                                  WHEN @da_hoan_thanh = 1 THEN NULL
                                  WHEN @thoi_gian_nhac IS NOT NULL THEN @thoi_gian_nhac
                                  ELSE [lan_nhac_tiep_theo]
                               END,
        [ngay_cap_nhat]      = SYSUTCDATETIME()
    WHERE [ma_nhac_nho] = @ma_nhac_nho
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_xoa_mem]
    @ma_nhac_nho   UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nhac_nho]
    SET [da_xoa]        = 1,
        [ngay_cap_nhat] = SYSUTCDATETIME()
    WHERE [ma_nhac_nho] = @ma_nhac_nho
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_lay_theo_ma]
    @ma_nhac_nho   UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        [ma_nhac_nho]        AS MaNhacNho,
        [ma_nguoi_dung]      AS MaNguoiDung,
        [tieu_de]            AS TieuDe,
        [mo_ta]              AS MoTa,
        [so_tien]            AS SoTien,
        [ma_danh_muc]        AS MaDanhMuc,
        [thoi_gian_nhac]     AS ThoiGianNhac,
        [kieu_lap]           AS KieuLap,
        [khoang_lap]         AS KhoangLap,
        [lap_den]            AS LapDen,
        [hoat_dong]          AS HoatDong,
        [da_hoan_thanh]      AS DaHoanThanh,
        [lan_nhac_cuoi]      AS LanNhacCuoi,
        [lan_nhac_tiep_theo] AS LanNhacTiepTheo,
        [ngay_tao]           AS NgayTao,
        [ngay_cap_nhat]      AS NgayCapNhat
    FROM [nhac_nho]
    WHERE [ma_nhac_nho] = @ma_nhac_nho
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_tim_kiem]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @trang         INT = 1,
    @kich_thuoc    INT = 20,
    @hoat_dong     BIT = NULL,
    @da_hoan_thanh BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;

    SELECT
        [ma_nhac_nho]        AS MaNhacNho,
        [tieu_de]            AS TieuDe,
        [mo_ta]              AS MoTa,
        [so_tien]            AS SoTien,
        [ma_danh_muc]        AS MaDanhMuc,
        [thoi_gian_nhac]     AS ThoiGianNhac,
        [kieu_lap]           AS KieuLap,
        [hoat_dong]          AS HoatDong,
        [da_hoan_thanh]      AS DaHoanThanh,
        [lan_nhac_tiep_theo] AS LanNhacTiepTheo,
        [ngay_tao]           AS NgayTao,
        COUNT(*) OVER()      AS TongSoBanGhi
    FROM [nhac_nho]
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_xoa] = 0
      AND (@hoat_dong     IS NULL OR [hoat_dong] = @hoat_dong)
      AND (@da_hoan_thanh IS NULL OR [da_hoan_thanh] = @da_hoan_thanh)
    ORDER BY [lan_nhac_tiep_theo] ASC, [ngay_tao] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_lay_den_han]
    @thoi_diem DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @t DATETIME2 = ISNULL(@thoi_diem, SYSUTCDATETIME());
    SELECT
        [ma_nhac_nho]        AS MaNhacNho,
        [ma_nguoi_dung]      AS MaNguoiDung,
        [tieu_de]            AS TieuDe,
        [mo_ta]              AS MoTa,
        [so_tien]            AS SoTien,
        [ma_danh_muc]        AS MaDanhMuc,
        [thoi_gian_nhac]     AS ThoiGianNhac,
        [kieu_lap]           AS KieuLap,
        [khoang_lap]         AS KhoangLap,
        [lap_den]            AS LapDen,
        [lan_nhac_tiep_theo] AS LanNhacTiepTheo
    FROM [nhac_nho]
    WHERE [da_xoa] = 0
      AND [hoat_dong] = 1
      AND [da_hoan_thanh] = 0
      AND [lan_nhac_tiep_theo] IS NOT NULL
      AND [lan_nhac_tiep_theo] <= @t
    ORDER BY [lan_nhac_tiep_theo];
END;
GO

CREATE PROCEDURE [dbo].[sp_nhac_nho_danh_dau_da_nhac]
    @ma_nhac_nho        UNIQUEIDENTIFIER,
    @lan_nhac_cuoi      DATETIME2,
    @lan_nhac_tiep_theo DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [nhac_nho]
    SET [lan_nhac_cuoi]      = @lan_nhac_cuoi,
        [lan_nhac_tiep_theo] = @lan_nhac_tiep_theo,
        [hoat_dong]          = CASE WHEN @lan_nhac_tiep_theo IS NULL THEN 0 ELSE [hoat_dong] END
    WHERE [ma_nhac_nho] = @ma_nhac_nho;
END;
GO

-- =============================================================
-- NHÓM 6: THÔNG BÁO
-- =============================================================

CREATE PROCEDURE [dbo].[sp_thong_bao_tao]
    @ma_thong_bao    UNIQUEIDENTIFIER,
    @ma_nguoi_dung   UNIQUEIDENTIFIER,
    @tieu_de         NVARCHAR(200),
    @noi_dung        NVARCHAR(1000),
    @loai            VARCHAR(30) = 'THONG_TIN',
    @loai_tham_chieu VARCHAR(50) = NULL,
    @ma_tham_chieu   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [thong_bao]
        ([ma_thong_bao],[ma_nguoi_dung],[tieu_de],[noi_dung],[loai],
         [loai_tham_chieu],[ma_tham_chieu])
    VALUES
        (@ma_thong_bao, @ma_nguoi_dung, @tieu_de, @noi_dung, @loai,
         @loai_tham_chieu, @ma_tham_chieu);
END;
GO

CREATE PROCEDURE [dbo].[sp_thong_bao_lay_theo_nguoi_dung]
    @ma_nguoi_dung UNIQUEIDENTIFIER,
    @trang         INT = 1,
    @kich_thuoc    INT = 20,
    @chi_chua_doc  BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;

    SELECT
        [ma_thong_bao]    AS MaThongBao,
        [ma_nguoi_dung]   AS MaNguoiDung,
        [tieu_de]         AS TieuDe,
        [noi_dung]        AS NoiDung,
        [loai]            AS Loai,
        [loai_tham_chieu] AS LoaiThamChieu,
        [ma_tham_chieu]   AS MaThamChieu,
        [da_doc]          AS DaDoc,
        [ngay_doc]        AS NgayDoc,
        [ngay_tao]        AS NgayTao,
        COUNT(*) OVER()   AS TongSoBanGhi
    FROM [thong_bao]
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung
      AND (@chi_chua_doc = 0 OR [da_doc] = 0)
    ORDER BY [ngay_tao] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO

CREATE PROCEDURE [dbo].[sp_thong_bao_danh_dau_da_doc]
    @ma_thong_bao  UNIQUEIDENTIFIER,
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [thong_bao]
    SET [da_doc]   = 1,
        [ngay_doc] = SYSUTCDATETIME()
    WHERE [ma_thong_bao] = @ma_thong_bao
      AND [ma_nguoi_dung] = @ma_nguoi_dung
      AND [da_doc] = 0;
END;
GO

CREATE PROCEDURE [dbo].[sp_thong_bao_danh_dau_tat_ca_da_doc]
    @ma_nguoi_dung UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [thong_bao]
    SET [da_doc]   = 1,
        [ngay_doc] = SYSUTCDATETIME()
    WHERE [ma_nguoi_dung] = @ma_nguoi_dung AND [da_doc] = 0;
END;
GO

-- =============================================================
-- NHÓM 7: NHẬT KÝ
-- =============================================================

CREATE PROCEDURE [dbo].[sp_nhat_ky_tao]
    @ma_nhat_ky     UNIQUEIDENTIFIER,
    @ma_nguoi_dung  UNIQUEIDENTIFIER = NULL,
    @ten_dang_nhap  NVARCHAR(50)  = NULL,
    @hanh_dong      VARCHAR(50),
    @loai_doi_tuong VARCHAR(50),
    @ma_doi_tuong   UNIQUEIDENTIFIER = NULL,
    @gia_tri_cu     NVARCHAR(MAX) = NULL,
    @gia_tri_moi    NVARCHAR(MAX) = NULL,
    @dia_chi_ip     NVARCHAR(50)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [nhat_ky]
        ([ma_nhat_ky],[ma_nguoi_dung],[ten_dang_nhap],[hanh_dong],
         [loai_doi_tuong],[ma_doi_tuong],[gia_tri_cu],[gia_tri_moi],[dia_chi_ip])
    VALUES
        (@ma_nhat_ky, @ma_nguoi_dung, @ten_dang_nhap, @hanh_dong,
         @loai_doi_tuong, @ma_doi_tuong, @gia_tri_cu, @gia_tri_moi, @dia_chi_ip);
END;
GO

CREATE PROCEDURE [dbo].[sp_nhat_ky_tim_kiem]
    @trang          INT = 1,
    @kich_thuoc     INT = 50,
    @ma_nguoi_dung  UNIQUEIDENTIFIER = NULL,
    @loai_doi_tuong VARCHAR(50) = NULL,
    @hanh_dong      VARCHAR(50) = NULL,
    @tu_ngay        DATETIME2 = NULL,
    @den_ngay       DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bo_qua INT = (@trang - 1) * @kich_thuoc;

    SELECT
        [ma_nhat_ky]     AS MaNhatKy,
        [ma_nguoi_dung]  AS MaNguoiDung,
        [ten_dang_nhap]  AS TenDangNhap,
        [hanh_dong]      AS HanhDong,
        [loai_doi_tuong] AS LoaiDoiTuong,
        [ma_doi_tuong]   AS MaDoiTuong,
        [gia_tri_cu]     AS GiaTriCu,
        [gia_tri_moi]    AS GiaTriMoi,
        [dia_chi_ip]     AS DiaChiIp,
        [ngay_tao]       AS NgayTao,
        COUNT(*) OVER()  AS TongSoBanGhi
    FROM [nhat_ky]
    WHERE (@ma_nguoi_dung  IS NULL OR [ma_nguoi_dung]  = @ma_nguoi_dung)
      AND (@loai_doi_tuong IS NULL OR [loai_doi_tuong] = @loai_doi_tuong)
      AND (@hanh_dong      IS NULL OR [hanh_dong]      = @hanh_dong)
      AND (@tu_ngay        IS NULL OR [ngay_tao] >= @tu_ngay)
      AND (@den_ngay       IS NULL OR [ngay_tao] <= @den_ngay)
    ORDER BY [ngay_tao] DESC
    OFFSET @bo_qua ROWS FETCH NEXT @kich_thuoc ROWS ONLY;
END;
GO