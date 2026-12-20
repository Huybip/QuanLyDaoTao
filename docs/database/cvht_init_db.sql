/* =====================================================================
   CVHT - Cổng quản lý Cố vấn học tập
   INIT DB (file duy nhất) - SQL Server 2016+
   Phạm vi: toàn bộ 258 chức năng (26 nhóm), gồm cả Giai đoạn 2:
            CVHT-25 Khóa luận/đồ án & NCKH sinh viên, CVHT-26 Chatbot hỗ trợ CVHT/SV.

   Cấu trúc:
     PHẦN 0  Bảng tái sử dụng lõi (tổ chức, sinh viên, lớp, cán bộ)
     NHÓM A  Nền tảng & phân quyền (tài khoản, kỳ học, danh mục, quy chế, phân công, RBAC, audit, file)
     NHÓM B  Cảnh báo (kết quả học tập tổng hợp, chỉ số, quy tắc, lần chạy, cảnh báo)
     NHÓM C  Tư vấn & xử lý (phụ huynh, lịch hẹn, phiếu tư vấn, nhiệm vụ, yêu cầu, Case, kế hoạch học tập)
     NHÓM D  Hoạt động, thông báo, tài liệu
     PHẦN 3  Dữ liệu đào tạo tái sử dụng (CTĐT, điểm học phần, đăng ký, khen thưởng/kỷ luật, chuẩn đầu ra)
             + bảng bổ sung (tài chính theo kỳ, ngoại khóa, nhóm SV, thiết bị push) + sequence + seed
     PHẦN 4  Tham số hệ thống + Giai đoạn 2: đề tài (khóa luận/đồ án/NCKH), chatbot (tri thức, hội thoại)

   Quy ước:
   - Bảng tái sử dụng: giữ tên bảng và tên cột cũ (để đồng bộ dữ liệu), chỉ giữ cột module cần.
     Dữ liệu do job đồng bộ nạp từ hệ thống đào tạo; module CVHT chỉ đọc.
   - Bảng mới: tiền tố CVHT_, cột snake_case, PK = id BIGINT IDENTITY (riêng CVHT_TaiKhoan: user_uid).
   - Mọi bảng có 5 cột audit bắt buộc. last_modified_times phải được set ở tầng ứng dụng khi UPDATE.
   - Mọi người dùng (cán bộ, SV, phụ huynh) = CVHT_TaiKhoan.user_uid; cột audit lưu giá trị này dạng chuỗi.
   - Trạng thái luồng nghiệp vụ: VARCHAR + CHECK (mã cứng). Danh mục cấu hình được: CVHT_DanhMuc.
   - FK thật giữa các bảng CVHT_; trỏ sang bảng tái sử dụng chỉ đánh index.
   - Unique index đều dạng filtered WHERE is_deleted = 0.
   - Kỳ học ở bảng tái sử dụng = cặp (Nam_hoc, Hoc_ky); bảng mới dùng id_ky_hoc -> CVHT_KyHoc.
   - Đánh dấu ❓ = giả định cần xác nhận (tên cột nguồn, ngưỡng quy chế, cơ chế xác thực).
   ===================================================================== */

-- CREATE DATABASE CVHT COLLATE Vietnamese_CI_AS;
-- GO
-- USE CVHT;
-- GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================
   PHẦN 0. BẢNG TÁI SỬ DỤNG - LÕI (dữ liệu do job đồng bộ nạp, module chỉ đọc)
   ===================================================================== */

-- ❓ Tên cột mã/tên của 4 danh mục dưới chưa đối chiếu với DB nguồn.
CREATE TABLE dbo.dmKhoa (
    ID_khoa                 INT             NOT NULL PRIMARY KEY,
    Ma_khoa                 NVARCHAR(50)    NULL,
    Ten_khoa                NVARCHAR(250)   NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

CREATE TABLE dbo.dmNganh (
    ID_nganh                INT             NOT NULL PRIMARY KEY,
    Ma_nganh                NVARCHAR(50)    NULL,
    Ten_nganh               NVARCHAR(250)   NOT NULL,
    ID_khoa                 INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

CREATE TABLE dbo.dmChuyenNganh (
    ID_chuyen_nganh         INT             NOT NULL PRIMARY KEY,
    Ma_chuyen_nganh         NVARCHAR(50)    NULL,
    Chuyen_nganh            NVARCHAR(250)   NOT NULL,
    ID_nganh                INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

CREATE TABLE dbo.dmHe (
    ID_he                   INT             NOT NULL PRIMARY KEY,
    Ma_he                   NVARCHAR(50)    NULL,
    Ten_he                  NVARCHAR(250)   NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

-- Danh mục trạng thái học chuẩn hóa (gộp dmTrangThaiHoc + STU_TrangThaiHoc cũ, mã cũ được map khi đồng bộ).
CREATE TABLE dbo.dmTrangThaiHoc (
    ID_tt                   TINYINT         NOT NULL PRIMARY KEY,
    Ma_tt                   VARCHAR(30)     NOT NULL,
    Trang_thai              NVARCHAR(50)    NOT NULL,
    Nhom                    VARCHAR(20)     NOT NULL,     -- DANG_HOC | TAM_DUNG | KET_THUC
    Tinh_vao_dang_theo_hoc  BIT             NOT NULL DEFAULT(0), -- dùng cho đếm trên Dashboard và chạy cảnh báo
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT UQ_dmTrangThaiHoc_Ma UNIQUE (Ma_tt),
    CONSTRAINT CK_dmTrangThaiHoc_Nhom CHECK (Nhom IN ('DANG_HOC','TAM_DUNG','KET_THUC'))
);

INSERT INTO dbo.dmTrangThaiHoc (ID_tt, Ma_tt, Trang_thai, Nhom, Tinh_vao_dang_theo_hoc) VALUES
 (0, 'DANG_HOC',          N'Đang học',          'DANG_HOC', 1),
 (1, 'BAO_LUU',           N'Bảo lưu',           'TAM_DUNG', 0),
 (2, 'NGUNG_HOC',         N'Ngừng học',         'TAM_DUNG', 0),
 (3, 'DI_HOC_NUOC_NGOAI', N'Đi học nước ngoài', 'TAM_DUNG', 0),
 (4, 'THOI_HOC',          N'Thôi học',          'KET_THUC', 0),
 (5, 'CHUYEN_TRUONG',     N'Chuyển trường',     'KET_THUC', 0),
 (6, 'TOT_NGHIEP',        N'Tốt nghiệp',        'KET_THUC', 0);
GO

CREATE TABLE dbo.STU_Lop (
    ID_lop                  INT             NOT NULL PRIMARY KEY,
    Ma_lop                  NVARCHAR(50)    NOT NULL,
    Ten_lop                 NVARCHAR(100)   NOT NULL,
    ID_he                   INT             NULL,
    ID_khoa                 INT             NULL,
    Id_nganh                INT             NULL,
    ID_chuyen_nganh         INT             NULL,
    Khoa_hoc                INT             NULL,         -- khóa tuyển sinh, VD 2022
    Nien_khoa               NVARCHAR(15)    NULL,         -- VD 2022-2026
    ID_dt                   INT             NULL,         -- CTĐT mặc định của lớp
    ThongTu_QuyChe          NVARCHAR(10)    NULL,         -- map sang CVHT_QuyChe.ma_nguon
    Ra_truong               BIT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_STU_Lop_Khoa ON dbo.STU_Lop (ID_khoa, Khoa_hoc);

-- Thông tin phụ huynh/người liên hệ KHÔNG giữ ở đây; chuyển sang CVHT_PhuHuynh (nhóm C).
-- Bỏ CMND, ngân hàng, dân tộc, tôn giáo... (CVHT không cần, giảm rủi ro dữ liệu nhạy cảm).
CREATE TABLE dbo.STU_HoSoSinhVien (
    ID_sv                   NVARCHAR(50)    NOT NULL PRIMARY KEY,
    Ma_sv                   NVARCHAR(20)    NOT NULL,
    Ho_ten                  NVARCHAR(255)   NOT NULL,
    Ngay_sinh               DATE            NULL,
    ID_gioi_tinh            INT             NULL,
    Dienthoai_canhan        NVARCHAR(50)    NULL,
    Email                   NVARCHAR(100)   NULL,
    EmailTruong             NVARCHAR(250)   NULL,
    NoiO_hiennay            NVARCHAR(500)   NULL,
    Image_Url               NVARCHAR(500)   NULL,
    Ngay_nhap_hoc           DATE            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_STU_HoSoSinhVien_MaSv ON dbo.STU_HoSoSinhVien (Ma_sv) WHERE is_deleted = 0;
CREATE INDEX IX_STU_HoSoSinhVien_HoTen ON dbo.STU_HoSoSinhVien (Ho_ten);

-- Đã kiểm tra trên dữ liệu nguồn: mỗi SV đúng 1 dòng (lớp hiện tại).
CREATE TABLE dbo.STU_DanhSach (
    ID_dssv                 INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    ID_lop                  INT             NOT NULL,
    Trang_thai              TINYINT         NOT NULL DEFAULT(0),  -- dmTrangThaiHoc.ID_tt (đã chuẩn hóa)
    ID_dt_sv                INT             NULL,                 -- CTĐT riêng; CTĐT áp dụng = COALESCE(ID_dt_sv, STU_Lop.ID_dt)
    Da_tot_nghiep           BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_STU_DanhSach_Sv ON dbo.STU_DanhSach (ID_sv) WHERE is_deleted = 0;
CREATE INDEX IX_STU_DanhSach_Lop ON dbo.STU_DanhSach (ID_lop) INCLUDE (ID_sv, Trang_thai);

-- Lịch sử trạng thái / chuyển lớp theo kỳ (CVHT-03.05).
CREATE TABLE dbo.stu_trangthaihocky (
    id                      INT             NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    nam_hoc                 NVARCHAR(10)    NOT NULL,
    hoc_ky                  INT             NOT NULL,
    id_lop_cu               INT             NULL,
    id_lop_moi              INT             NULL,
    id_qd                   INT             NULL,
    trang_thai              TINYINT         NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_stu_trangthaihocky_Sv ON dbo.stu_trangthaihocky (id_sv, nam_hoc, hoc_ky);

-- Hồ sơ cán bộ. Tài khoản đăng nhập nằm ở CVHT_TaiKhoan (loai_tai_khoan = 'CAN_BO').
CREATE TABLE dbo.SYS_NguoiDung (
    UserID                  INT             NOT NULL PRIMARY KEY,
    UserName                NVARCHAR(50)    NOT NULL,
    FullName                NVARCHAR(150)   NOT NULL,     -- nguồn chỉ 30 ký tự, nới rộng
    Email                   NVARCHAR(100)   NULL,
    Dien_thoai              NVARCHAR(50)    NULL,
    ID_khoa                 INT             NULL,
    Id_cb                   NVARCHAR(50)    NULL,         -- mã cán bộ (HR), để map phân công cũ
    Active                  BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_SYS_NguoiDung_UserName ON dbo.SYS_NguoiDung (UserName) WHERE is_deleted = 0;
CREATE INDEX IX_SYS_NguoiDung_IdCb ON dbo.SYS_NguoiDung (Id_cb);
GO

/* =====================================================================
   NHÓM A. NỀN TẢNG & PHÂN QUYỀN
   ===================================================================== */

-- Tài khoản đăng nhập thống nhất cho cán bộ, SV, phụ huynh. user_uid là định danh dùng ở MỌI bảng.
-- FK sang CVHT_PhuHuynh được thêm ở file 02 (bảng đó tạo sau).
-- ❓ Cơ chế xác thực (mật khẩu nội bộ / SSO trường) chưa chốt; mat_khau_hash để NULL nếu dùng SSO.
CREATE TABLE dbo.CVHT_TaiKhoan (
    user_uid                UNIQUEIDENTIFIER NOT NULL DEFAULT(NEWSEQUENTIALID()) PRIMARY KEY,
    loai_tai_khoan          VARCHAR(10)     NOT NULL,     -- CAN_BO | SINH_VIEN | PHU_HUYNH
    UserID                  INT             NULL,         -- SYS_NguoiDung.UserID (CAN_BO)
    id_sv                   NVARCHAR(50)    NULL,         -- STU_HoSoSinhVien.ID_sv (SINH_VIEN)
    id_phu_huynh            BIGINT          NULL,         -- CVHT_PhuHuynh.id (PHU_HUYNH)
    ten_dang_nhap           NVARCHAR(100)   NOT NULL,
    ten_hien_thi            NVARCHAR(255)   NOT NULL,
    email                   NVARCHAR(255)   NULL,
    so_dien_thoai           NVARCHAR(20)    NULL,
    phuong_thuc_xac_thuc    VARCHAR(10)     NOT NULL DEFAULT('MAT_KHAU'),  -- MAT_KHAU | SSO
    mat_khau_hash           NVARCHAR(255)   NULL,
    phai_doi_mat_khau       BIT             NOT NULL DEFAULT(0),
    is_khoa                 BIT             NOT NULL DEFAULT(0),
    lan_dang_nhap_cuoi      DATETIME        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_TaiKhoan_Loai CHECK (loai_tai_khoan IN ('CAN_BO','SINH_VIEN','PHU_HUYNH')),
    CONSTRAINT CK_CVHT_TaiKhoan_ThamChieu CHECK (
        (loai_tai_khoan = 'CAN_BO'    AND UserID IS NOT NULL AND id_sv IS NULL AND id_phu_huynh IS NULL) OR
        (loai_tai_khoan = 'SINH_VIEN' AND id_sv IS NOT NULL AND UserID IS NULL AND id_phu_huynh IS NULL) OR
        (loai_tai_khoan = 'PHU_HUYNH' AND id_phu_huynh IS NOT NULL AND UserID IS NULL AND id_sv IS NULL)),
    CONSTRAINT CK_CVHT_TaiKhoan_XacThuc CHECK (phuong_thuc_xac_thuc IN ('MAT_KHAU','SSO'))
);
CREATE UNIQUE INDEX UX_CVHT_TaiKhoan_TenDN    ON dbo.CVHT_TaiKhoan (ten_dang_nhap) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_TaiKhoan_UserID   ON dbo.CVHT_TaiKhoan (UserID)       WHERE UserID IS NOT NULL AND is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_TaiKhoan_Sv       ON dbo.CVHT_TaiKhoan (id_sv)        WHERE id_sv IS NOT NULL AND is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_TaiKhoan_PhuHuynh ON dbo.CVHT_TaiKhoan (id_phu_huynh) WHERE id_phu_huynh IS NOT NULL AND is_deleted = 0;

-- Kỳ học. thu_tu dùng để so sánh trước/sau (VD 2024-2025 kỳ 1 -> 20241).
CREATE TABLE dbo.CVHT_KyHoc (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nam_hoc                 NVARCHAR(10)    NOT NULL,     -- '2024-2025' (khớp Nam_hoc ở bảng MARK_*)
    hoc_ky                  TINYINT         NOT NULL,     -- 1, 2, 3 (hè)
    ten                     NVARCHAR(100)   NOT NULL,
    ngay_bat_dau            DATE            NULL,
    ngay_ket_thuc           DATE            NULL,
    is_hien_tai             BIT             NOT NULL DEFAULT(0),
    thu_tu                  AS (CAST(LEFT(nam_hoc, 4) AS INT) * 10 + hoc_ky) PERSISTED,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_KyHoc_HocKy CHECK (hoc_ky BETWEEN 1 AND 3),
    CONSTRAINT CK_CVHT_KyHoc_Ngay CHECK (ngay_ket_thuc IS NULL OR ngay_bat_dau IS NULL OR ngay_ket_thuc >= ngay_bat_dau)
);
CREATE UNIQUE INDEX UX_CVHT_KyHoc_NamKy ON dbo.CVHT_KyHoc (nam_hoc, hoc_ky) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_KyHoc_HienTai ON dbo.CVHT_KyHoc (is_hien_tai) WHERE is_hien_tai = 1 AND is_deleted = 0;
CREATE INDEX IX_CVHT_KyHoc_ThuTu ON dbo.CVHT_KyHoc (thu_tu);

-- Danh mục cấu hình dùng chung (loại vấn đề tư vấn, hình thức tư vấn, loại yêu cầu, đơn vị xử lý...).
CREATE TABLE dbo.CVHT_DanhMuc (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nhom                    VARCHAR(50)     NOT NULL,     -- VD: LOAI_VAN_DE_TU_VAN, HINH_THUC_TU_VAN, DON_VI_XU_LY
    ma                      VARCHAR(50)     NOT NULL,
    ten                     NVARCHAR(200)   NOT NULL,
    mo_ta                   NVARCHAR(500)   NULL,
    id_cha                  BIGINT          NULL,         -- danh mục phân cấp (nếu cần)
    thu_tu                  INT             NOT NULL DEFAULT(0),
    is_active               BIT             NOT NULL DEFAULT(1),
    thuoc_tinh              NVARCHAR(MAX)   NULL,         -- JSON mở rộng (màu, icon, email đơn vị...)
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DanhMuc_Cha FOREIGN KEY (id_cha) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_DanhMuc_Json CHECK (thuoc_tinh IS NULL OR ISJSON(thuoc_tinh) = 1)
);
CREATE UNIQUE INDEX UX_CVHT_DanhMuc_NhomMa ON dbo.CVHT_DanhMuc (nhom, ma) WHERE is_deleted = 0;

-- Quy chế đào tạo (quy tắc cảnh báo, xếp loại áp dụng theo quy chế của lớp).
CREATE TABLE dbo.CVHT_QuyChe (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(30)     NOT NULL,
    ten                     NVARCHAR(300)   NOT NULL,
    ma_nguon                NVARCHAR(10)    NULL,         -- giá trị khớp STU_Lop.ThongTu_QuyChe, VD '08/2021'
    ngay_hieu_luc           DATE            NULL,
    is_active               BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_CVHT_QuyChe_Ma ON dbo.CVHT_QuyChe (ma) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_QuyChe_MaNguon ON dbo.CVHT_QuyChe (ma_nguon) WHERE ma_nguon IS NOT NULL AND is_deleted = 0;

INSERT INTO dbo.CVHT_QuyChe (ma, ten, ma_nguon, ngay_hieu_luc) VALUES
 ('QD43_2007', N'Quyết định 43/2007/QĐ-BGDĐT - Quy chế đào tạo đại học theo hệ thống tín chỉ', '43/2007', '2007-08-15'),
 ('TT08_2021', N'Thông tư 08/2021/TT-BGDĐT - Quy chế đào tạo trình độ đại học',              '08/2021', '2021-05-03');
GO

-- Phân công CVHT: nguồn DUY NHẤT cho phân quyền theo phạm vi (gộp STU_CoVanHocTap, STU_Lop.lstIdCVHT, SYS_NguoiDungCoVanHocTap).
CREATE TABLE dbo.CVHT_PhanCong (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid                UNIQUEIDENTIFIER NOT NULL,    -- CVHT (CVHT_TaiKhoan.user_uid)
    loai_pham_vi            VARCHAR(10)     NOT NULL,     -- LOP | SINH_VIEN
    id_lop                  INT             NULL,
    id_sv                   NVARCHAR(50)    NULL,
    vai_tro                 VARCHAR(10)     NOT NULL DEFAULT('CHINH'),  -- CHINH | PHU
    tu_ky_hoc_id            BIGINT          NOT NULL,
    den_ky_hoc_id           BIGINT          NULL,         -- NULL = còn hiệu lực
    nguon                   VARCHAR(20)     NOT NULL DEFAULT('THU_CONG'), -- THU_CONG | DONG_BO
    so_quyet_dinh           NVARCHAR(100)   NULL,
    ghi_chu                 NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_PhanCong_TuKy  FOREIGN KEY (tu_ky_hoc_id)  REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_PhanCong_DenKy FOREIGN KEY (den_ky_hoc_id) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_PhanCong_Loai  CHECK (loai_pham_vi IN ('LOP','SINH_VIEN')),
    CONSTRAINT CK_CVHT_PhanCong_PhamVi CHECK (
        (loai_pham_vi = 'LOP'       AND id_lop IS NOT NULL AND id_sv IS NULL) OR
        (loai_pham_vi = 'SINH_VIEN' AND id_sv  IS NOT NULL AND id_lop IS NULL)),
    CONSTRAINT CK_CVHT_PhanCong_VaiTro CHECK (vai_tro IN ('CHINH','PHU')),
    CONSTRAINT CK_CVHT_PhanCong_Nguon  CHECK (nguon IN ('THU_CONG','DONG_BO'))
);
CREATE INDEX IX_CVHT_PhanCong_User ON dbo.CVHT_PhanCong (user_uid) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_PhanCong_Lop  ON dbo.CVHT_PhanCong (id_lop) WHERE id_lop IS NOT NULL AND is_deleted = 0;
CREATE INDEX IX_CVHT_PhanCong_Sv   ON dbo.CVHT_PhanCong (id_sv)  WHERE id_sv  IS NOT NULL AND is_deleted = 0;
GO

-- RBAC
CREATE TABLE dbo.CVHT_Quyen (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(100)    NOT NULL,     -- VD: SINH_VIEN.XEM, BAO_CAO.XUAT
    ten                     NVARCHAR(200)   NOT NULL,
    nhom_chuc_nang          VARCHAR(20)     NULL,         -- VD: CVHT-03
    mo_ta                   NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_CVHT_Quyen_Ma ON dbo.CVHT_Quyen (ma) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_VaiTro (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(50)     NOT NULL,
    ten                     NVARCHAR(200)   NOT NULL,
    mo_ta                   NVARCHAR(500)   NULL,
    gioi_han_theo_phan_cong BIT             NOT NULL DEFAULT(0), -- 1 = chỉ thấy SV trong CVHT_PhanCong (vai trò CVHT)
    is_he_thong             BIT             NOT NULL DEFAULT(0), -- vai trò hệ thống, không cho xóa
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_CVHT_VaiTro_Ma ON dbo.CVHT_VaiTro (ma) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_VaiTroQuyen (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_vai_tro              BIGINT          NOT NULL,
    id_quyen                BIGINT          NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_VaiTroQuyen_VaiTro FOREIGN KEY (id_vai_tro) REFERENCES dbo.CVHT_VaiTro(id),
    CONSTRAINT FK_CVHT_VaiTroQuyen_Quyen  FOREIGN KEY (id_quyen)   REFERENCES dbo.CVHT_Quyen(id)
);
CREATE UNIQUE INDEX UX_CVHT_VaiTroQuyen ON dbo.CVHT_VaiTroQuyen (id_vai_tro, id_quyen) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_NguoiDungVaiTro (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid                UNIQUEIDENTIFIER NOT NULL,
    id_vai_tro              BIGINT          NOT NULL,
    pham_vi_id_khoa         INT             NULL,         -- NULL = toàn trường
    tu_ngay                 DATE            NULL,
    den_ngay                DATE            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_NguoiDungVaiTro_VaiTro FOREIGN KEY (id_vai_tro) REFERENCES dbo.CVHT_VaiTro(id),
    CONSTRAINT CK_CVHT_NguoiDungVaiTro_Ngay CHECK (den_ngay IS NULL OR tu_ngay IS NULL OR den_ngay >= tu_ngay)
);
CREATE INDEX IX_CVHT_NguoiDungVaiTro_User ON dbo.CVHT_NguoiDungVaiTro (user_uid) WHERE is_deleted = 0;

INSERT INTO dbo.CVHT_VaiTro (ma, ten, gioi_han_theo_phan_cong, is_he_thong) VALUES
 ('CVHT',          N'Cố vấn học tập',             1, 1),
 ('LANH_DAO_KHOA', N'Lãnh đạo khoa',              0, 1),
 ('PHONG_DAO_TAO', N'Phòng Đào tạo',              0, 1),
 ('PHONG_CTSV',    N'Phòng Công tác sinh viên',   0, 1),
 ('QUAN_TRI',      N'Quản trị hệ thống',          0, 1),
 ('SINH_VIEN',     N'Sinh viên',                  0, 1),  -- chỉ thấy dữ liệu của chính mình (lọc theo CVHT_TaiKhoan.id_sv)
 ('PHU_HUYNH',     N'Phụ huynh',                  0, 1);  -- chỉ thấy SV liên kết + được cho phép (CVHT_SinhVien_PhuHuynh)

INSERT INTO dbo.CVHT_Quyen (ma, ten, nhom_chuc_nang) VALUES
 ('SINH_VIEN.XEM',            N'Xem hồ sơ, danh sách sinh viên',          'CVHT-02'),
 ('SINH_VIEN.XEM_NHAY_CAM',   N'Xem dữ liệu nhạy cảm của sinh viên',      'CVHT-24'),
 ('KET_QUA_HOC_TAP.XEM',      N'Xem kết quả học tập, CTĐT, đăng ký',      'CVHT-04'),
 ('TAI_CHINH.XEM',            N'Xem trạng thái nghĩa vụ học phí',         'CVHT-10'),
 ('CANH_BAO.XEM',             N'Xem cảnh báo',                            'CVHT-07'),
 ('CANH_BAO.XU_LY',           N'Cập nhật trạng thái xử lý cảnh báo',      'CVHT-07'),
 ('QUY_TAC_CANH_BAO.QUAN_LY', N'Cấu hình quy tắc cảnh báo',               'CVHT-07'),
 ('PHAN_CONG.XEM',            N'Xem phân công CVHT',                      'CVHT-24'),
 ('PHAN_CONG.QUAN_LY',        N'Quản lý phân công CVHT',                  'CVHT-24'),
 ('BAO_CAO.XEM',              N'Xem báo cáo',                             'CVHT-18'),
 ('BAO_CAO.XUAT',             N'Xuất báo cáo/dữ liệu',                    'CVHT-24'),
 ('AUDIT_LOG.XEM',            N'Xem Audit Log',                           'CVHT-24'),
 ('VAI_TRO.QUAN_LY',          N'Quản lý vai trò, phân quyền',             'CVHT-24'),
 ('DANH_MUC.QUAN_LY',         N'Quản lý danh mục cấu hình',               'CVHT-24');
GO

-- Audit Log: chỉ ghi thêm. is_deleted có cho đủ quy ước nhưng không bao giờ dùng.
-- Ghi XEM có chọn lọc (xem hồ sơ chi tiết, dữ liệu nhạy cảm), không ghi mọi lần mở danh sách.
CREATE TABLE dbo.CVHT_AuditLog (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid                UNIQUEIDENTIFIER NULL,
    hanh_dong               VARCHAR(20)     NOT NULL,
    doi_tuong_loai          VARCHAR(50)     NULL,         -- tên bảng/đối tượng nghiệp vụ
    doi_tuong_id            NVARCHAR(50)    NULL,
    id_sv                   NVARCHAR(50)    NULL,         -- SV có dữ liệu bị tác động (truy vết theo SV)
    du_lieu_cu              NVARCHAR(MAX)   NULL,         -- JSON
    du_lieu_moi             NVARCHAR(MAX)   NULL,         -- JSON
    ip_address              VARCHAR(45)     NULL,
    user_agent              NVARCHAR(500)   NULL,
    thoi_diem               DATETIME        NOT NULL DEFAULT(GETDATE()),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_AuditLog_HanhDong CHECK (hanh_dong IN ('DANG_NHAP','DANG_XUAT','XEM','THEM','SUA','XOA','XUAT'))
);
CREATE INDEX IX_CVHT_AuditLog_User ON dbo.CVHT_AuditLog (user_uid, thoi_diem DESC);
CREATE INDEX IX_CVHT_AuditLog_Sv   ON dbo.CVHT_AuditLog (id_sv, thoi_diem DESC) WHERE id_sv IS NOT NULL;
CREATE INDEX IX_CVHT_AuditLog_Time ON dbo.CVHT_AuditLog (thoi_diem DESC) INCLUDE (hanh_dong, doi_tuong_loai);

-- File đính kèm dùng chung (phiếu tư vấn, biên bản phụ huynh, nhật ký, Case...). Liên kết đa hình, không FK.
CREATE TABLE dbo.CVHT_TepDinhKem (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    doi_tuong_loai          VARCHAR(50)     NOT NULL,     -- VD: PHIEU_TU_VAN, LIEN_HE_PHU_HUYNH, CASE
    doi_tuong_id            BIGINT          NOT NULL,
    ten_file                NVARCHAR(255)   NOT NULL,
    duong_dan               NVARCHAR(1000)  NOT NULL,     -- key trên object storage
    mime_type               VARCHAR(100)    NULL,
    kich_thuoc              BIGINT          NULL,         -- bytes
    checksum_sha256         CHAR(64)        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_CVHT_TepDinhKem_DoiTuong ON dbo.CVHT_TepDinhKem (doi_tuong_loai, doi_tuong_id) WHERE is_deleted = 0;
GO

/* Phạm vi SV của một CVHT tại một kỳ (lớp được giao + SV được giao lẻ).
   Mọi query lấy dữ liệu SV cho vai trò CVHT phải join qua đây. */
CREATE FUNCTION dbo.fn_CVHT_PhamViSinhVien (@id_ky_hoc BIGINT)
RETURNS TABLE
AS
RETURN
    WITH ky AS (
        SELECT thu_tu FROM dbo.CVHT_KyHoc WHERE id = @id_ky_hoc
    ),
    pc AS (
        SELECT p.user_uid, p.loai_pham_vi, p.id_lop, p.id_sv, p.vai_tro
        FROM dbo.CVHT_PhanCong p
        JOIN dbo.CVHT_KyHoc tu  ON tu.id  = p.tu_ky_hoc_id
        LEFT JOIN dbo.CVHT_KyHoc den ON den.id = p.den_ky_hoc_id
        CROSS JOIN ky
        WHERE p.is_deleted = 0
          AND tu.thu_tu <= ky.thu_tu
          AND (den.id IS NULL OR den.thu_tu >= ky.thu_tu)
    )
    SELECT pc.user_uid, ds.ID_sv AS id_sv, pc.vai_tro
    FROM pc
    JOIN dbo.STU_DanhSach ds ON pc.loai_pham_vi = 'LOP' AND ds.ID_lop = pc.id_lop AND ds.is_deleted = 0
    UNION
    SELECT pc.user_uid, pc.id_sv, pc.vai_tro
    FROM pc
    WHERE pc.loai_pham_vi = 'SINH_VIEN';
GO

CREATE VIEW dbo.vw_CVHT_PhamViSinhVien
AS
    SELECT f.user_uid, f.id_sv, f.vai_tro
    FROM dbo.CVHT_KyHoc k
    CROSS APPLY dbo.fn_CVHT_PhamViSinhVien(k.id) f
    WHERE k.is_hien_tai = 1 AND k.is_deleted = 0;
GO

/* =====================================================================
   NHÓM B. CẢNH BÁO
   ===================================================================== */

/* ---------- Bảng tái sử dụng: kết quả học tập tổng hợp (đầu vào rule engine) ---------- */

CREATE TABLE dbo.MARK_TongHopKy (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    Nam_hoc                 NVARCHAR(10)    NOT NULL,
    Hoc_ky                  INT             NOT NULL,
    Ky_phu                  BIT             NOT NULL DEFAULT(0),
    So_tc_hoc_tap           REAL            NULL,         -- tín chỉ đăng ký học trong kỳ
    So_tc_tich_luy          REAL            NULL,
    So_tc_thi_lai           REAL            NULL,
    So_tc_hoc_lai           REAL            NULL,
    TBCHT                   REAL            NULL,         -- ĐTB học kỳ thang 4
    TBCHT10                 REAL            NULL,
    TBCTL                   REAL            NULL,         -- ĐTB tích lũy thang 4
    TBCTL10                 REAL            NULL,
    ID_xep_loai_ht          INT             NULL,
    TBCRL                   REAL            NULL,         -- điểm rèn luyện kỳ
    ID_xep_loai_rl          INT             NULL,
    Dat_tien_do             BIT             NULL,
    So_mon_tbc_duoi_5       INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_MARK_TongHopKy ON dbo.MARK_TongHopKy (ID_sv, Nam_hoc, Hoc_ky, Ky_phu) WHERE is_deleted = 0;
CREATE INDEX IX_MARK_TongHopKy_Ky ON dbo.MARK_TongHopKy (Nam_hoc, Hoc_ky) INCLUDE (ID_sv, TBCHT, TBCTL);

CREATE TABLE dbo.MARK_TongHopToanKhoa (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    ID_dt                   INT             NOT NULL,
    So_tc_tich_luy          INT             NULL,
    So_tc_hoc_lai           INT             NULL,
    TBCHT                   REAL            NULL,
    TBCHT10                 REAL            NULL,
    TBCTL                   REAL            NULL,
    TBCTL10                 REAL            NULL,
    ID_xep_loai_ht          INT             NULL,
    TBCRL                   REAL            NULL,
    Dat_tien_do             BIT             NULL,
    So_mon_hoc_lai          INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_MARK_TongHopToanKhoa ON dbo.MARK_TongHopToanKhoa (ID_sv, ID_dt) WHERE is_deleted = 0;

CREATE TABLE dbo.dmXepLoaiHocTap (
    ID_xep_loai             INT             NOT NULL PRIMARY KEY,
    Xep_loai                NVARCHAR(50)    NOT NULL,
    Xep_loai_en             NVARCHAR(50)    NULL,
    Tu_diem                 REAL            NOT NULL,     -- thang 4, cận dưới (bao gồm)
    Den_diem                REAL            NOT NULL,     -- cận trên (không bao gồm)
    ThongTu_QuyChe          NVARCHAR(10)    NULL,         -- khớp CVHT_QuyChe.ma_nguon
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

CREATE TABLE dbo.dmXeploaiRenLuyen (
    ID_xep_loai             INT             NOT NULL PRIMARY KEY,
    Xep_loai                NVARCHAR(50)    NOT NULL,
    Xep_loai_en             NVARCHAR(50)    NULL,
    Tu_diem                 REAL            NOT NULL,
    Den_diem                REAL            NOT NULL,
    NamHoc                  NVARCHAR(10)    NULL,         -- ngưỡng áp dụng từ năm học
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
GO

/* ---------- Bảng mới ---------- */

-- Danh mục chỉ số. Mỗi chỉ số có một hàm tính trong code (rule engine); bảng này để quy tắc chọn chỉ số
-- và để giao diện hiển thị. Thêm chỉ số mới = thêm code tính + 1 dòng ở đây.
CREATE TABLE dbo.CVHT_ChiSo (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(50)     NOT NULL,
    ten                     NVARCHAR(200)   NOT NULL,
    kieu_gia_tri            VARCHAR(10)     NOT NULL DEFAULT('SO'),  -- SO | PHAN_TRAM | CO_KHONG (1/0)
    don_vi                  NVARCHAR(20)    NULL,
    mo_ta_cach_tinh         NVARCHAR(1000)  NULL,
    is_active               BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_ChiSo_Kieu CHECK (kieu_gia_tri IN ('SO','PHAN_TRAM','CO_KHONG'))
);
CREATE UNIQUE INDEX UX_CVHT_ChiSo_Ma ON dbo.CVHT_ChiSo (ma) WHERE is_deleted = 0;

-- Quy tắc cảnh báo: 1 điều kiện / quy tắc. Nhiều quy tắc cùng loại = quan hệ HOẶC.
CREATE TABLE dbo.CVHT_QuyTacCanhBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(50)     NOT NULL,
    ten                     NVARCHAR(300)   NOT NULL,
    loai_canh_bao           VARCHAR(20)     NOT NULL,
    id_chi_so               BIGINT          NOT NULL,
    toan_tu                 VARCHAR(2)      NOT NULL,
    nguong                  DECIMAL(10,2)   NOT NULL,
    muc_do                  VARCHAR(15)     NOT NULL,
    -- Phạm vi áp dụng (NULL = không giới hạn)
    id_quy_che              BIGINT          NULL,
    id_he                   INT             NULL,
    id_khoa                 INT             NULL,
    dk_ky_dau_khoa          BIT             NULL,         -- 1: chỉ kỳ đầu khóa, 0: trừ kỳ đầu khóa, NULL: mọi kỳ
    dk_nam_thu_tu           TINYINT         NULL,         -- trình độ năm thứ (từ)
    dk_nam_thu_den          TINYINT         NULL,         -- trình độ năm thứ (đến), NULL = trở đi
    goi_y_xu_ly             NVARCHAR(1000)  NULL,         -- gợi ý hiển thị cho CVHT
    is_active               BIT             NOT NULL DEFAULT(1),
    hieu_luc_tu             DATE            NULL,
    hieu_luc_den            DATE            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_QuyTacCanhBao_ChiSo  FOREIGN KEY (id_chi_so)  REFERENCES dbo.CVHT_ChiSo(id),
    CONSTRAINT FK_CVHT_QuyTacCanhBao_QuyChe FOREIGN KEY (id_quy_che) REFERENCES dbo.CVHT_QuyChe(id),
    CONSTRAINT CK_CVHT_QuyTacCanhBao_Loai   CHECK (loai_canh_bao IN ('HOC_VU','CHUYEN_CAN','DANG_KY','TAI_CHINH','TOT_NGHIEP','REN_LUYEN','DE_TAI')),
    CONSTRAINT CK_CVHT_QuyTacCanhBao_ToanTu CHECK (toan_tu IN ('<','<=','>','>=','=','<>')),
    CONSTRAINT CK_CVHT_QuyTacCanhBao_MucDo  CHECK (muc_do IN ('THAP','TRUNG_BINH','CAO','NGHIEM_TRONG')),
    CONSTRAINT CK_CVHT_QuyTacCanhBao_NamThu CHECK (dk_nam_thu_den IS NULL OR dk_nam_thu_tu IS NULL OR dk_nam_thu_den >= dk_nam_thu_tu)
);
CREATE UNIQUE INDEX UX_CVHT_QuyTacCanhBao_Ma ON dbo.CVHT_QuyTacCanhBao (ma) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_QuyTacCanhBao_Active ON dbo.CVHT_QuyTacCanhBao (is_active, id_quy_che) WHERE is_deleted = 0;

-- Mỗi lần chạy rule engine (theo lịch hoặc thủ công).
CREATE TABLE dbo.CVHT_LanChayCanhBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_ky_hoc               BIGINT          NOT NULL,
    kieu_chay               VARCHAR(10)     NOT NULL DEFAULT('LICH'),    -- LICH | THU_CONG
    bat_dau                 DATETIME        NOT NULL DEFAULT(GETDATE()),
    ket_thuc                DATETIME        NULL,
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('DANG_CHAY'),
    so_sv_quet              INT             NULL,
    so_canh_bao_moi         INT             NULL,
    so_canh_bao_tu_het      INT             NULL,
    thong_bao_loi           NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_LanChayCanhBao_Ky FOREIGN KEY (id_ky_hoc) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_LanChayCanhBao_Kieu CHECK (kieu_chay IN ('LICH','THU_CONG')),
    CONSTRAINT CK_CVHT_LanChayCanhBao_TT   CHECK (trang_thai IN ('DANG_CHAY','THANH_CONG','LOI'))
);
CREATE INDEX IX_CVHT_LanChayCanhBao_Ky ON dbo.CVHT_LanChayCanhBao (id_ky_hoc, bat_dau DESC);

-- Cảnh báo. Snapshot ngưỡng/toán tử/mức độ tại thời điểm phát hiện để giải thích được về sau (CVHT-07.09).
-- Chạy lại: cập nhật lan_xac_nhan_gan_nhat; SV không còn thỏa điều kiện -> TU_HET (nếu chưa ai xử lý).
CREATE TABLE dbo.CVHT_CanhBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_ky_hoc               BIGINT          NOT NULL,
    id_quy_tac              BIGINT          NOT NULL,
    id_lan_chay             BIGINT          NULL,         -- lần chạy phát hiện
    id_de_tai               BIGINT          NULL,         -- cảnh báo gắn với đề tài (loai DE_TAI); FK thêm ở PHẦN 4
    loai_canh_bao           VARCHAR(20)     NOT NULL,
    muc_do                  VARCHAR(15)     NOT NULL,
    gia_tri_thuc_te         DECIMAL(10,2)   NULL,
    toan_tu                 VARCHAR(2)      NOT NULL,
    nguong                  DECIMAL(10,2)   NOT NULL,
    mo_ta                   NVARCHAR(500)   NULL,         -- câu giải thích sinh tự động
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('MOI'),
    ngay_phat_hien          DATETIME        NOT NULL DEFAULT(GETDATE()),
    lan_xac_nhan_gan_nhat   DATETIME        NULL,
    user_uid_xu_ly          UNIQUEIDENTIFIER NULL,
    ngay_dong               DATETIME        NULL,
    ket_qua_xu_ly           NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_CanhBao_Ky     FOREIGN KEY (id_ky_hoc)   REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_CanhBao_QuyTac FOREIGN KEY (id_quy_tac)  REFERENCES dbo.CVHT_QuyTacCanhBao(id),
    CONSTRAINT FK_CVHT_CanhBao_LanChay FOREIGN KEY (id_lan_chay) REFERENCES dbo.CVHT_LanChayCanhBao(id),
    CONSTRAINT CK_CVHT_CanhBao_Loai   CHECK (loai_canh_bao IN ('HOC_VU','CHUYEN_CAN','DANG_KY','TAI_CHINH','TOT_NGHIEP','REN_LUYEN','DE_TAI')),
    CONSTRAINT CK_CVHT_CanhBao_MucDo  CHECK (muc_do IN ('THAP','TRUNG_BINH','CAO','NGHIEM_TRONG')),
    CONSTRAINT CK_CVHT_CanhBao_TT     CHECK (trang_thai IN ('MOI','DANG_XU_LY','DA_XU_LY','BO_QUA','TU_HET')),
    CONSTRAINT CK_CVHT_CanhBao_Dong   CHECK (
        (trang_thai IN ('DA_XU_LY','BO_QUA','TU_HET') AND ngay_dong IS NOT NULL) OR
        (trang_thai IN ('MOI','DANG_XU_LY')           AND ngay_dong IS NULL))
);
-- id_de_tai NULL được coi là bằng nhau trong unique index của SQL Server -> vẫn 1 cảnh báo / SV / kỳ / quy tắc.
CREATE UNIQUE INDEX UX_CVHT_CanhBao ON dbo.CVHT_CanhBao (id_sv, id_ky_hoc, id_quy_tac, id_de_tai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_CanhBao_KyTrangThai ON dbo.CVHT_CanhBao (id_ky_hoc, trang_thai, muc_do) INCLUDE (id_sv, loai_canh_bao) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_CanhBao_Sv ON dbo.CVHT_CanhBao (id_sv, ngay_phat_hien DESC) WHERE is_deleted = 0;

-- Lịch sử đổi trạng thái cảnh báo (CVHT-07.10).
CREATE TABLE dbo.CVHT_CanhBao_LichSu (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_canh_bao             BIGINT          NOT NULL,
    trang_thai_cu           VARCHAR(15)     NULL,
    trang_thai_moi          VARCHAR(15)     NOT NULL,
    ghi_chu                 NVARCHAR(1000)  NULL,
    is_tu_dong              BIT             NOT NULL DEFAULT(0),  -- 1 = do rule engine đổi
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_CanhBao_LichSu FOREIGN KEY (id_canh_bao) REFERENCES dbo.CVHT_CanhBao(id)
);
CREATE INDEX IX_CVHT_CanhBao_LichSu ON dbo.CVHT_CanhBao_LichSu (id_canh_bao, created_time);
GO

/* ---------- Dữ liệu khởi tạo: chỉ số ---------- */
INSERT INTO dbo.CVHT_ChiSo (ma, ten, kieu_gia_tri, don_vi, mo_ta_cach_tinh) VALUES
 ('GPA_HOC_KY',              N'Điểm trung bình học kỳ (thang 4)',               'SO',        NULL,   N'MARK_TongHopKy.TBCHT của kỳ xét'),
 ('GPA_TICH_LUY',            N'Điểm trung bình tích lũy (thang 4)',             'SO',        NULL,   N'MARK_TongHopKy.TBCTL của kỳ xét'),
 ('PT_TC_KHONG_DAT_KY',      N'Tỷ lệ tín chỉ không đạt trong kỳ',               'PHAN_TRAM', N'%',   N'(Tín chỉ đăng ký - tín chỉ đạt trong kỳ) / tín chỉ đăng ký * 100'),
 ('TC_NO_DONG',              N'Tổng tín chỉ nợ đọng từ đầu khóa',               'SO',        N'TC',  N'Tổng tín chỉ các học phần chưa đạt (điểm cao nhất là F) thuộc CTĐT'),
 ('SO_LAN_CANH_BAO_LIEN_TIEP', N'Số kỳ liên tiếp bị cảnh báo học vụ',           'SO',        N'kỳ',  N'Đếm ngược các kỳ chính liên tiếp có cảnh báo loại HOC_VU'),
 ('PT_TIET_NGHI_MAX',        N'Tỷ lệ tiết nghỉ cao nhất trong các học phần',    'PHAN_TRAM', N'%',   N'Max(STU_DanhSachLopTinChi.SoTietNghi / tổng số tiết học phần) trong kỳ'),
 ('SO_TC_DANG_KY_KY',        N'Số tín chỉ đăng ký trong kỳ',                    'SO',        N'TC',  N'Tổng tín chỉ các lớp học phần chưa hủy trong kỳ'),
 ('DANG_KY_DUOI_TOI_THIEU',  N'Đăng ký dưới số tín chỉ tối thiểu',              'CO_KHONG',  NULL,   N'1 nếu SO_TC_DANG_KY_KY nhỏ hơn mức tối thiểu theo quy định đăng ký'),
 ('DANG_KY_VUOT_TOI_DA',     N'Đăng ký vượt số tín chỉ tối đa',                 'CO_KHONG',  NULL,   N'1 nếu SO_TC_DANG_KY_KY lớn hơn mức tối đa theo quy định đăng ký'),
 ('NO_HOC_PHI',              N'Còn nợ học phí',                                 'CO_KHONG',  NULL,   N'CVHT_NghiaVuTaiChinh.trang_thai = CON_NO tại kỳ xét'),
 ('DIEM_REN_LUYEN_KY',       N'Điểm rèn luyện học kỳ',                          'SO',        NULL,   N'MARK_TongHopKy.TBCRL');
GO

/* ---------- Dữ liệu khởi tạo: quy tắc theo TT 08/2021 (Điều 11) ----------
   ❓ Cần Phòng Đào tạo xác nhận: ngưỡng, cách xác định "trình độ năm thứ" (theo tín chỉ tích lũy hay năm học),
   và giới hạn số lần cảnh báo dẫn tới buộc thôi học (TT08 để cơ sở đào tạo tự quy định; đang giả định > 2 kỳ liên tiếp). */
DECLARE @qc  BIGINT = (SELECT id FROM dbo.CVHT_QuyChe WHERE ma = 'TT08_2021');

INSERT INTO dbo.CVHT_QuyTacCanhBao
 (ma, ten, loai_canh_bao, id_chi_so, toan_tu, nguong, muc_do, id_quy_che, dk_ky_dau_khoa, dk_nam_thu_tu, dk_nam_thu_den)
SELECT v.ma, v.ten, v.loai, cs.id, v.toan_tu, v.nguong, v.muc_do, v.qc, v.ky_dau, v.nam_tu, v.nam_den
FROM (VALUES
 ('TT08_TC_KHONG_DAT_KY', N'Tín chỉ không đạt trong kỳ vượt 50% khối lượng đăng ký', 'HOC_VU',     'PT_TC_KHONG_DAT_KY',        '>',  50.00, 'CAO',          @qc,  NULL, NULL, NULL),
 ('TT08_TC_NO_DONG',      N'Tín chỉ nợ đọng từ đầu khóa vượt 24',                     'HOC_VU',     'TC_NO_DONG',                '>',  24.00, 'CAO',          @qc,  NULL, NULL, NULL),
 ('TT08_GPA_KY_DAU',      N'ĐTB học kỳ đầu khóa dưới 0,8',                             'HOC_VU',     'GPA_HOC_KY',                '<',   0.80, 'CAO',          @qc,  1,    NULL, NULL),
 ('TT08_GPA_KY',          N'ĐTB học kỳ dưới 1,0',                                      'HOC_VU',     'GPA_HOC_KY',                '<',   1.00, 'CAO',          @qc,  0,    NULL, NULL),
 ('TT08_GPA_TL_NAM1',     N'ĐTB tích lũy dưới 1,2 (năm thứ nhất)',                     'HOC_VU',     'GPA_TICH_LUY',              '<',   1.20, 'CAO',          @qc,  NULL, 1,    1),
 ('TT08_GPA_TL_NAM2',     N'ĐTB tích lũy dưới 1,4 (năm thứ hai)',                      'HOC_VU',     'GPA_TICH_LUY',              '<',   1.40, 'CAO',          @qc,  NULL, 2,    2),
 ('TT08_GPA_TL_NAM3',     N'ĐTB tích lũy dưới 1,6 (năm thứ ba)',                       'HOC_VU',     'GPA_TICH_LUY',              '<',   1.60, 'CAO',          @qc,  NULL, 3,    3),
 ('TT08_GPA_TL_NAM4',     N'ĐTB tích lũy dưới 1,8 (năm thứ tư trở đi)',                'HOC_VU',     'GPA_TICH_LUY',              '<',   1.80, 'CAO',          @qc,  NULL, 4,    NULL),
 ('TT08_NGUY_CO_BTH',     N'Nguy cơ buộc thôi học: cảnh báo học vụ quá 2 kỳ liên tiếp','HOC_VU',     'SO_LAN_CANH_BAO_LIEN_TIEP', '>',   2.00, 'NGHIEM_TRONG', @qc,  NULL, NULL, NULL),
 ('CC_NGHI_15',           N'Nghỉ trên 15% số tiết một học phần (cảnh báo sớm)',        'CHUYEN_CAN', 'PT_TIET_NGHI_MAX',          '>',  15.00, 'TRUNG_BINH',   NULL, NULL, NULL, NULL),
 ('CC_NGHI_20',           N'Nghỉ trên 20% số tiết một học phần (nguy cơ cấm thi)',     'CHUYEN_CAN', 'PT_TIET_NGHI_MAX',          '>',  20.00, 'CAO',          NULL, NULL, NULL, NULL),
 ('DK_CHUA_DANG_KY',      N'Chưa đăng ký học phần trong kỳ',                           'DANG_KY',    'SO_TC_DANG_KY_KY',          '=',   0.00, 'CAO',          NULL, NULL, NULL, NULL),
 ('DK_DUOI_TOI_THIEU',    N'Đăng ký dưới số tín chỉ tối thiểu',                        'DANG_KY',    'DANG_KY_DUOI_TOI_THIEU',    '=',   1.00, 'TRUNG_BINH',   NULL, NULL, NULL, NULL),
 ('DK_VUOT_TOI_DA',       N'Đăng ký vượt số tín chỉ tối đa',                           'DANG_KY',    'DANG_KY_VUOT_TOI_DA',       '=',   1.00, 'THAP',         NULL, NULL, NULL, NULL),
 ('TC_NO_HOC_PHI',        N'Còn nợ học phí',                                           'TAI_CHINH',  'NO_HOC_PHI',                '=',   1.00, 'TRUNG_BINH',   NULL, NULL, NULL, NULL)
) AS v(ma, ten, loai, ma_chi_so, toan_tu, nguong, muc_do, qc, ky_dau, nam_tu, nam_den)
JOIN dbo.CVHT_ChiSo cs ON cs.ma = v.ma_chi_so;
GO


/* =====================================================================
   C1. PHỤ HUYNH (CVHT-15)
   ===================================================================== */

-- Một người (cha/mẹ/giám hộ) = 1 dòng, kể cả có nhiều con học ở trường. Liên kết với SV qua CVHT_SinhVien_PhuHuynh.
CREATE TABLE dbo.CVHT_PhuHuynh (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ho_ten                  NVARCHAR(255)   NOT NULL,
    so_dien_thoai           NVARCHAR(20)    NULL,
    so_dien_thoai_2         NVARCHAR(20)    NULL,
    email                   NVARCHAR(255)   NULL,
    nghe_nghiep             NVARCHAR(250)   NULL,
    noi_cong_tac            NVARCHAR(500)   NULL,
    dia_chi                 NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_CVHT_PhuHuynh_Sdt   ON dbo.CVHT_PhuHuynh (so_dien_thoai) WHERE is_deleted = 0;  -- khử trùng khi đồng bộ
CREATE INDEX IX_CVHT_PhuHuynh_Email ON dbo.CVHT_PhuHuynh (email)         WHERE is_deleted = 0;

-- Quan hệ SV - phụ huynh + các cờ kiểm soát chia sẻ thông tin (CVHT-15.13).
CREATE TABLE dbo.CVHT_SinhVien_PhuHuynh (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_phu_huynh            BIGINT          NOT NULL,
    quan_he                 VARCHAR(15)     NOT NULL,     -- CHA | ME | GIAM_HO | NGUOI_BAO_TIN | KHAC
    is_lien_he_chinh        BIT             NOT NULL DEFAULT(0),
    nguon                   VARCHAR(15)     NOT NULL DEFAULT('DONG_BO'),  -- DONG_BO (hồ sơ SV) | CVHT_BO_SUNG | SV_KHAI
    da_xac_minh             BIT             NOT NULL DEFAULT(0),
    user_uid_xac_minh       UNIQUEIDENTIFIER NULL,
    ngay_xac_minh           DATETIME        NULL,
    -- Kiểm soát chia sẻ: mặc định KHÔNG chia sẻ cho tới khi có căn cứ (đồng ý của SV / quy định trường).
    duoc_xem_ket_qua_hoc_tap BIT            NOT NULL DEFAULT(0),
    duoc_xem_canh_bao       BIT             NOT NULL DEFAULT(0),
    duoc_nhan_thong_bao     BIT             NOT NULL DEFAULT(0),
    can_cu_chia_se          NVARCHAR(500)   NULL,         -- VD: SV đồng ý ngày..., quy định số...
    ngay_dong_y             DATETIME        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_SVPH_PhuHuynh FOREIGN KEY (id_phu_huynh) REFERENCES dbo.CVHT_PhuHuynh(id),
    CONSTRAINT CK_CVHT_SVPH_QuanHe CHECK (quan_he IN ('CHA','ME','GIAM_HO','NGUOI_BAO_TIN','KHAC')),
    CONSTRAINT CK_CVHT_SVPH_Nguon  CHECK (nguon IN ('DONG_BO','CVHT_BO_SUNG','SV_KHAI'))
);
CREATE UNIQUE INDEX UX_CVHT_SVPH ON dbo.CVHT_SinhVien_PhuHuynh (id_sv, id_phu_huynh) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_SVPH_Chinh ON dbo.CVHT_SinhVien_PhuHuynh (id_sv) WHERE is_lien_he_chinh = 1 AND is_deleted = 0;
CREATE INDEX IX_CVHT_SVPH_PhuHuynh ON dbo.CVHT_SinhVien_PhuHuynh (id_phu_huynh) WHERE is_deleted = 0;

-- Hoàn tất FK từ file 01.
ALTER TABLE dbo.CVHT_TaiKhoan
    ADD CONSTRAINT FK_CVHT_TaiKhoan_PhuHuynh FOREIGN KEY (id_phu_huynh) REFERENCES dbo.CVHT_PhuHuynh(id);
GO

/* =====================================================================
   C2. ĐẶT LỊCH TƯ VẤN (CVHT-21)
   ===================================================================== */

CREATE TABLE dbo.CVHT_KhungGioTuVan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid_cvht           UNIQUEIDENTIFIER NOT NULL,
    bat_dau                 DATETIME        NOT NULL,
    ket_thuc                DATETIME        NOT NULL,
    hinh_thuc               VARCHAR(10)     NOT NULL,     -- TRUC_TIEP | ONLINE | CA_HAI
    dia_diem                NVARCHAR(255)   NULL,
    link_hop                NVARCHAR(1000)  NULL,
    so_cho_toi_da           INT             NOT NULL DEFAULT(1),
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('MO'),   -- MO | HUY  (đầy chỗ tính từ số lịch hẹn)
    ly_do_huy               NVARCHAR(500)   NULL,
    ghi_chu                 NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_KhungGio_ThoiGian CHECK (ket_thuc > bat_dau),
    CONSTRAINT CK_CVHT_KhungGio_HinhThuc CHECK (hinh_thuc IN ('TRUC_TIEP','ONLINE','CA_HAI')),
    CONSTRAINT CK_CVHT_KhungGio_TT       CHECK (trang_thai IN ('MO','HUY')),
    CONSTRAINT CK_CVHT_KhungGio_SoCho    CHECK (so_cho_toi_da >= 1)
);
CREATE INDEX IX_CVHT_KhungGio_Cvht ON dbo.CVHT_KhungGioTuVan (user_uid_cvht, bat_dau) WHERE is_deleted = 0;

-- Đặt chỗ phải kiểm tra so_cho_toi_da trong transaction có khóa (UPDLOCK trên dòng khung giờ) để tránh đặt vượt.
CREATE TABLE dbo.CVHT_LichHen (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_khung_gio            BIGINT          NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    user_uid_cvht           UNIQUEIDENTIFIER NOT NULL,    -- phi chuẩn hóa từ khung giờ, để lọc nhanh
    hinh_thuc               VARCHAR(10)     NOT NULL,     -- TRUC_TIEP | ONLINE (SV chọn khi khung giờ CA_HAI)
    id_loai_van_de          BIGINT          NULL,         -- CVHT_DanhMuc (nhom = LOAI_VAN_DE_TU_VAN)
    noi_dung_mong_muon      NVARCHAR(2000)  NULL,
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('CHO_XAC_NHAN'),
    ly_do                   NVARCHAR(1000)  NULL,         -- lý do từ chối / hủy / đổi
    de_xuat_bat_dau         DATETIME        NULL,         -- khi trang_thai = DE_XUAT_DOI
    de_xuat_ket_thuc        DATETIME        NULL,
    user_uid_huy            UNIQUEIDENTIFIER NULL,
    link_hop                NVARCHAR(1000)  NULL,         -- ghi đè link của khung giờ (nếu có)
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_LichHen_KhungGio FOREIGN KEY (id_khung_gio)   REFERENCES dbo.CVHT_KhungGioTuVan(id),
    CONSTRAINT FK_CVHT_LichHen_VanDe    FOREIGN KEY (id_loai_van_de) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_LichHen_HinhThuc CHECK (hinh_thuc IN ('TRUC_TIEP','ONLINE')),
    CONSTRAINT CK_CVHT_LichHen_TT CHECK (trang_thai IN
        ('CHO_XAC_NHAN','DA_XAC_NHAN','TU_CHOI','DE_XUAT_DOI','HUY','HOAN_THANH','VANG_MAT')),
    CONSTRAINT CK_CVHT_LichHen_DeXuat CHECK (
        trang_thai <> 'DE_XUAT_DOI' OR (de_xuat_bat_dau IS NOT NULL AND de_xuat_ket_thuc > de_xuat_bat_dau))
);
-- Một SV không giữ 2 lịch hẹn còn hiệu lực trong cùng khung giờ.
CREATE UNIQUE INDEX UX_CVHT_LichHen_SvKhungGio ON dbo.CVHT_LichHen (id_khung_gio, id_sv)
    WHERE trang_thai IN ('CHO_XAC_NHAN','DA_XAC_NHAN','DE_XUAT_DOI') AND is_deleted = 0;
CREATE INDEX IX_CVHT_LichHen_Cvht ON dbo.CVHT_LichHen (user_uid_cvht, trang_thai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_LichHen_Sv   ON dbo.CVHT_LichHen (id_sv, created_time DESC) WHERE is_deleted = 0;
GO

/* =====================================================================
   C3. PHIẾU TƯ VẤN (CVHT-11, 12)
   ===================================================================== */

CREATE TABLE dbo.CVHT_PhieuTuVan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma_phieu                VARCHAR(30)     NOT NULL,     -- VD: TV-20241-000123
    id_sv                   NVARCHAR(50)    NOT NULL,
    user_uid_cvht           UNIQUEIDENTIFIER NOT NULL,
    id_ky_hoc               BIGINT          NOT NULL,
    id_lich_hen             BIGINT          NULL,         -- nếu tạo từ lịch hẹn (CVHT-21.12)
    thoi_gian               DATETIME        NOT NULL,
    thoi_luong_phut         INT             NULL,
    hinh_thuc               VARCHAR(10)     NOT NULL,     -- TRUC_TIEP | ONLINE | DIEN_THOAI | TIN_NHAN
    noi_dung_trao_doi       NVARCHAR(MAX)   NULL,
    huong_xu_ly             NVARCHAR(MAX)   NULL,
    ket_luan                NVARCHAR(MAX)   NULL,
    ngay_theo_doi_tiep      DATE            NULL,
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('NHAP'),   -- NHAP | HOAN_TAT
    sv_duoc_xem             BIT             NOT NULL DEFAULT(1),        -- 0 = ghi chú nội bộ, SV không thấy
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_PhieuTuVan_Ky      FOREIGN KEY (id_ky_hoc)   REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_PhieuTuVan_LichHen FOREIGN KEY (id_lich_hen) REFERENCES dbo.CVHT_LichHen(id),
    CONSTRAINT CK_CVHT_PhieuTuVan_HinhThuc CHECK (hinh_thuc IN ('TRUC_TIEP','ONLINE','DIEN_THOAI','TIN_NHAN')),
    CONSTRAINT CK_CVHT_PhieuTuVan_TT       CHECK (trang_thai IN ('NHAP','HOAN_TAT'))
);
CREATE UNIQUE INDEX UX_CVHT_PhieuTuVan_Ma      ON dbo.CVHT_PhieuTuVan (ma_phieu) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_PhieuTuVan_LichHen ON dbo.CVHT_PhieuTuVan (id_lich_hen) WHERE id_lich_hen IS NOT NULL AND is_deleted = 0;
CREATE INDEX IX_CVHT_PhieuTuVan_Sv   ON dbo.CVHT_PhieuTuVan (id_sv, thoi_gian DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_PhieuTuVan_Cvht ON dbo.CVHT_PhieuTuVan (user_uid_cvht, id_ky_hoc) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_PhieuTuVan_TheoDoi ON dbo.CVHT_PhieuTuVan (ngay_theo_doi_tiep) WHERE ngay_theo_doi_tiep IS NOT NULL AND is_deleted = 0;

-- Một phiếu có thể chạm nhiều loại vấn đề (báo cáo theo nội dung tư vấn - CVHT-18.05).
CREATE TABLE dbo.CVHT_PhieuTuVan_VanDe (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_phieu_tu_van         BIGINT          NOT NULL,
    id_loai_van_de          BIGINT          NOT NULL,     -- CVHT_DanhMuc (LOAI_VAN_DE_TU_VAN)
    is_chinh                BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_PTV_VanDe_Phieu FOREIGN KEY (id_phieu_tu_van) REFERENCES dbo.CVHT_PhieuTuVan(id),
    CONSTRAINT FK_CVHT_PTV_VanDe_DM    FOREIGN KEY (id_loai_van_de)  REFERENCES dbo.CVHT_DanhMuc(id)
);
CREATE UNIQUE INDEX UX_CVHT_PTV_VanDe ON dbo.CVHT_PhieuTuVan_VanDe (id_phieu_tu_van, id_loai_van_de) WHERE is_deleted = 0;

-- Phiếu xử lý những cảnh báo nào.
CREATE TABLE dbo.CVHT_PhieuTuVan_CanhBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_phieu_tu_van         BIGINT          NOT NULL,
    id_canh_bao             BIGINT          NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_PTV_CB_Phieu   FOREIGN KEY (id_phieu_tu_van) REFERENCES dbo.CVHT_PhieuTuVan(id),
    CONSTRAINT FK_CVHT_PTV_CB_CanhBao FOREIGN KEY (id_canh_bao)     REFERENCES dbo.CVHT_CanhBao(id)
);
CREATE UNIQUE INDEX UX_CVHT_PTV_CB ON dbo.CVHT_PhieuTuVan_CanhBao (id_phieu_tu_van, id_canh_bao) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_PTV_CB_CanhBao ON dbo.CVHT_PhieuTuVan_CanhBao (id_canh_bao) WHERE is_deleted = 0;
GO

/* =====================================================================
   C4. GIAO VIỆC / NHẮC VIỆC (CVHT-13)
   ===================================================================== */

CREATE TABLE dbo.CVHT_NhiemVu (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    tieu_de                 NVARCHAR(300)   NOT NULL,
    mo_ta                   NVARCHAR(MAX)   NULL,
    user_uid_giao           UNIQUEIDENTIFIER NOT NULL,
    id_ky_hoc               BIGINT          NULL,
    id_phieu_tu_van         BIGINT          NULL,         -- giao từ buổi tư vấn (CVHT-11.09)
    han_hoan_thanh          DATETIME        NULL,
    nhac_truoc_gio          INT             NULL,         -- nhắc tự động trước hạn N giờ
    yeu_cau_minh_chung      BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_NhiemVu_Ky    FOREIGN KEY (id_ky_hoc)       REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_NhiemVu_Phieu FOREIGN KEY (id_phieu_tu_van) REFERENCES dbo.CVHT_PhieuTuVan(id)
);
CREATE INDEX IX_CVHT_NhiemVu_Giao ON dbo.CVHT_NhiemVu (user_uid_giao, han_hoan_thanh) WHERE is_deleted = 0;

-- Mỗi SV một dòng, trạng thái riêng (giao cho nhóm SV - CVHT-13.03).
CREATE TABLE dbo.CVHT_NhiemVu_SinhVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_nhiem_vu             BIGINT          NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('CHUA_LAM'),  -- CHUA_LAM | DANG_LAM | DA_HOAN_THANH | HUY
    bao_cao_ket_qua         NVARCHAR(MAX)   NULL,         -- SV cập nhật
    ngay_hoan_thanh         DATETIME        NULL,
    nhan_xet_cvht           NVARCHAR(2000)  NULL,
    cvht_da_xac_nhan        BIT             NOT NULL DEFAULT(0),
    so_lan_nhac             INT             NOT NULL DEFAULT(0),
    lan_nhac_cuoi           DATETIME        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_NVSV_NhiemVu FOREIGN KEY (id_nhiem_vu) REFERENCES dbo.CVHT_NhiemVu(id),
    CONSTRAINT CK_CVHT_NVSV_TT CHECK (trang_thai IN ('CHUA_LAM','DANG_LAM','DA_HOAN_THANH','HUY')),
    CONSTRAINT CK_CVHT_NVSV_HoanThanh CHECK (trang_thai <> 'DA_HOAN_THANH' OR ngay_hoan_thanh IS NOT NULL)
);
CREATE UNIQUE INDEX UX_CVHT_NVSV ON dbo.CVHT_NhiemVu_SinhVien (id_nhiem_vu, id_sv) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_NVSV_Sv ON dbo.CVHT_NhiemVu_SinhVien (id_sv, trang_thai) WHERE is_deleted = 0;
GO

/* =====================================================================
   C5. YÊU CẦU CỦA SV (CVHT-22)
   Chuyển yêu cầu sang đơn vị chức năng (22.10) = tạo CVHT_Case với nguon_loai = 'YEU_CAU'.
   ===================================================================== */

CREATE TABLE dbo.CVHT_YeuCau (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma_yeu_cau              VARCHAR(30)     NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    user_uid_nguoi_gui      UNIQUEIDENTIFIER NOT NULL,    -- SV hoặc phụ huynh gửi thay
    user_uid_cvht           UNIQUEIDENTIFIER NULL,        -- CVHT tiếp nhận (gán theo phân công khi tạo)
    id_loai_yeu_cau         BIGINT          NOT NULL,     -- CVHT_DanhMuc (LOAI_YEU_CAU: học tập, học vụ, tài chính, đời sống...)
    tieu_de                 NVARCHAR(300)   NOT NULL,
    noi_dung                NVARCHAR(MAX)   NOT NULL,
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('MOI'),
    ngay_tiep_nhan          DATETIME        NULL,
    ngay_dong               DATETIME        NULL,
    danh_gia_hai_long       TINYINT         NULL,         -- 1..5, SV đánh giá sau khi đóng
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_YeuCau_Loai FOREIGN KEY (id_loai_yeu_cau) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_YeuCau_TT CHECK (trang_thai IN ('MOI','DA_TIEP_NHAN','DANG_XU_LY','DA_TRA_LOI','DA_CHUYEN','DONG')),
    CONSTRAINT CK_CVHT_YeuCau_DanhGia CHECK (danh_gia_hai_long IS NULL OR danh_gia_hai_long BETWEEN 1 AND 5)
);
CREATE UNIQUE INDEX UX_CVHT_YeuCau_Ma ON dbo.CVHT_YeuCau (ma_yeu_cau) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_YeuCau_Cvht ON dbo.CVHT_YeuCau (user_uid_cvht, trang_thai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_YeuCau_Sv   ON dbo.CVHT_YeuCau (id_sv, created_time DESC) WHERE is_deleted = 0;

-- Trao đổi theo thread; is_noi_bo = ghi chú giữa cán bộ, SV không thấy.
CREATE TABLE dbo.CVHT_YeuCau_PhanHoi (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_yeu_cau              BIGINT          NOT NULL,
    user_uid_nguoi_gui      UNIQUEIDENTIFIER NOT NULL,
    noi_dung                NVARCHAR(MAX)   NOT NULL,
    is_noi_bo               BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_YCPH_YeuCau FOREIGN KEY (id_yeu_cau) REFERENCES dbo.CVHT_YeuCau(id)
);
CREATE INDEX IX_CVHT_YCPH_YeuCau ON dbo.CVHT_YeuCau_PhanHoi (id_yeu_cau, created_time) WHERE is_deleted = 0;
GO

/* =====================================================================
   C6. CASE / CHUYỂN XỬ LÝ (CVHT-23)
   ===================================================================== */

CREATE TABLE dbo.CVHT_Case (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma_case                 VARCHAR(30)     NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    nguon_loai              VARCHAR(15)     NOT NULL,     -- CANH_BAO | PHIEU_TU_VAN | YEU_CAU | DE_TAI | THU_CONG
    nguon_id                BIGINT          NULL,         -- id bản ghi nguồn (liên kết đa hình)
    tieu_de                 NVARCHAR(300)   NOT NULL,
    mo_ta                   NVARCHAR(MAX)   NULL,
    id_loai_case            BIGINT          NULL,         -- CVHT_DanhMuc (LOAI_CASE)
    muc_do                  VARCHAR(15)     NOT NULL DEFAULT('TRUNG_BINH'),
    id_don_vi_xu_ly         BIGINT          NULL,         -- CVHT_DanhMuc (DON_VI_XU_LY): Khoa, P.Đào tạo, P.CTSV, Tài chính...
    user_uid_phu_trach      UNIQUEIDENTIFIER NULL,
    user_uid_tao            UNIQUEIDENTIFIER NOT NULL,
    han_xu_ly               DATETIME        NULL,
    tien_do_phan_tram       TINYINT         NOT NULL DEFAULT(0),
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('MOI'),
    ket_qua_xu_ly           NVARCHAR(MAX)   NULL,
    ngay_dong               DATETIME        NULL,
    so_lan_mo_lai           INT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_Case_Loai  FOREIGN KEY (id_loai_case)    REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT FK_CVHT_Case_DonVi FOREIGN KEY (id_don_vi_xu_ly) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_Case_Nguon CHECK (nguon_loai IN ('CANH_BAO','PHIEU_TU_VAN','YEU_CAU','DE_TAI','THU_CONG')),
    CONSTRAINT CK_CVHT_Case_NguonId CHECK ((nguon_loai = 'THU_CONG') OR nguon_id IS NOT NULL),
    CONSTRAINT CK_CVHT_Case_MucDo CHECK (muc_do IN ('THAP','TRUNG_BINH','CAO','NGHIEM_TRONG')),
    CONSTRAINT CK_CVHT_Case_TT CHECK (trang_thai IN ('MOI','DA_CHUYEN','DA_TIEP_NHAN','DANG_XU_LY','DA_XU_LY','DONG')),
    CONSTRAINT CK_CVHT_Case_TienDo CHECK (tien_do_phan_tram BETWEEN 0 AND 100),
    CONSTRAINT CK_CVHT_Case_Dong CHECK ((trang_thai = 'DONG' AND ngay_dong IS NOT NULL) OR (trang_thai <> 'DONG' AND ngay_dong IS NULL))
);
CREATE UNIQUE INDEX UX_CVHT_Case_Ma ON dbo.CVHT_Case (ma_case) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_Case_DonVi    ON dbo.CVHT_Case (id_don_vi_xu_ly, trang_thai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_Case_PhuTrach ON dbo.CVHT_Case (user_uid_phu_trach, trang_thai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_Case_Sv       ON dbo.CVHT_Case (id_sv, created_time DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_Case_Nguon    ON dbo.CVHT_Case (nguon_loai, nguon_id) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_Case_Han      ON dbo.CVHT_Case (han_xu_ly) WHERE trang_thai <> 'DONG' AND is_deleted = 0;  -- Case quá hạn

-- Nhật ký mọi thao tác trên Case (CVHT-23.14, 23.18).
CREATE TABLE dbo.CVHT_Case_LichSu (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_case                 BIGINT          NOT NULL,
    hanh_dong               VARCHAR(20)     NOT NULL,
    trang_thai_cu           VARCHAR(15)     NULL,
    trang_thai_moi          VARCHAR(15)     NULL,
    id_don_vi_cu            BIGINT          NULL,
    id_don_vi_moi           BIGINT          NULL,
    user_uid_phu_trach_cu   UNIQUEIDENTIFIER NULL,
    user_uid_phu_trach_moi  UNIQUEIDENTIFIER NULL,
    tien_do_phan_tram       TINYINT         NULL,
    noi_dung                NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_CaseLS_Case FOREIGN KEY (id_case) REFERENCES dbo.CVHT_Case(id),
    CONSTRAINT CK_CVHT_CaseLS_HanhDong CHECK (hanh_dong IN
        ('TAO','CHUYEN_DON_VI','TIEP_NHAN','DOI_PHU_TRACH','CAP_NHAT_TIEN_DO','GHI_KET_QUA','DONG','MO_LAI','BINH_LUAN'))
);
CREATE INDEX IX_CVHT_CaseLS_Case ON dbo.CVHT_Case_LichSu (id_case, created_time);
GO

/* =====================================================================
   C7. LIÊN HỆ / LÀM VIỆC VỚI PHỤ HUYNH (CVHT-15.03 → 15.12)
   ===================================================================== */

CREATE TABLE dbo.CVHT_LienHePhuHuynh (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_phu_huynh            BIGINT          NOT NULL,
    user_uid_cvht           UNIQUEIDENTIFIER NOT NULL,
    loai                    VARCHAR(15)     NOT NULL,     -- LIEN_HE | MOI_LAM_VIEC
    kenh                    VARCHAR(15)     NOT NULL,     -- DIEN_THOAI | EMAIL | TIN_NHAN | THONG_BAO_CONG | TRUC_TIEP
    ly_do                   NVARCHAR(1000)  NOT NULL,
    id_canh_bao             BIGINT          NULL,         -- liên hệ do cảnh báo nghiêm trọng (15.10)
    id_case                 BIGINT          NULL,
    thoi_diem               DATETIME        NOT NULL DEFAULT(GETDATE()),
    noi_dung_trao_doi       NVARCHAR(MAX)   NULL,
    y_kien_phu_huynh        NVARCHAR(MAX)   NULL,
    noi_dung_thong_nhat     NVARCHAR(MAX)   NULL,
    hanh_dong_tiep_theo     NVARCHAR(1000)  NULL,
    user_uid_chiu_trach_nhiem UNIQUEIDENTIFIER NULL,
    trang_thai_phan_hoi     VARCHAR(15)     NOT NULL DEFAULT('CHUA_PHAN_HOI'), -- CHUA_PHAN_HOI | DA_PHAN_HOI | KHONG_LIEN_LAC_DUOC
    -- Mời làm việc
    thoi_gian_hen           DATETIME        NULL,
    dia_diem_hen            NVARCHAR(255)   NULL,
    hinh_thuc_hen           VARCHAR(10)     NULL,         -- TRUC_TIEP | ONLINE
    trang_thai_xac_nhan     VARCHAR(10)     NULL,         -- CHO | DONG_Y | TU_CHOI | DOI_LICH
    ket_qua_lam_viec        NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_LHPH_PhuHuynh FOREIGN KEY (id_phu_huynh) REFERENCES dbo.CVHT_PhuHuynh(id),
    CONSTRAINT FK_CVHT_LHPH_CanhBao  FOREIGN KEY (id_canh_bao)  REFERENCES dbo.CVHT_CanhBao(id),
    CONSTRAINT FK_CVHT_LHPH_Case     FOREIGN KEY (id_case)      REFERENCES dbo.CVHT_Case(id),
    CONSTRAINT CK_CVHT_LHPH_Loai CHECK (loai IN ('LIEN_HE','MOI_LAM_VIEC')),
    CONSTRAINT CK_CVHT_LHPH_Kenh CHECK (kenh IN ('DIEN_THOAI','EMAIL','TIN_NHAN','THONG_BAO_CONG','TRUC_TIEP')),
    CONSTRAINT CK_CVHT_LHPH_PhanHoi CHECK (trang_thai_phan_hoi IN ('CHUA_PHAN_HOI','DA_PHAN_HOI','KHONG_LIEN_LAC_DUOC')),
    CONSTRAINT CK_CVHT_LHPH_HinhThuc CHECK (hinh_thuc_hen IS NULL OR hinh_thuc_hen IN ('TRUC_TIEP','ONLINE')),
    CONSTRAINT CK_CVHT_LHPH_XacNhan CHECK (trang_thai_xac_nhan IS NULL OR trang_thai_xac_nhan IN ('CHO','DONG_Y','TU_CHOI','DOI_LICH')),
    CONSTRAINT CK_CVHT_LHPH_Moi CHECK (loai <> 'MOI_LAM_VIEC' OR (thoi_gian_hen IS NOT NULL AND trang_thai_xac_nhan IS NOT NULL))
);
CREATE INDEX IX_CVHT_LHPH_Sv       ON dbo.CVHT_LienHePhuHuynh (id_sv, thoi_diem DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_LHPH_PhuHuynh ON dbo.CVHT_LienHePhuHuynh (id_phu_huynh, thoi_diem DESC) WHERE is_deleted = 0;
GO

/* =====================================================================
   C8. KẾ HOẠCH HỌC TẬP CÁ NHÂN (CVHT-16)
   ===================================================================== */

CREATE TABLE dbo.CVHT_KeHoachHocTap (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_ky_hoc               BIGINT          NOT NULL,
    muc_tieu_gpa            DECIMAL(3,2)    NULL,
    so_tc_du_kien           DECIMAL(5,1)    NULL,         -- có thể tính lại từ chi tiết; lưu theo SV nhập
    ghi_chu_sv              NVARCHAR(2000)  NULL,
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('NHAP'),  -- NHAP | CHO_DUYET | CAN_SUA | DA_DUYET
    nhan_xet_cvht           NVARCHAR(2000)  NULL,
    user_uid_duyet          UNIQUEIDENTIFIER NULL,
    ngay_duyet              DATETIME        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_KHHT_Ky FOREIGN KEY (id_ky_hoc) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_KHHT_TT  CHECK (trang_thai IN ('NHAP','CHO_DUYET','CAN_SUA','DA_DUYET')),
    CONSTRAINT CK_CVHT_KHHT_GPA CHECK (muc_tieu_gpa IS NULL OR muc_tieu_gpa BETWEEN 0 AND 4)
);
CREATE UNIQUE INDEX UX_CVHT_KHHT ON dbo.CVHT_KeHoachHocTap (id_sv, id_ky_hoc) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_KeHoachHocTap_ChiTiet (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_ke_hoach             BIGINT          NOT NULL,
    id_mon                  INT             NOT NULL,     -- dmMonHoc.ID_mon
    loai                    VARCHAR(10)     NOT NULL,     -- HOC_MOI | HOC_LAI | CAI_THIEN
    so_tin_chi              DECIMAL(4,1)    NULL,
    thu_tu_uu_tien          INT             NULL,
    ket_qua                 VARCHAR(12)     NOT NULL DEFAULT('CHUA_RO'),  -- CHUA_RO | DA_DANG_KY | DAT | KHONG_DAT | KHONG_HOC
    ghi_chu                 NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_KHHTCT_KeHoach FOREIGN KEY (id_ke_hoach) REFERENCES dbo.CVHT_KeHoachHocTap(id),
    CONSTRAINT CK_CVHT_KHHTCT_Loai   CHECK (loai IN ('HOC_MOI','HOC_LAI','CAI_THIEN')),
    CONSTRAINT CK_CVHT_KHHTCT_KetQua CHECK (ket_qua IN ('CHUA_RO','DA_DANG_KY','DAT','KHONG_DAT','KHONG_HOC'))
);
CREATE UNIQUE INDEX UX_CVHT_KHHTCT ON dbo.CVHT_KeHoachHocTap_ChiTiet (id_ke_hoach, id_mon) WHERE is_deleted = 0;
GO

/* =====================================================================
   D1. HOẠT ĐỘNG / TIMELINE (CVHT-12, 19, 18.08)
   Mọi thao tác ở nhóm C ghi 1 dòng vào đây (trong cùng transaction với nghiệp vụ).
   Hoạt động nhập tay (họp lớp, liên hệ ngoài hệ thống) cũng ghi vào đây với is_nhap_tay = 1.
   ===================================================================== */

CREATE TABLE dbo.CVHT_HoatDong (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai_hoat_dong          VARCHAR(25)     NOT NULL,
    user_uid_thuc_hien      UNIQUEIDENTIFIER NOT NULL,
    id_sv                   NVARCHAR(50)    NULL,         -- hoạt động với 1 SV
    id_lop                  INT             NULL,         -- hoạt động với cả lớp (họp lớp)
    id_ky_hoc               BIGINT          NULL,
    thoi_diem               DATETIME        NOT NULL DEFAULT(GETDATE()),
    tieu_de                 NVARCHAR(300)   NOT NULL,
    noi_dung                NVARCHAR(MAX)   NULL,
    doi_tuong_loai          VARCHAR(30)     NULL,         -- bảng nguồn: PHIEU_TU_VAN, CASE, CANH_BAO, LICH_HEN...
    doi_tuong_id            BIGINT          NULL,
    is_nhap_tay             BIT             NOT NULL DEFAULT(0),
    sv_duoc_xem             BIT             NOT NULL DEFAULT(0),  -- hiện trên timeline phía SV
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_HoatDong_Ky FOREIGN KEY (id_ky_hoc) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_HoatDong_Loai CHECK (loai_hoat_dong IN (
        'HOP_LOP','TU_VAN_CA_NHAN','LICH_HEN','LIEN_HE_SV','LIEN_HE_PHU_HUYNH','XU_LY_CANH_BAO',
        'XU_LY_YEU_CAU','XU_LY_CASE','GIAO_VIEC','KE_HOACH_HOC_TAP','GUI_THONG_BAO','HO_TRO_DE_TAI','KHAC')),
    CONSTRAINT CK_CVHT_HoatDong_DoiTuong CHECK ((doi_tuong_loai IS NULL AND doi_tuong_id IS NULL) OR (doi_tuong_loai IS NOT NULL AND doi_tuong_id IS NOT NULL))
);
CREATE INDEX IX_CVHT_HoatDong_Sv   ON dbo.CVHT_HoatDong (id_sv, thoi_diem DESC)  WHERE id_sv IS NOT NULL AND is_deleted = 0;
CREATE INDEX IX_CVHT_HoatDong_Lop  ON dbo.CVHT_HoatDong (id_lop, thoi_diem DESC) WHERE id_lop IS NOT NULL AND is_deleted = 0;
CREATE INDEX IX_CVHT_HoatDong_User ON dbo.CVHT_HoatDong (user_uid_thuc_hien, thoi_diem DESC) INCLUDE (loai_hoat_dong) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_HoatDong_DoiTuong ON dbo.CVHT_HoatDong (doi_tuong_loai, doi_tuong_id) WHERE doi_tuong_id IS NOT NULL;
GO

/* =====================================================================
   D2. THÔNG BÁO (CVHT-14, 13.08, 15.05)
   ===================================================================== */

CREATE TABLE dbo.CVHT_ThongBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai                    VARCHAR(15)     NOT NULL DEFAULT('THONG_BAO'),  -- THONG_BAO | NHAC_VIEC | CANH_BAO | HE_THONG
    tieu_de                 NVARCHAR(300)   NOT NULL,
    noi_dung                NVARCHAR(MAX)   NOT NULL,
    user_uid_gui            UNIQUEIDENTIFIER NULL,        -- NULL = hệ thống tự gửi
    kenh_app                BIT             NOT NULL DEFAULT(1),
    kenh_email              BIT             NOT NULL DEFAULT(0),
    kenh_sms                BIT             NOT NULL DEFAULT(0),
    doi_tuong_loai          VARCHAR(30)     NULL,         -- nguồn phát sinh: NHIEM_VU, CASE, CANH_BAO, LICH_HEN...
    doi_tuong_id            BIGINT          NULL,
    hen_gio_gui             DATETIME        NULL,
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('NHAP'),  -- NHAP | CHO_GUI | DANG_GUI | DA_GUI | HUY
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_ThongBao_Loai CHECK (loai IN ('THONG_BAO','NHAC_VIEC','CANH_BAO','HE_THONG')),
    CONSTRAINT CK_CVHT_ThongBao_TT   CHECK (trang_thai IN ('NHAP','CHO_GUI','DANG_GUI','DA_GUI','HUY')),
    CONSTRAINT CK_CVHT_ThongBao_Kenh CHECK (kenh_app = 1 OR kenh_email = 1 OR kenh_sms = 1)
);
CREATE INDEX IX_CVHT_ThongBao_Gui ON dbo.CVHT_ThongBao (user_uid_gui, created_time DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_ThongBao_Hen ON dbo.CVHT_ThongBao (hen_gio_gui) WHERE trang_thai = 'CHO_GUI' AND is_deleted = 0;

-- Mỗi người nhận x mỗi kênh = 1 dòng (theo dõi gửi/đọc riêng - CVHT-14.07).
-- Gửi cho lớp/nhóm: bung danh sách người nhận tại thời điểm gửi.
-- Phụ huynh chưa có tài khoản vẫn nhận email/SMS được: user_uid_nhan NULL, dùng dia_chi_nhan.
CREATE TABLE dbo.CVHT_ThongBao_NguoiNhan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_thong_bao            BIGINT          NOT NULL,
    loai_nguoi_nhan         VARCHAR(10)     NOT NULL,     -- SINH_VIEN | PHU_HUYNH | CAN_BO
    user_uid_nhan           UNIQUEIDENTIFIER NULL,
    id_sv                   NVARCHAR(50)    NULL,         -- SV liên quan (với phụ huynh: thông báo về SV nào)
    id_phu_huynh            BIGINT          NULL,
    kenh                    VARCHAR(5)      NOT NULL,     -- APP | EMAIL | SMS
    dia_chi_nhan            NVARCHAR(255)   NULL,         -- email/sđt tại thời điểm gửi (snapshot)
    trang_thai_gui          VARCHAR(10)     NOT NULL DEFAULT('CHO'),  -- CHO | DA_GUI | LOI | BO_QUA
    so_lan_thu              TINYINT         NOT NULL DEFAULT(0),
    loi                     NVARCHAR(1000)  NULL,
    gui_luc                 DATETIME        NULL,
    da_doc_luc              DATETIME        NULL,         -- chỉ áp dụng kênh APP
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_TBNN_ThongBao FOREIGN KEY (id_thong_bao) REFERENCES dbo.CVHT_ThongBao(id),
    CONSTRAINT FK_CVHT_TBNN_TaiKhoan FOREIGN KEY (user_uid_nhan) REFERENCES dbo.CVHT_TaiKhoan(user_uid),
    CONSTRAINT FK_CVHT_TBNN_PhuHuynh FOREIGN KEY (id_phu_huynh) REFERENCES dbo.CVHT_PhuHuynh(id),
    CONSTRAINT CK_CVHT_TBNN_Loai CHECK (loai_nguoi_nhan IN ('SINH_VIEN','PHU_HUYNH','CAN_BO')),
    CONSTRAINT CK_CVHT_TBNN_Kenh CHECK (kenh IN ('APP','EMAIL','SMS')),
    CONSTRAINT CK_CVHT_TBNN_TT   CHECK (trang_thai_gui IN ('CHO','DA_GUI','LOI','BO_QUA')),
    CONSTRAINT CK_CVHT_TBNN_App  CHECK (kenh <> 'APP' OR user_uid_nhan IS NOT NULL),
    CONSTRAINT CK_CVHT_TBNN_Ngoai CHECK (kenh = 'APP' OR dia_chi_nhan IS NOT NULL)
);
CREATE INDEX IX_CVHT_TBNN_ThongBao ON dbo.CVHT_ThongBao_NguoiNhan (id_thong_bao, trang_thai_gui);
-- Hộp thư của người dùng (đếm chưa đọc).
CREATE INDEX IX_CVHT_TBNN_HopThu ON dbo.CVHT_ThongBao_NguoiNhan (user_uid_nhan, da_doc_luc, created_time DESC)
    WHERE kenh = 'APP' AND is_deleted = 0;
-- Hàng đợi worker gửi email/SMS.
CREATE INDEX IX_CVHT_TBNN_HangDoi ON dbo.CVHT_ThongBao_NguoiNhan (trang_thai_gui, so_lan_thu)
    WHERE trang_thai_gui IN ('CHO','LOI') AND kenh <> 'APP';
GO

/* =====================================================================
   D3. KHO TÀI LIỆU (CVHT-20; giai đoạn 2 dùng làm nguồn tri thức chatbot)
   File lưu ở CVHT_TepDinhKem (doi_tuong_loai = 'TAI_LIEU').
   ===================================================================== */

CREATE TABLE dbo.CVHT_TaiLieu (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai                    VARCHAR(15)     NOT NULL,     -- QUY_CHE | QUY_DINH | QUY_TRINH | HUONG_DAN | BIEU_MAU | VAN_BAN
    tieu_de                 NVARCHAR(500)   NOT NULL,
    so_hieu                 NVARCHAR(100)   NULL,
    co_quan_ban_hanh        NVARCHAR(255)   NULL,
    ngay_ban_hanh           DATE            NULL,
    ngay_hieu_luc           DATE            NULL,
    ngay_het_hieu_luc       DATE            NULL,
    phien_ban               INT             NOT NULL DEFAULT(1),
    id_tai_lieu_goc         BIGINT          NULL,         -- chuỗi phiên bản: trỏ về bản đầu tiên
    is_ban_hien_hanh        BIT             NOT NULL DEFAULT(1),
    tom_tat                 NVARCHAR(2000)  NULL,
    tu_khoa                 NVARCHAR(500)   NULL,
    doi_tuong_xem           VARCHAR(10)     NOT NULL DEFAULT('TAT_CA'),  -- TAT_CA | CAN_BO | SINH_VIEN
    ngay_dang               DATETIME        NOT NULL DEFAULT(GETDATE()),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_TaiLieu_Goc FOREIGN KEY (id_tai_lieu_goc) REFERENCES dbo.CVHT_TaiLieu(id),
    CONSTRAINT CK_CVHT_TaiLieu_Loai CHECK (loai IN ('QUY_CHE','QUY_DINH','QUY_TRINH','HUONG_DAN','BIEU_MAU','VAN_BAN')),
    CONSTRAINT CK_CVHT_TaiLieu_DoiTuong CHECK (doi_tuong_xem IN ('TAT_CA','CAN_BO','SINH_VIEN')),
    CONSTRAINT CK_CVHT_TaiLieu_HieuLuc CHECK (ngay_het_hieu_luc IS NULL OR ngay_hieu_luc IS NULL OR ngay_het_hieu_luc >= ngay_hieu_luc)
);
CREATE INDEX IX_CVHT_TaiLieu_Loai ON dbo.CVHT_TaiLieu (loai, is_ban_hien_hanh, ngay_dang DESC) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_TaiLieu_HienHanh ON dbo.CVHT_TaiLieu (id_tai_lieu_goc)
    WHERE is_ban_hien_hanh = 1 AND id_tai_lieu_goc IS NOT NULL AND is_deleted = 0;
-- Tìm kiếm (20.07): bật Full-Text Index trên tieu_de, tom_tat, tu_khoa khi triển khai (cần Full-Text Catalog).
GO

/* =====================================================================
   DỮ LIỆU KHỞI TẠO: DANH MỤC CẤU HÌNH (trường có thể sửa/bổ sung)
   ===================================================================== */
INSERT INTO dbo.CVHT_DanhMuc (nhom, ma, ten, thu_tu) VALUES
 ('LOAI_VAN_DE_TU_VAN', 'HOC_TAP',       N'Học tập, kết quả học tập',     1),
 ('LOAI_VAN_DE_TU_VAN', 'DANG_KY_HP',    N'Đăng ký học phần, kế hoạch học', 2),
 ('LOAI_VAN_DE_TU_VAN', 'HOC_VU',        N'Học vụ, thủ tục',              3),
 ('LOAI_VAN_DE_TU_VAN', 'TAI_CHINH',     N'Học phí, học bổng, tài chính', 4),
 ('LOAI_VAN_DE_TU_VAN', 'TAM_LY',        N'Tâm lý, đời sống',             5),
 ('LOAI_VAN_DE_TU_VAN', 'NGHE_NGHIEP',   N'Định hướng nghề nghiệp',       6),
 ('LOAI_VAN_DE_TU_VAN', 'KHAC',          N'Khác',                         99),

 ('LOAI_YEU_CAU',       'HOC_TAP',       N'Học tập',                      1),
 ('LOAI_YEU_CAU',       'HOC_VU',        N'Học vụ',                       2),
 ('LOAI_YEU_CAU',       'TAI_CHINH',     N'Tài chính',                    3),
 ('LOAI_YEU_CAU',       'DOI_SONG',      N'Đời sống, công tác sinh viên', 4),
 ('LOAI_YEU_CAU',       'KHAC',          N'Khác',                         99),

 ('DON_VI_XU_LY',       'KHOA',          N'Khoa quản lý sinh viên',       1),
 ('DON_VI_XU_LY',       'PHONG_DAO_TAO', N'Phòng Đào tạo',                2),
 ('DON_VI_XU_LY',       'PHONG_CTSV',    N'Phòng Công tác sinh viên',     3),
 ('DON_VI_XU_LY',       'TAI_CHINH',     N'Phòng Tài chính - Kế toán',    4),
 ('DON_VI_XU_LY',       'KHAC',          N'Đơn vị khác',                  99),

 ('LOAI_CASE',          'HOC_VU',        N'Học vụ',                       1),
 ('LOAI_CASE',          'KY_LUAT',       N'Kỷ luật, vi phạm',             2),
 ('LOAI_CASE',          'TAI_CHINH',     N'Tài chính',                    3),
 ('LOAI_CASE',          'TAM_LY',        N'Hỗ trợ tâm lý',                4),
 ('LOAI_CASE',          'KHAC',          N'Khác',                         99);
GO

/* =====================================================================
   PHẦN 3. DỮ LIỆU ĐÀO TẠO (bảng tái sử dụng) + BỔ SUNG
   Phục vụ CVHT-01, 04, 05, 06, 08, 09, 10, 17.
   ❓ Các bảng có đánh dấu ❓ chưa đối chiếu cột thật ở DB nguồn: tên cột do thiết kế mới đề xuất,
      job đồng bộ chịu trách nhiệm map.
   ===================================================================== */

/* ---------- 3.1 Chương trình đào tạo (CVHT-05, 17) ---------- */

-- ❓
CREATE TABLE dbo.dmMonHoc (
    ID_mon                  INT             NOT NULL PRIMARY KEY,
    Ky_hieu                 NVARCHAR(50)    NOT NULL,
    Ten_mon                 NVARCHAR(250)   NOT NULL,
    Ten_tieng_anh           NVARCHAR(250)   NULL,
    ID_bo_mon               INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_dmMonHoc_KyHieu ON dbo.dmMonHoc (Ky_hieu);

CREATE TABLE dbo.PLAN_ChuongTrinhDaoTao (
    ID_dt                   INT             NOT NULL PRIMARY KEY,
    Ky_hieu_ctdt            NVARCHAR(50)    NULL,
    MaKhung                 NVARCHAR(50)    NULL,
    ID_he                   INT             NULL,
    ID_khoa                 INT             NULL,
    id_nganh                INT             NULL,
    ID_chuyen_nganh         INT             NULL,
    Khoa_hoc                INT             NULL,
    Nien_khoa_ctdt          NVARCHAR(50)    NULL,
    So_hoc_trinh            REAL            NULL,         -- tổng tín chỉ yêu cầu tốt nghiệp (CVHT-17.01)
    So_ky_hoc               INT             NULL,         -- số kỳ thiết kế (dùng tính nguy cơ chậm tốt nghiệp)
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

CREATE TABLE dbo.PLAN_ChuongTrinhDaoTaoChiTiet (
    ID_dt_mon               INT             NOT NULL PRIMARY KEY,
    ID_dt                   INT             NOT NULL,
    ID_mon                  INT             NOT NULL,
    Ky_thu                  INT             NULL,         -- kỳ dự kiến trong kế hoạch chuẩn
    So_hoc_trinh            REAL            NULL,         -- số tín chỉ
    Tu_chon                 BIT             NOT NULL DEFAULT(0),
    Nhom_tu_chon            INT             NULL,         -- khớp PLAN_ChuongTrinhDaoTaoNhomTuChon.Nhom_tu_chon
    Kien_thuc               INT             NULL,         -- khối kiến thức
    Khong_tinh_TBCHT        BIT             NOT NULL DEFAULT(0),
    Mon_tot_nghiep          BIT             NOT NULL DEFAULT(0),
    Mon_dk_tn               BIT             NOT NULL DEFAULT(0),   -- môn điều kiện tốt nghiệp
    Mon_chuan_dau_ra        BIT             NOT NULL DEFAULT(0),
    Mon_khoa_luan           BIT             NOT NULL DEFAULT(0),
    HocPhan_DaiCuong        BIT             NOT NULL DEFAULT(0),
    STT_mon                 INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_PLAN_CTDTChiTiet ON dbo.PLAN_ChuongTrinhDaoTaoChiTiet (ID_dt, ID_mon) WHERE is_deleted = 0;

-- ❓ Yêu cầu của từng nhóm tự chọn (CVHT-05.03, 17.05: tự chọn còn thiếu).
CREATE TABLE dbo.PLAN_ChuongTrinhDaoTaoNhomTuChon (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_dt                   INT             NOT NULL,
    Nhom_tu_chon            INT             NOT NULL,
    Ten_nhom                NVARCHAR(250)   NULL,
    So_tin_chi_yeu_cau      REAL            NULL,
    So_mon_yeu_cau          INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_PLAN_CTDTNhomTuChon ON dbo.PLAN_ChuongTrinhDaoTaoNhomTuChon (ID_dt, Nhom_tu_chon) WHERE is_deleted = 0;

CREATE TABLE dbo.PLAN_ChuongTrinhDaoTaoRangBuoc (
    ID_rb                   INT             NOT NULL PRIMARY KEY,
    ID_dt                   INT             NULL,
    ID_mon                  INT             NOT NULL,
    ID_mon_rb               INT             NOT NULL,     -- môn điều kiện
    Loai_rang_buoc          TINYINT         NOT NULL,     -- 1 Tiên quyết | 2 Học trước | 3 Song hành | 4 Thay thế
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_PLAN_RangBuoc_Loai CHECK (Loai_rang_buoc BETWEEN 1 AND 4)
);
CREATE INDEX IX_PLAN_RangBuoc_Mon ON dbo.PLAN_ChuongTrinhDaoTaoRangBuoc (ID_dt, ID_mon);

/* ---------- 3.2 Kết quả từng học phần (CVHT-04.01, 04.06, 05.07-05.09, 17) ---------- */

CREATE TABLE dbo.MARK_TongHopDiem_MonHoc_TheoSinhVien (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_SV                   NVARCHAR(50)    NOT NULL,
    ID_mon                  INT             NOT NULL,
    ID_dt                   INT             NOT NULL,
    Nam_hoc                 NVARCHAR(10)    NULL,         -- năm học có điểm cao nhất
    So_tin_chi              REAL            NULL,
    TBCMH_Lan1              REAL            NULL,
    DiemChu_Lan1            NVARCHAR(2)     NULL,
    TBCMH_CaoNhat           REAL            NULL,
    DiemSo_CaoNhat          REAL            NULL,         -- thang 4
    DiemChu_CaoNhat         NVARCHAR(2)     NULL,         -- 'F' = chưa đạt
    SoLan_ThiHocLai         INT             NOT NULL DEFAULT(0),
    Tu_chon                 BIT             NOT NULL DEFAULT(0),
    Nhom_mon_tu_chon        INT             NULL,
    ID_mon_tuong_duong      INT             NULL,
    Mon_dk_tn               BIT             NOT NULL DEFAULT(0),
    Mon_chuan_dau_ra        BIT             NOT NULL DEFAULT(0),
    Mon_KhongTinh_TBCMH     BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE UNIQUE INDEX UX_MARK_THDiemMon ON dbo.MARK_TongHopDiem_MonHoc_TheoSinhVien (ID_SV, ID_mon, ID_dt) WHERE is_deleted = 0;
CREATE INDEX IX_MARK_THDiemMon_F ON dbo.MARK_TongHopDiem_MonHoc_TheoSinhVien (ID_SV) INCLUDE (ID_mon, DiemChu_CaoNhat, So_tin_chi);

/* ---------- 3.3 Đăng ký học phần, chuyên cần (CVHT-01.07, 06, 08) ---------- */

-- Thiết kế mới: Nam_hoc + Hoc_ky được phi chuẩn hóa vào đây khi đồng bộ (thay cho việc join PLAN_HocKyDangKy_TC).
CREATE TABLE dbo.PLAN_MonTinChi_TC (
    ID_mon_tc               INT             NOT NULL PRIMARY KEY,
    ID_mon                  INT             NOT NULL,
    Ky_dang_ky              INT             NULL,         -- id kỳ đăng ký ở hệ thống nguồn (truy vết)
    Nam_hoc                 NVARCHAR(10)    NOT NULL,
    Hoc_ky                  INT             NOT NULL,
    Ky_hieu_lop_tc          NVARCHAR(50)    NULL,
    So_tin_chi              INT             NULL,
    Ly_thuyet               INT             NULL,         -- số tiết lý thuyết
    Thuc_hanh               INT             NULL,         -- số tiết thực hành (tổng tiết dùng tính % nghỉ)
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_PLAN_MonTinChi_Ky ON dbo.PLAN_MonTinChi_TC (Nam_hoc, Hoc_ky) INCLUDE (ID_mon, So_tin_chi);

CREATE TABLE dbo.PLAN_LopTinChi_TC (
    ID_lop_tc               INT             NOT NULL PRIMARY KEY,
    ID_mon_tc               INT             NOT NULL,
    Ten_lop_hp              NVARCHAR(200)   NULL,
    Ma_nhom                 NVARCHAR(50)    NULL,
    ID_cb                   NVARCHAR(50)    NULL,         -- giảng viên phụ trách
    Tu_ngay                 DATETIME        NULL,
    Den_ngay                DATETIME        NULL,
    Si_so                   INT             NULL,
    Huy_lop                 BIT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_PLAN_LopTinChi_Mon ON dbo.PLAN_LopTinChi_TC (ID_mon_tc);

CREATE TABLE dbo.STU_DanhSachLopTinChi (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_lop_tc               INT             NOT NULL,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    Hoc_lai                 BIT             NOT NULL DEFAULT(0),   -- CVHT-04.07
    Cai_thien               BIT             NOT NULL DEFAULT(0),   -- CVHT-04.08
    Ngoai_CTDT              BIT             NOT NULL DEFAULT(0),
    Huy_dang_ky             BIT             NOT NULL DEFAULT(0),
    Rut_bot_hoc_phan        BIT             NOT NULL DEFAULT(0),
    Duyet                   INT             NULL,
    Ngay_dang_ky            DATETIME        NULL,
    SoTietNghi              INT             NULL,                  -- CVHT-08
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_STU_DSLopTinChi_Sv  ON dbo.STU_DanhSachLopTinChi (ID_sv) INCLUDE (ID_lop_tc, Huy_dang_ky, SoTietNghi);
CREATE INDEX IX_STU_DSLopTinChi_Lop ON dbo.STU_DanhSachLopTinChi (ID_lop_tc);

-- ❓ Quy định số tín chỉ tối thiểu/tối đa mỗi kỳ (CVHT-06.04, 06.05). NULL ở cột phạm vi = áp dụng tất cả.
CREATE TABLE dbo.PLAN_QuyDinhSoTinChi_TC (
    ID                      INT             NOT NULL PRIMARY KEY,
    Nam_hoc                 NVARCHAR(10)    NULL,
    Hoc_ky                  INT             NULL,
    ID_he                   INT             NULL,
    Khoa_hoc                INT             NULL,
    ID_xep_loai_ht          INT             NULL,         -- VD: SV học lực yếu bị giới hạn tối đa thấp hơn
    So_tc_toi_thieu         REAL            NULL,
    So_tc_toi_da            REAL            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

/* ---------- 3.4 Khen thưởng, kỷ luật, chuẩn đầu ra (CVHT-09, 17.06) ---------- */

-- ❓
CREATE TABLE dbo.STU_KhenThuongSinhVien (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    Nam_hoc                 NVARCHAR(10)    NULL,
    Hoc_ky                  INT             NULL,
    So_quyet_dinh           NVARCHAR(100)   NULL,
    Ngay_quyet_dinh         DATE            NULL,
    Cap_khen_thuong         NVARCHAR(100)   NULL,
    Hinh_thuc               NVARCHAR(200)   NULL,
    Noi_dung                NVARCHAR(1000)  NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_STU_KhenThuong_Sv ON dbo.STU_KhenThuongSinhVien (ID_sv);

-- ❓
CREATE TABLE dbo.STU_KyLuatSinhVien (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    Nam_hoc                 NVARCHAR(10)    NULL,
    Hoc_ky                  INT             NULL,
    So_quyet_dinh           NVARCHAR(100)   NULL,
    Ngay_quyet_dinh         DATE            NULL,
    Hinh_thuc_ky_luat       NVARCHAR(200)   NULL,
    Hanh_vi_vi_pham         NVARCHAR(1000)  NULL,
    Hieu_luc_den            DATE            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_STU_KyLuat_Sv ON dbo.STU_KyLuatSinhVien (ID_sv);

-- ❓ Loại chứng chỉ (ngoại ngữ, tin học, GDQP, GDTC...)
CREATE TABLE dbo.dmLoaiChungChiSinhVien (
    ID_loai_chung_chi       INT             NOT NULL PRIMARY KEY,
    Ten_loai                NVARCHAR(200)   NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

-- ❓ Yêu cầu chuẩn đầu ra theo CTĐT/khóa/hệ.
CREATE TABLE dbo.MARK_ChuanDauRa_ChungChi (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_dt                   INT             NULL,
    ID_he                   INT             NULL,
    Khoa_hoc                INT             NULL,
    ID_loai_chung_chi       INT             NOT NULL,
    Muc_yeu_cau             NVARCHAR(100)   NULL,         -- VD: B1, IELTS 5.0
    Diem_toi_thieu          REAL            NULL,
    Bat_buoc                BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);

-- ❓ Chứng chỉ SV đã đạt.
CREATE TABLE dbo.MARK_ChungChiSinhVien (
    ID                      INT             NOT NULL PRIMARY KEY,
    ID_sv                   NVARCHAR(50)    NOT NULL,
    ID_loai_chung_chi       INT             NOT NULL,
    Ten_chung_chi           NVARCHAR(250)   NULL,
    Muc_dat                 NVARCHAR(100)   NULL,
    Diem                    REAL            NULL,
    Ngay_cap                DATE            NULL,
    Dat                     BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36)
);
CREATE INDEX IX_MARK_ChungChiSV_Sv ON dbo.MARK_ChungChiSinhVien (ID_sv, ID_loai_chung_chi);
GO

/* ---------- 3.5 Bảng CVHT_ bổ sung ---------- */

-- Trạng thái nghĩa vụ học phí theo kỳ (CVHT-10). Cố ý KHÔNG lưu số tiền: CVHT chỉ cần biết tình trạng.
-- Job đồng bộ tính từ hệ thống tài chính.
CREATE TABLE dbo.CVHT_NghiaVuTaiChinh (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_ky_hoc               BIGINT          NOT NULL,
    trang_thai              VARCHAR(15)     NOT NULL,     -- CHUA_PHAT_SINH | CON_NO | DUOC_GIA_HAN | HOAN_THANH | MIEN_GIAM
    han_nop                 DATE            NULL,
    ngay_hoan_thanh         DATE            NULL,
    ghi_chu                 NVARCHAR(500)   NULL,         -- VD: số quyết định gia hạn
    ngay_dong_bo            DATETIME        NOT NULL DEFAULT(GETDATE()),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_NVTC_Ky FOREIGN KEY (id_ky_hoc) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_NVTC_TT CHECK (trang_thai IN ('CHUA_PHAT_SINH','CON_NO','DUOC_GIA_HAN','HOAN_THANH','MIEN_GIAM'))
);
CREATE UNIQUE INDEX UX_CVHT_NVTC ON dbo.CVHT_NghiaVuTaiChinh (id_sv, id_ky_hoc) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_NVTC_KyTT ON dbo.CVHT_NghiaVuTaiChinh (id_ky_hoc, trang_thai) INCLUDE (id_sv) WHERE is_deleted = 0;

-- Hoạt động ngoại khóa (CVHT-09.05). Hệ thống nguồn không có dữ liệu đáng tin cậy:
-- SV tự khai + minh chứng (CVHT_TepDinhKem), CVHT xác nhận; có thể nhận thêm từ đồng bộ sau này.
CREATE TABLE dbo.CVHT_HoatDongNgoaiKhoa (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_sv                   NVARCHAR(50)    NOT NULL,
    id_ky_hoc               BIGINT          NULL,
    ten_hoat_dong           NVARCHAR(300)   NOT NULL,
    id_loai_hoat_dong       BIGINT          NULL,         -- CVHT_DanhMuc (LOAI_HOAT_DONG_NGOAI_KHOA)
    don_vi_to_chuc          NVARCHAR(255)   NULL,
    vai_tro                 NVARCHAR(100)   NULL,         -- tham gia, ban tổ chức, đội trưởng...
    tu_ngay                 DATE            NULL,
    den_ngay                DATE            NULL,
    so_gio                  DECIMAL(6,1)    NULL,
    nguon                   VARCHAR(10)     NOT NULL DEFAULT('SV_KHAI'),  -- SV_KHAI | CVHT_NHAP | DONG_BO
    trang_thai_xac_nhan     VARCHAR(15)     NOT NULL DEFAULT('CHO_XAC_NHAN'),
    user_uid_xac_nhan       UNIQUEIDENTIFIER NULL,
    ngay_xac_nhan           DATETIME        NULL,
    ly_do_tu_choi           NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_HDNK_Ky   FOREIGN KEY (id_ky_hoc)         REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_HDNK_Loai FOREIGN KEY (id_loai_hoat_dong) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_HDNK_Nguon CHECK (nguon IN ('SV_KHAI','CVHT_NHAP','DONG_BO')),
    CONSTRAINT CK_CVHT_HDNK_TT    CHECK (trang_thai_xac_nhan IN ('CHO_XAC_NHAN','DA_XAC_NHAN','TU_CHOI')),
    CONSTRAINT CK_CVHT_HDNK_Ngay  CHECK (den_ngay IS NULL OR tu_ngay IS NULL OR den_ngay >= tu_ngay)
);
CREATE INDEX IX_CVHT_HDNK_Sv ON dbo.CVHT_HoatDongNgoaiKhoa (id_sv, tu_ngay DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_HDNK_ChoXacNhan ON dbo.CVHT_HoatDongNgoaiKhoa (trang_thai_xac_nhan) WHERE trang_thai_xac_nhan = 'CHO_XAC_NHAN' AND is_deleted = 0;

-- Nhóm SV do CVHT lưu để dùng lại khi gửi thông báo / giao việc (CVHT-13.03, 14.02).
-- TINH: danh sách cố định. DONG: lưu điều kiện lọc (JSON), danh sách tính lại khi dùng.
CREATE TABLE dbo.CVHT_NhomSinhVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid_chu_so_huu     UNIQUEIDENTIFIER NOT NULL,
    ten                     NVARCHAR(200)   NOT NULL,
    mo_ta                   NVARCHAR(500)   NULL,
    kieu_nhom               VARCHAR(5)      NOT NULL DEFAULT('TINH'),  -- TINH | DONG
    dieu_kien_loc           NVARCHAR(MAX)   NULL,         -- JSON, VD: {"muc_canh_bao":["CAO"],"id_lop":[12]}
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_NhomSV_Kieu CHECK (kieu_nhom IN ('TINH','DONG')),
    CONSTRAINT CK_CVHT_NhomSV_Loc  CHECK (
        (kieu_nhom = 'DONG' AND dieu_kien_loc IS NOT NULL AND ISJSON(dieu_kien_loc) = 1) OR
        (kieu_nhom = 'TINH'))
);
CREATE INDEX IX_CVHT_NhomSV_ChuSoHuu ON dbo.CVHT_NhomSinhVien (user_uid_chu_so_huu) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_NhomSinhVien_ThanhVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_nhom                 BIGINT          NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_NhomSVTV_Nhom FOREIGN KEY (id_nhom) REFERENCES dbo.CVHT_NhomSinhVien(id)
);
CREATE UNIQUE INDEX UX_CVHT_NhomSVTV ON dbo.CVHT_NhomSinhVien_ThanhVien (id_nhom, id_sv) WHERE is_deleted = 0;

-- Thiết bị nhận push notification (CVHT-14.05). Thông báo kênh APP được đẩy kèm push tới các thiết bị đang hoạt động.
CREATE TABLE dbo.CVHT_ThietBiNhanThongBao (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid                UNIQUEIDENTIFIER NOT NULL,
    nen_tang                VARCHAR(10)     NOT NULL,     -- ANDROID | IOS | WEB
    push_token              NVARCHAR(500)   NOT NULL,
    ten_thiet_bi            NVARCHAR(200)   NULL,
    lan_hoat_dong_cuoi      DATETIME        NULL,
    is_active               BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_ThietBi_TaiKhoan FOREIGN KEY (user_uid) REFERENCES dbo.CVHT_TaiKhoan(user_uid),
    CONSTRAINT CK_CVHT_ThietBi_NenTang CHECK (nen_tang IN ('ANDROID','IOS','WEB'))
);
CREATE UNIQUE INDEX UX_CVHT_ThietBi_Token ON dbo.CVHT_ThietBiNhanThongBao (push_token) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_ThietBi_User ON dbo.CVHT_ThietBiNhanThongBao (user_uid) WHERE is_active = 1 AND is_deleted = 0;
GO

/* ---------- 3.6 Sequence sinh mã nghiệp vụ (không dùng MAX()+1) ---------- */
CREATE SEQUENCE dbo.seq_CVHT_PhieuTuVan AS BIGINT START WITH 1 INCREMENT BY 1 NO CACHE;
CREATE SEQUENCE dbo.seq_CVHT_YeuCau     AS BIGINT START WITH 1 INCREMENT BY 1 NO CACHE;
CREATE SEQUENCE dbo.seq_CVHT_Case       AS BIGINT START WITH 1 INCREMENT BY 1 NO CACHE;
GO

/* ---------- 3.7 Dữ liệu khởi tạo bổ sung ---------- */
INSERT INTO dbo.CVHT_DanhMuc (nhom, ma, ten, thu_tu) VALUES
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'TINH_NGUYEN', N'Tình nguyện, công tác xã hội',    1),
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'DOAN_HOI',    N'Đoàn, Hội sinh viên',            2),
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'CLB',         N'Câu lạc bộ',                     3),
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'HOC_THUAT',   N'Cuộc thi, hội thảo học thuật',   4),
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'VAN_THE',     N'Văn nghệ, thể thao',             5),
 ('LOAI_HOAT_DONG_NGOAI_KHOA', 'KHAC',        N'Khác',                           99);

INSERT INTO dbo.CVHT_ChiSo (ma, ten, kieu_gia_tri, don_vi, mo_ta_cach_tinh) VALUES
 ('TC_CON_THIEU_TOT_NGHIEP', N'Số tín chỉ còn thiếu để tốt nghiệp',   'SO',       N'TC', N'PLAN_ChuongTrinhDaoTao.So_hoc_trinh - tín chỉ tích lũy hợp lệ theo CTĐT'),
 ('NGUY_CO_CHAM_TOT_NGHIEP', N'Nguy cơ chậm tốt nghiệp',              'CO_KHONG', NULL,  N'1 nếu TC còn thiếu > (số kỳ còn lại theo So_ky_hoc) x số TC tối đa/kỳ, hoặc còn môn điều kiện TN chưa đạt ở năm cuối'),
 ('CHUA_DAT_CHUAN_DAU_RA',   N'Chưa đạt chuẩn đầu ra bắt buộc',       'CO_KHONG', NULL,  N'1 nếu tồn tại MARK_ChuanDauRa_ChungChi bắt buộc chưa có MARK_ChungChiSinhVien tương ứng đạt');

DECLARE @qc3 BIGINT = (SELECT id FROM dbo.CVHT_QuyChe WHERE ma = 'TT08_2021');
INSERT INTO dbo.CVHT_QuyTacCanhBao
 (ma, ten, loai_canh_bao, id_chi_so, toan_tu, nguong, muc_do, id_quy_che, dk_ky_dau_khoa, dk_nam_thu_tu, dk_nam_thu_den)
SELECT v.ma, v.ten, v.loai, cs.id, v.toan_tu, v.nguong, v.muc_do, v.qc, NULL, v.nam_tu, NULL
FROM (VALUES
 ('TN_NGUY_CO_CHAM', N'Nguy cơ chậm tốt nghiệp',                         'TOT_NGHIEP', 'NGUY_CO_CHAM_TOT_NGHIEP', '=', 1.00,  'CAO',        @qc3, NULL),
 ('TN_CHUA_CDR',     N'Năm cuối chưa đạt chuẩn đầu ra bắt buộc',         'TOT_NGHIEP', 'CHUA_DAT_CHUAN_DAU_RA',   '=', 1.00,  'TRUNG_BINH', @qc3, 4),
 ('RL_DUOI_TB',      N'Điểm rèn luyện học kỳ dưới 50 (xếp loại Yếu/Kém)', 'REN_LUYEN',  'DIEM_REN_LUYEN_KY',       '<', 50.00, 'TRUNG_BINH', NULL, NULL)
) AS v(ma, ten, loai, ma_chi_so, toan_tu, nguong, muc_do, qc, nam_tu)
JOIN dbo.CVHT_ChiSo cs ON cs.ma = v.ma_chi_so;
GO

/* =====================================================================
   PHẦN 4. THAM SỐ HỆ THỐNG + GIAI ĐOẠN 2
   ===================================================================== */

/* ---------- 4.0 Tham số hệ thống (key-value cấu hình được) ---------- */
CREATE TABLE dbo.CVHT_ThamSo (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ma                      VARCHAR(100)    NOT NULL,
    gia_tri                 NVARCHAR(MAX)   NULL,
    kieu_du_lieu            VARCHAR(10)     NOT NULL DEFAULT('CHUOI'),  -- CHUOI | SO | BOOL | JSON
    nhom                    VARCHAR(50)     NULL,         -- CANH_BAO, THONG_BAO, CASE, CHATBOT...
    mo_ta                   NVARCHAR(500)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_ThamSo_Kieu CHECK (kieu_du_lieu IN ('CHUOI','SO','BOOL','JSON')),
    CONSTRAINT CK_CVHT_ThamSo_Json CHECK (kieu_du_lieu <> 'JSON' OR gia_tri IS NULL OR ISJSON(gia_tri) = 1)
);
CREATE UNIQUE INDEX UX_CVHT_ThamSo_Ma ON dbo.CVHT_ThamSo (ma) WHERE is_deleted = 0;
GO

/* =====================================================================
   4A. ĐỀ TÀI: KHÓA LUẬN / ĐỒ ÁN TỐT NGHIỆP & NCKH SINH VIÊN (CVHT-25)
   Một mô hình chung, phân biệt bằng CVHT_DeTai.loai. Dữ liệu chính đồng bộ từ hệ thống
   đào tạo (khóa luận) và quản lý khoa học (NCKH); CVHT chủ yếu xem và ghi nhận hỗ trợ.
   ===================================================================== */

-- Đợt đăng ký đề tài + mốc mẫu (sinh mốc tiến độ cho từng đề tài khi đăng ký).
CREATE TABLE dbo.CVHT_DotDeTai (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai                    VARCHAR(10)     NOT NULL,     -- KHOA_LUAN | DO_AN | NCKH
    ten                     NVARCHAR(300)   NOT NULL,
    id_ky_hoc               BIGINT          NULL,
    nam_hoc                 NVARCHAR(10)    NULL,
    mo_dang_ky_tu           DATETIME        NULL,
    mo_dang_ky_den          DATETIME        NULL,
    dieu_kien_dang_ky       NVARCHAR(MAX)   NULL,         -- JSON: VD {"tc_tich_luy_toi_thieu":110,"gpa_toi_thieu":2.5}
    ma_nguon                NVARCHAR(50)    NULL,         -- id đợt ở hệ thống nguồn
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DotDeTai_Ky FOREIGN KEY (id_ky_hoc) REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT CK_CVHT_DotDeTai_Loai CHECK (loai IN ('KHOA_LUAN','DO_AN','NCKH')),
    CONSTRAINT CK_CVHT_DotDeTai_DK   CHECK (dieu_kien_dang_ky IS NULL OR ISJSON(dieu_kien_dang_ky) = 1)
);

CREATE TABLE dbo.CVHT_DotDeTai_MocMau (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_dot                  BIGINT          NOT NULL,
    loai_moc                VARCHAR(20)     NOT NULL,
    ten_moc                 NVARCHAR(200)   NOT NULL,
    han                     DATETIME        NULL,
    thu_tu                  INT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DotMocMau_Dot FOREIGN KEY (id_dot) REFERENCES dbo.CVHT_DotDeTai(id),
    CONSTRAINT CK_CVHT_DotMocMau_Loai CHECK (loai_moc IN
        ('DE_XUAT','DE_CUONG','THUYET_MINH','BAO_CAO_TIEN_DO','NOP_BAN_THAO','NOP_CHINH_THUC','PHAN_BIEN','BAO_VE','NGHIEM_THU','KHAC'))
);
CREATE INDEX IX_CVHT_DotMocMau_Dot ON dbo.CVHT_DotDeTai_MocMau (id_dot, thu_tu);

CREATE TABLE dbo.CVHT_DeTai (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai                    VARCHAR(10)     NOT NULL,     -- KHOA_LUAN | DO_AN | NCKH
    ma_de_tai               NVARCHAR(50)    NULL,
    ten_de_tai              NVARCHAR(1000)  NOT NULL,
    ten_tieng_anh           NVARCHAR(1000)  NULL,
    id_dot                  BIGINT          NULL,
    id_ky_hoc               BIGINT          NULL,
    id_linh_vuc             BIGINT          NULL,         -- CVHT_DanhMuc (LINH_VUC_NGHIEN_CUU)
    id_cap_de_tai           BIGINT          NULL,         -- CVHT_DanhMuc (CAP_DE_TAI) - NCKH: cấp khoa/trường/bộ
    mo_ta                   NVARCHAR(MAX)   NULL,
    thoi_gian_bat_dau       DATE            NULL,
    thoi_gian_ket_thuc      DATE            NULL,         -- theo kế hoạch
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('DE_XUAT'),
    -- Kinh phí (NCKH, CVHT-25.16): chỉ hiển thị khi có quyền DE_TAI.XEM_KINH_PHI
    id_nguon_kinh_phi       BIGINT          NULL,         -- CVHT_DanhMuc (NGUON_KINH_PHI)
    kinh_phi_de_xuat        DECIMAL(18,0)   NULL,
    kinh_phi_duoc_duyet     DECIMAL(18,0)   NULL,
    kinh_phi_da_thuc_hien   DECIMAL(18,0)   NULL,
    -- Kết quả cuối (CVHT-25.09, 25.17)
    diem_tong_ket           DECIMAL(5,2)    NULL,
    xep_loai                NVARCHAR(50)    NULL,
    ngay_hoan_thanh         DATE            NULL,
    nguon                   VARCHAR(10)     NOT NULL DEFAULT('DONG_BO'),  -- DONG_BO | THU_CONG
    ma_nguon                NVARCHAR(50)    NULL,         -- id ở hệ thống nguồn (MARK_DeTaiSinhVien, QLKH_SV_DeTaiNCKH...)
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DeTai_Dot      FOREIGN KEY (id_dot)            REFERENCES dbo.CVHT_DotDeTai(id),
    CONSTRAINT FK_CVHT_DeTai_Ky       FOREIGN KEY (id_ky_hoc)         REFERENCES dbo.CVHT_KyHoc(id),
    CONSTRAINT FK_CVHT_DeTai_LinhVuc  FOREIGN KEY (id_linh_vuc)       REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT FK_CVHT_DeTai_Cap      FOREIGN KEY (id_cap_de_tai)     REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT FK_CVHT_DeTai_NguonKP  FOREIGN KEY (id_nguon_kinh_phi) REFERENCES dbo.CVHT_DanhMuc(id),
    CONSTRAINT CK_CVHT_DeTai_Loai  CHECK (loai IN ('KHOA_LUAN','DO_AN','NCKH')),
    CONSTRAINT CK_CVHT_DeTai_Nguon CHECK (nguon IN ('DONG_BO','THU_CONG')),
    CONSTRAINT CK_CVHT_DeTai_TT CHECK (trang_thai IN
        ('DE_XUAT','CHO_DUYET','DA_DUYET','TU_CHOI','DANG_THUC_HIEN','TAM_DUNG',
         'CHO_PHAN_BIEN','CHO_BAO_VE','CHO_NGHIEM_THU','HOAN_THANH','KHONG_DAT','HUY')),
    CONSTRAINT CK_CVHT_DeTai_Ngay CHECK (thoi_gian_ket_thuc IS NULL OR thoi_gian_bat_dau IS NULL OR thoi_gian_ket_thuc >= thoi_gian_bat_dau)
);
CREATE INDEX IX_CVHT_DeTai_LoaiTT ON dbo.CVHT_DeTai (loai, trang_thai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_DeTai_Dot    ON dbo.CVHT_DeTai (id_dot) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_DeTai_MaNguon ON dbo.CVHT_DeTai (loai, ma_nguon) WHERE ma_nguon IS NOT NULL AND is_deleted = 0;

-- SV tham gia: khóa luận thường 1 SV, NCKH có chủ nhiệm + thành viên (CVHT-25.13).
CREATE TABLE dbo.CVHT_DeTai_SinhVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    id_sv                   NVARCHAR(50)    NOT NULL,
    vai_tro                 VARCHAR(15)     NOT NULL DEFAULT('THUC_HIEN'),  -- THUC_HIEN | CHU_NHIEM | THANH_VIEN
    tu_ngay                 DATE            NULL,
    den_ngay                DATE            NULL,         -- rời nhóm
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTSV_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTSV_VaiTro CHECK (vai_tro IN ('THUC_HIEN','CHU_NHIEM','THANH_VIEN'))
);
CREATE UNIQUE INDEX UX_CVHT_DTSV ON dbo.CVHT_DeTai_SinhVien (id_de_tai, id_sv) WHERE is_deleted = 0;
CREATE UNIQUE INDEX UX_CVHT_DTSV_ChuNhiem ON dbo.CVHT_DeTai_SinhVien (id_de_tai) WHERE vai_tro = 'CHU_NHIEM' AND is_deleted = 0;
CREATE INDEX IX_CVHT_DTSV_Sv ON dbo.CVHT_DeTai_SinhVien (id_sv) WHERE is_deleted = 0;

-- Giảng viên hướng dẫn / phản biện (CVHT-25.04, 25.14). Hỗ trợ cả người ngoài trường.
CREATE TABLE dbo.CVHT_DeTai_GiangVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    vai_tro                 VARCHAR(15)     NOT NULL,     -- HUONG_DAN_CHINH | HUONG_DAN_PHU | PHAN_BIEN
    user_uid                UNIQUEIDENTIFIER NULL,        -- cán bộ trong trường (có tài khoản)
    Id_cb                   NVARCHAR(50)    NULL,         -- mã cán bộ (khi chưa có tài khoản)
    ho_ten                  NVARCHAR(255)   NOT NULL,     -- snapshot / người ngoài trường
    hoc_ham_hoc_vi          NVARCHAR(100)   NULL,
    don_vi                  NVARCHAR(255)   NULL,
    email                   NVARCHAR(255)   NULL,
    so_dien_thoai           NVARCHAR(20)    NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTGV_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTGV_VaiTro CHECK (vai_tro IN ('HUONG_DAN_CHINH','HUONG_DAN_PHU','PHAN_BIEN'))
);
CREATE INDEX IX_CVHT_DTGV_DeTai ON dbo.CVHT_DeTai_GiangVien (id_de_tai) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_DTGV_User  ON dbo.CVHT_DeTai_GiangVien (user_uid) WHERE user_uid IS NOT NULL AND is_deleted = 0;

-- Mốc tiến độ thực tế (CVHT-25.05, 25.06, 25.15). Đề cương = mốc loại DE_CUONG.
CREATE TABLE dbo.CVHT_DeTai_MocTienDo (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    id_moc_mau              BIGINT          NULL,
    loai_moc                VARCHAR(20)     NOT NULL,
    ten_moc                 NVARCHAR(200)   NOT NULL,
    han                     DATETIME        NULL,
    ngay_nop                DATETIME        NULL,
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('CHUA_NOP'),  -- CHUA_NOP | DA_NOP | CAN_SUA | DA_DUYET | KHONG_DAT | MIEN
    nhan_xet                NVARCHAR(MAX)   NULL,
    thu_tu                  INT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTMoc_DeTai  FOREIGN KEY (id_de_tai)  REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT FK_CVHT_DTMoc_MocMau FOREIGN KEY (id_moc_mau) REFERENCES dbo.CVHT_DotDeTai_MocMau(id),
    CONSTRAINT CK_CVHT_DTMoc_Loai CHECK (loai_moc IN
        ('DE_XUAT','DE_CUONG','THUYET_MINH','BAO_CAO_TIEN_DO','NOP_BAN_THAO','NOP_CHINH_THUC','PHAN_BIEN','BAO_VE','NGHIEM_THU','KHAC')),
    CONSTRAINT CK_CVHT_DTMoc_TT CHECK (trang_thai IN ('CHUA_NOP','DA_NOP','CAN_SUA','DA_DUYET','KHONG_DAT','MIEN'))
);
CREATE INDEX IX_CVHT_DTMoc_DeTai ON dbo.CVHT_DeTai_MocTienDo (id_de_tai, thu_tu) WHERE is_deleted = 0;
-- Quét mốc quá hạn cho cảnh báo chậm tiến độ (CVHT-25.08, 25.20).
CREATE INDEX IX_CVHT_DTMoc_QuaHan ON dbo.CVHT_DeTai_MocTienDo (han) INCLUDE (id_de_tai)
    WHERE trang_thai IN ('CHUA_NOP','CAN_SUA') AND is_deleted = 0;

-- Hội đồng xét duyệt / phản biện / bảo vệ / nghiệm thu (CVHT-25.07, 25.17).
CREATE TABLE dbo.CVHT_DeTai_HoiDong (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    loai_hoi_dong           VARCHAR(15)     NOT NULL,     -- XET_DUYET | PHAN_BIEN | BAO_VE | NGHIEM_THU
    ten_hoi_dong            NVARCHAR(300)   NULL,
    so_quyet_dinh           NVARCHAR(100)   NULL,
    thoi_gian               DATETIME        NULL,
    dia_diem                NVARCHAR(255)   NULL,
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('DU_KIEN'),  -- DU_KIEN | DA_HOP | HOAN | HUY
    diem                    DECIMAL(5,2)    NULL,
    ket_luan                VARCHAR(10)     NULL,         -- DAT | KHONG_DAT | CAN_SUA
    nhan_xet                NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTHD_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTHD_Loai CHECK (loai_hoi_dong IN ('XET_DUYET','PHAN_BIEN','BAO_VE','NGHIEM_THU')),
    CONSTRAINT CK_CVHT_DTHD_TT   CHECK (trang_thai IN ('DU_KIEN','DA_HOP','HOAN','HUY')),
    CONSTRAINT CK_CVHT_DTHD_KL   CHECK (ket_luan IS NULL OR ket_luan IN ('DAT','KHONG_DAT','CAN_SUA'))
);
CREATE INDEX IX_CVHT_DTHD_DeTai ON dbo.CVHT_DeTai_HoiDong (id_de_tai, thoi_gian) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_DeTai_HoiDong_ThanhVien (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_hoi_dong             BIGINT          NOT NULL,
    user_uid                UNIQUEIDENTIFIER NULL,
    ho_ten                  NVARCHAR(255)   NOT NULL,
    vai_tro                 VARCHAR(15)     NOT NULL,     -- CHU_TICH | THU_KY | PHAN_BIEN | UY_VIEN
    don_vi                  NVARCHAR(255)   NULL,
    diem                    DECIMAL(5,2)    NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTHDTV_HoiDong FOREIGN KEY (id_hoi_dong) REFERENCES dbo.CVHT_DeTai_HoiDong(id),
    CONSTRAINT CK_CVHT_DTHDTV_VaiTro CHECK (vai_tro IN ('CHU_TICH','THU_KY','PHAN_BIEN','UY_VIEN'))
);
CREATE INDEX IX_CVHT_DTHDTV_HoiDong ON dbo.CVHT_DeTai_HoiDong_ThanhVien (id_hoi_dong) WHERE is_deleted = 0;

-- Sản phẩm / công bố (CVHT-25.18) và giải thưởng (CVHT-25.19). File minh chứng ở CVHT_TepDinhKem.
CREATE TABLE dbo.CVHT_DeTai_SanPham (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    loai                    VARCHAR(15)     NOT NULL,     -- BAI_BAO | BAO_CAO_HOI_THAO | SAN_PHAM | SANG_KIEN | PHAN_MEM | KHAC
    ten                     NVARCHAR(1000)  NOT NULL,
    noi_cong_bo             NVARCHAR(500)   NULL,         -- tạp chí / hội thảo
    chi_so                  NVARCHAR(100)   NULL,         -- ISSN/ISBN/DOI/xếp hạng
    ngay_cong_bo            DATE            NULL,
    duong_dan               NVARCHAR(1000)  NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTSP_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTSP_Loai CHECK (loai IN ('BAI_BAO','BAO_CAO_HOI_THAO','SAN_PHAM','SANG_KIEN','PHAN_MEM','KHAC'))
);
CREATE INDEX IX_CVHT_DTSP_DeTai ON dbo.CVHT_DeTai_SanPham (id_de_tai) WHERE is_deleted = 0;

CREATE TABLE dbo.CVHT_DeTai_GiaiThuong (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    ten_giai_thuong         NVARCHAR(500)   NOT NULL,     -- VD: Giải Nhì Sinh viên NCKH cấp Bộ
    cuoc_thi                NVARCHAR(500)   NULL,
    cap                     VARCHAR(10)     NULL,         -- KHOA | TRUONG | BO | QUOC_GIA | QUOC_TE
    don_vi_trao             NVARCHAR(255)   NULL,
    ngay_trao               DATE            NULL,
    so_quyet_dinh           NVARCHAR(100)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTGT_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTGT_Cap CHECK (cap IS NULL OR cap IN ('KHOA','TRUONG','BO','QUOC_GIA','QUOC_TE'))
);
CREATE INDEX IX_CVHT_DTGT_DeTai ON dbo.CVHT_DeTai_GiaiThuong (id_de_tai) WHERE is_deleted = 0;

-- Lịch sử: đăng ký, xét điều kiện, duyệt, đổi tên đề tài, đổi GVHD, đổi trạng thái (CVHT-25.03, 25.12).
CREATE TABLE dbo.CVHT_DeTai_LichSu (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    hanh_dong               VARCHAR(20)     NOT NULL,
    trang_thai_cu           VARCHAR(15)     NULL,
    trang_thai_moi          VARCHAR(15)     NULL,
    du_lieu_cu              NVARCHAR(MAX)   NULL,         -- JSON
    du_lieu_moi             NVARCHAR(MAX)   NULL,         -- JSON
    ghi_chu                 NVARCHAR(1000)  NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTLS_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT CK_CVHT_DTLS_HanhDong CHECK (hanh_dong IN
        ('DANG_KY','XET_DIEU_KIEN','DUYET','TU_CHOI','DOI_TEN','DOI_GIANG_VIEN','DOI_THANH_VIEN','DOI_TRANG_THAI','GIA_HAN','KHAC'))
);
CREATE INDEX IX_CVHT_DTLS_DeTai ON dbo.CVHT_DeTai_LichSu (id_de_tai, created_time);

-- Vấn đề phát sinh do CVHT ghi nhận (CVHT-25.21). Nghiêm trọng thì nâng thành CVHT_Case (nguon_loai = 'DE_TAI').
-- Trao đổi/hỗ trợ (25.22) ghi vào CVHT_HoatDong (loai HO_TRO_DE_TAI, doi_tuong_loai = 'DE_TAI').
CREATE TABLE dbo.CVHT_DeTai_VanDe (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_de_tai               BIGINT          NOT NULL,
    id_sv                   NVARCHAR(50)    NULL,         -- vấn đề của riêng một thành viên (nếu có)
    tieu_de                 NVARCHAR(300)   NOT NULL,
    noi_dung                NVARCHAR(MAX)   NULL,
    muc_do                  VARCHAR(15)     NOT NULL DEFAULT('TRUNG_BINH'),
    trang_thai              VARCHAR(15)     NOT NULL DEFAULT('MO'),  -- MO | DANG_HO_TRO | DA_GIAI_QUYET | DA_CHUYEN_CASE
    id_case                 BIGINT          NULL,
    huong_giai_quyet        NVARCHAR(MAX)   NULL,
    ngay_dong               DATETIME        NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_DTVD_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id),
    CONSTRAINT FK_CVHT_DTVD_Case  FOREIGN KEY (id_case)   REFERENCES dbo.CVHT_Case(id),
    CONSTRAINT CK_CVHT_DTVD_MucDo CHECK (muc_do IN ('THAP','TRUNG_BINH','CAO','NGHIEM_TRONG')),
    CONSTRAINT CK_CVHT_DTVD_TT    CHECK (trang_thai IN ('MO','DANG_HO_TRO','DA_GIAI_QUYET','DA_CHUYEN_CASE')),
    CONSTRAINT CK_CVHT_DTVD_Case  CHECK (trang_thai <> 'DA_CHUYEN_CASE' OR id_case IS NOT NULL)
);
CREATE INDEX IX_CVHT_DTVD_DeTai ON dbo.CVHT_DeTai_VanDe (id_de_tai, trang_thai) WHERE is_deleted = 0;

-- Nối cảnh báo với đề tài (cột đã có ở CVHT_CanhBao).
ALTER TABLE dbo.CVHT_CanhBao
    ADD CONSTRAINT FK_CVHT_CanhBao_DeTai FOREIGN KEY (id_de_tai) REFERENCES dbo.CVHT_DeTai(id);
CREATE INDEX IX_CVHT_CanhBao_DeTai ON dbo.CVHT_CanhBao (id_de_tai) WHERE id_de_tai IS NOT NULL AND is_deleted = 0;
GO

/* =====================================================================
   4B. CHATBOT HỖ TRỢ CVHT / SV (CVHT-26)
   Kiến trúc: RAG. Embedding lưu ở vector store ngoài (pgvector / Qdrant / Azure AI Search...),
   SQL lưu metadata, đoạn văn bản, hội thoại, trích dẫn, đánh giá.
   Phân quyền dữ liệu (26.15): truy xuất tri thức lọc theo doi_tuong_su_dung; dữ liệu SV
   (tóm tắt hồ sơ, giải thích cảnh báo) BẮT BUỘC đi qua fn_CVHT_PhamViSinhVien + RBAC như API thường.
   ===================================================================== */

-- Nguồn tri thức (26.14): tài liệu trong kho, FAQ, hoặc nội dung nhập tay.
CREATE TABLE dbo.CVHT_TriThuc_Nguon (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    loai_nguon              VARCHAR(10)     NOT NULL,     -- TAI_LIEU | FAQ | THU_CONG
    id_tai_lieu             BIGINT          NULL,
    id_cau_hoi_thuong_gap   BIGINT          NULL,         -- FK thêm sau khi tạo bảng FAQ
    tieu_de                 NVARCHAR(500)   NOT NULL,
    noi_dung_thu_cong       NVARCHAR(MAX)   NULL,
    phien_ban               INT             NOT NULL DEFAULT(1),
    doi_tuong_su_dung       VARCHAR(10)     NOT NULL DEFAULT('TAT_CA'),  -- TAT_CA | CAN_BO | SINH_VIEN | PHU_HUYNH
    hieu_luc_tu             DATE            NULL,
    hieu_luc_den            DATE            NULL,
    is_active               BIT             NOT NULL DEFAULT(1),
    trang_thai_index        VARCHAR(10)     NOT NULL DEFAULT('CHO_XU_LY'),  -- CHO_XU_LY | DANG_XU_LY | DA_INDEX | LOI
    mo_hinh_embedding       VARCHAR(100)    NULL,
    lan_index_cuoi          DATETIME        NULL,
    loi_index               NVARCHAR(MAX)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_TTN_TaiLieu FOREIGN KEY (id_tai_lieu) REFERENCES dbo.CVHT_TaiLieu(id),
    CONSTRAINT CK_CVHT_TTN_Loai     CHECK (loai_nguon IN ('TAI_LIEU','FAQ','THU_CONG')),
    CONSTRAINT CK_CVHT_TTN_ThamChieu CHECK (
        (loai_nguon = 'TAI_LIEU' AND id_tai_lieu IS NOT NULL) OR
        (loai_nguon = 'FAQ'      AND id_cau_hoi_thuong_gap IS NOT NULL) OR
        (loai_nguon = 'THU_CONG' AND noi_dung_thu_cong IS NOT NULL)),
    CONSTRAINT CK_CVHT_TTN_DoiTuong CHECK (doi_tuong_su_dung IN ('TAT_CA','CAN_BO','SINH_VIEN','PHU_HUYNH')),
    CONSTRAINT CK_CVHT_TTN_Index    CHECK (trang_thai_index IN ('CHO_XU_LY','DANG_XU_LY','DA_INDEX','LOI'))
);
CREATE INDEX IX_CVHT_TTN_Index ON dbo.CVHT_TriThuc_Nguon (trang_thai_index) WHERE is_deleted = 0;

-- Đoạn văn bản đã cắt (chunk). vector_id = khóa của vector tương ứng ở vector store.
CREATE TABLE dbo.CVHT_TriThuc_Doan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_nguon                BIGINT          NOT NULL,
    phien_ban_nguon         INT             NOT NULL,
    thu_tu                  INT             NOT NULL,
    noi_dung                NVARCHAR(MAX)   NOT NULL,
    vi_tri                  NVARCHAR(200)   NULL,         -- VD: "Điều 11, khoản 2" / "trang 5" - dùng để trích dẫn
    so_token                INT             NULL,
    noi_dung_hash           CHAR(64)        NULL,         -- tránh embed lại đoạn không đổi
    vector_id               NVARCHAR(100)   NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_TTD_Nguon FOREIGN KEY (id_nguon) REFERENCES dbo.CVHT_TriThuc_Nguon(id)
);
CREATE INDEX IX_CVHT_TTD_Nguon ON dbo.CVHT_TriThuc_Doan (id_nguon, phien_ban_nguon, thu_tu) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_TTD_Vector ON dbo.CVHT_TriThuc_Doan (vector_id) WHERE vector_id IS NOT NULL;

-- Câu hỏi thường gặp (26.06): vừa gợi ý trên UI, vừa là một nguồn tri thức.
CREATE TABLE dbo.CVHT_CauHoiThuongGap (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    cau_hoi                 NVARCHAR(1000)  NOT NULL,
    cau_tra_loi             NVARCHAR(MAX)   NULL,
    doi_tuong               VARCHAR(10)     NOT NULL DEFAULT('TAT_CA'),  -- TAT_CA | CAN_BO | SINH_VIEN | PHU_HUYNH
    ngu_canh                VARCHAR(50)     NULL,         -- màn hình/chủ đề để gợi ý theo ngữ cảnh: DANG_KY_HP, CANH_BAO...
    thu_tu                  INT             NOT NULL DEFAULT(0),
    so_lan_duoc_hoi         INT             NOT NULL DEFAULT(0),
    is_active               BIT             NOT NULL DEFAULT(1),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT CK_CVHT_FAQ_DoiTuong CHECK (doi_tuong IN ('TAT_CA','CAN_BO','SINH_VIEN','PHU_HUYNH'))
);
CREATE INDEX IX_CVHT_FAQ_NguCanh ON dbo.CVHT_CauHoiThuongGap (doi_tuong, ngu_canh, thu_tu) WHERE is_active = 1 AND is_deleted = 0;

ALTER TABLE dbo.CVHT_TriThuc_Nguon
    ADD CONSTRAINT FK_CVHT_TTN_FAQ FOREIGN KEY (id_cau_hoi_thuong_gap) REFERENCES dbo.CVHT_CauHoiThuongGap(id);
GO

-- Phiên hội thoại (26.12). han_luu_tru tính theo tham số CHATBOT_SO_NGAY_LUU_TRU; job dọn dẹp xóa hết hạn.
CREATE TABLE dbo.CVHT_Chat_HoiThoai (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    user_uid                UNIQUEIDENTIFIER NOT NULL,
    loai_tai_khoan          VARCHAR(10)     NOT NULL,     -- snapshot vai trò lúc chat: CAN_BO | SINH_VIEN | PHU_HUYNH
    id_sv_ngu_canh          NVARCHAR(50)    NULL,         -- CVHT hỏi về một SV cụ thể (tóm tắt hồ sơ, giải thích cảnh báo)
    tieu_de                 NVARCHAR(300)   NULL,
    trang_thai              VARCHAR(10)     NOT NULL DEFAULT('MO'),  -- MO | DONG | DA_CHUYEN
    id_yeu_cau              BIGINT          NULL,         -- chuyển sang CVHT/đơn vị (26.11) = tạo CVHT_YeuCau
    han_luu_tru             DATE            NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_ChatHT_TaiKhoan FOREIGN KEY (user_uid)   REFERENCES dbo.CVHT_TaiKhoan(user_uid),
    CONSTRAINT FK_CVHT_ChatHT_YeuCau   FOREIGN KEY (id_yeu_cau) REFERENCES dbo.CVHT_YeuCau(id),
    CONSTRAINT CK_CVHT_ChatHT_Loai CHECK (loai_tai_khoan IN ('CAN_BO','SINH_VIEN','PHU_HUYNH')),
    CONSTRAINT CK_CVHT_ChatHT_TT   CHECK (trang_thai IN ('MO','DONG','DA_CHUYEN')),
    CONSTRAINT CK_CVHT_ChatHT_Chuyen CHECK (trang_thai <> 'DA_CHUYEN' OR id_yeu_cau IS NOT NULL)
);
CREATE INDEX IX_CVHT_ChatHT_User ON dbo.CVHT_Chat_HoiThoai (user_uid, created_time DESC) WHERE is_deleted = 0;
CREATE INDEX IX_CVHT_ChatHT_HetHan ON dbo.CVHT_Chat_HoiThoai (han_luu_tru) WHERE han_luu_tru IS NOT NULL AND is_deleted = 0;

-- Tin nhắn. du_lieu_truy_xuat ghi lại dữ liệu SV mà trợ lý đã đọc (truy vết quyền - 26.15).
CREATE TABLE dbo.CVHT_Chat_TinNhan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_hoi_thoai            BIGINT          NOT NULL,
    vai_tro                 VARCHAR(10)     NOT NULL,     -- NGUOI_DUNG | TRO_LY | HE_THONG
    noi_dung                NVARCHAR(MAX)   NOT NULL,
    tac_vu                  VARCHAR(20)     NULL,         -- HOI_DAP | TOM_TAT_HO_SO | GIAI_THICH_CANH_BAO | GOI_Y_XU_LY | SOAN_NOI_DUNG | CHUYEN_YEU_CAU
    id_canh_bao             BIGINT          NULL,         -- giải thích cảnh báo nào (26.08)
    du_lieu_truy_xuat       NVARCHAR(MAX)   NULL,         -- JSON: [{"loai":"MARK_TongHopKy","id_sv":"..."}]
    is_tu_choi              BIT             NOT NULL DEFAULT(0),  -- trợ lý từ chối do không đủ quyền / ngoài phạm vi
    mo_hinh                 VARCHAR(100)    NULL,
    so_token_vao            INT             NULL,
    so_token_ra             INT             NULL,
    do_tre_ms               INT             NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_ChatTN_HoiThoai FOREIGN KEY (id_hoi_thoai) REFERENCES dbo.CVHT_Chat_HoiThoai(id),
    CONSTRAINT FK_CVHT_ChatTN_CanhBao  FOREIGN KEY (id_canh_bao)  REFERENCES dbo.CVHT_CanhBao(id),
    CONSTRAINT CK_CVHT_ChatTN_VaiTro CHECK (vai_tro IN ('NGUOI_DUNG','TRO_LY','HE_THONG')),
    CONSTRAINT CK_CVHT_ChatTN_TacVu  CHECK (tac_vu IS NULL OR tac_vu IN
        ('HOI_DAP','TOM_TAT_HO_SO','GIAI_THICH_CANH_BAO','GOI_Y_XU_LY','SOAN_NOI_DUNG','CHUYEN_YEU_CAU')),
    CONSTRAINT CK_CVHT_ChatTN_Json CHECK (du_lieu_truy_xuat IS NULL OR ISJSON(du_lieu_truy_xuat) = 1)
);
CREATE INDEX IX_CVHT_ChatTN_HoiThoai ON dbo.CVHT_Chat_TinNhan (id_hoi_thoai, created_time) WHERE is_deleted = 0;

-- Trích dẫn nguồn của câu trả lời (26.05).
CREATE TABLE dbo.CVHT_Chat_TrichDan (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tin_nhan             BIGINT          NOT NULL,
    id_doan                 BIGINT          NOT NULL,
    id_nguon                BIGINT          NOT NULL,     -- phi chuẩn hóa để hiển thị nhanh
    diem_lien_quan          DECIMAL(6,4)    NULL,
    thu_tu                  INT             NOT NULL DEFAULT(0),
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_ChatTD_TinNhan FOREIGN KEY (id_tin_nhan) REFERENCES dbo.CVHT_Chat_TinNhan(id),
    CONSTRAINT FK_CVHT_ChatTD_Doan    FOREIGN KEY (id_doan)     REFERENCES dbo.CVHT_TriThuc_Doan(id),
    CONSTRAINT FK_CVHT_ChatTD_Nguon   FOREIGN KEY (id_nguon)    REFERENCES dbo.CVHT_TriThuc_Nguon(id)
);
CREATE INDEX IX_CVHT_ChatTD_TinNhan ON dbo.CVHT_Chat_TrichDan (id_tin_nhan, thu_tu);
CREATE INDEX IX_CVHT_ChatTD_Nguon   ON dbo.CVHT_Chat_TrichDan (id_nguon);  -- tài liệu nào được trích nhiều

-- Đánh giá câu trả lời (26.13).
CREATE TABLE dbo.CVHT_Chat_DanhGia (
    id                      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tin_nhan             BIGINT          NOT NULL,
    user_uid                UNIQUEIDENTIFIER NOT NULL,
    huu_ich                 BIT             NOT NULL,
    id_ly_do                BIGINT          NULL,         -- CVHT_DanhMuc (LY_DO_DANH_GIA_CHATBOT)
    nhan_xet                NVARCHAR(2000)  NULL,
    is_deleted              BIT             DEFAULT(0),
    created_time            DATETIME        DEFAULT(GETDATE()),
    created_user_id         NVARCHAR(36),
    last_modified_times     DATETIME        DEFAULT(GETDATE()),
    last_modified_user_id   NVARCHAR(36),
    CONSTRAINT FK_CVHT_ChatDG_TinNhan FOREIGN KEY (id_tin_nhan) REFERENCES dbo.CVHT_Chat_TinNhan(id),
    CONSTRAINT FK_CVHT_ChatDG_LyDo    FOREIGN KEY (id_ly_do)    REFERENCES dbo.CVHT_DanhMuc(id)
);
CREATE UNIQUE INDEX UX_CVHT_ChatDG ON dbo.CVHT_Chat_DanhGia (id_tin_nhan, user_uid) WHERE is_deleted = 0;
GO

/* ---------- 4C. Dữ liệu khởi tạo Giai đoạn 2 + tham số ---------- */
INSERT INTO dbo.CVHT_ThamSo (ma, gia_tri, kieu_du_lieu, nhom, mo_ta) VALUES
 ('CANH_BAO_LICH_CHAY',            N'0 2 * * *', 'CHUOI', 'CANH_BAO', N'Cron chạy rule engine cảnh báo (mặc định 2h sáng hằng ngày)'),
 ('CASE_HAN_XU_LY_MAC_DINH_NGAY',  N'7',         'SO',    'CASE',     N'Hạn xử lý mặc định khi tạo Case (ngày)'),
 ('NHIEM_VU_NHAC_TRUOC_GIO',       N'24',        'SO',    'NHIEM_VU', N'Nhắc việc mặc định trước hạn (giờ)'),
 ('LICH_HEN_HUY_TRUOC_GIO',        N'12',        'SO',    'LICH_HEN', N'SV chỉ được hủy lịch hẹn trước giờ hẹn tối thiểu (giờ)'),
 ('THONG_BAO_SO_LAN_THU_TOI_DA',   N'3',         'SO',    'THONG_BAO',N'Số lần thử gửi lại email/SMS'),
 ('CHATBOT_BAT',                   N'false',     'BOOL',  'CHATBOT',  N'Bật/tắt chatbot'),
 ('CHATBOT_SO_NGAY_LUU_TRU',       N'365',       'SO',    'CHATBOT',  N'Thời hạn lưu lịch sử hội thoại (ngày)'),
 ('CHATBOT_MO_HINH',               N'',          'CHUOI', 'CHATBOT',  N'Mô hình ngôn ngữ sử dụng'),
 ('CHATBOT_SO_DOAN_TRUY_XUAT',     N'6',         'SO',    'CHATBOT',  N'Số đoạn tri thức lấy ra cho mỗi câu hỏi'),
 ('DE_TAI_CANH_BAO_TRUOC_HAN_NGAY',N'7',         'SO',    'DE_TAI',   N'Cảnh báo sớm trước hạn mốc đề tài (ngày)');

INSERT INTO dbo.CVHT_DanhMuc (nhom, ma, ten, thu_tu) VALUES
 ('LINH_VUC_NGHIEN_CUU',    'KINH_TE',     N'Kinh tế',                        1),
 ('LINH_VUC_NGHIEN_CUU',    'TAI_CHINH',   N'Tài chính - Ngân hàng',          2),
 ('LINH_VUC_NGHIEN_CUU',    'KE_TOAN',     N'Kế toán - Kiểm toán',            3),
 ('LINH_VUC_NGHIEN_CUU',    'QUAN_TRI',    N'Quản trị kinh doanh',            4),
 ('LINH_VUC_NGHIEN_CUU',    'CONG_NGHE',   N'Công nghệ thông tin',            5),
 ('LINH_VUC_NGHIEN_CUU',    'KHAC',        N'Khác',                           99),
 ('CAP_DE_TAI',             'KHOA',        N'Cấp khoa',                       1),
 ('CAP_DE_TAI',             'TRUONG',      N'Cấp trường',                     2),
 ('CAP_DE_TAI',             'BO',          N'Cấp bộ',                         3),
 ('NGUON_KINH_PHI',         'TRUONG',      N'Ngân sách nhà trường',           1),
 ('NGUON_KINH_PHI',         'TAI_TRO',     N'Tài trợ',                        2),
 ('NGUON_KINH_PHI',         'TU_TUC',      N'Tự túc',                         3),
 ('LY_DO_DANH_GIA_CHATBOT', 'SAI_THONG_TIN',  N'Thông tin chưa chính xác',    1),
 ('LY_DO_DANH_GIA_CHATBOT', 'KHONG_DU_Y',     N'Chưa trả lời đúng ý',          2),
 ('LY_DO_DANH_GIA_CHATBOT', 'NGUON_CU',       N'Dẫn nguồn đã hết hiệu lực',    3),
 ('LY_DO_DANH_GIA_CHATBOT', 'KHAC',           N'Khác',                         99);

INSERT INTO dbo.CVHT_Quyen (ma, ten, nhom_chuc_nang) VALUES
 ('DE_TAI.XEM',                 N'Xem khóa luận/đồ án, NCKH sinh viên',          'CVHT-25'),
 ('DE_TAI.XEM_KINH_PHI',        N'Xem kinh phí đề tài NCKH',                     'CVHT-25'),
 ('DE_TAI.GHI_NHAN_HO_TRO',     N'Ghi nhận vấn đề, trao đổi hỗ trợ đề tài',       'CVHT-25'),
 ('DE_TAI.XUAT_BAO_CAO',        N'Xuất báo cáo khóa luận, NCKH',                 'CVHT-25'),
 ('CHATBOT.SU_DUNG',            N'Sử dụng chatbot hỏi đáp',                      'CVHT-26'),
 ('CHATBOT.TOM_TAT_HO_SO',      N'Dùng chatbot tóm tắt hồ sơ, giải thích cảnh báo SV', 'CVHT-26'),
 ('CHATBOT.QUAN_LY_TRI_THUC',   N'Quản lý kho tri thức chatbot',                 'CVHT-26'),
 ('THAM_SO.QUAN_LY',            N'Quản lý tham số hệ thống',                     'CVHT-24');

INSERT INTO dbo.CVHT_ChiSo (ma, ten, kieu_gia_tri, don_vi, mo_ta_cach_tinh) VALUES
 ('KL_SO_MOC_QUA_HAN',   N'Số mốc khóa luận/đồ án quá hạn chưa hoàn thành', 'SO', N'mốc', N'Đếm CVHT_DeTai_MocTienDo (đề tài loai KHOA_LUAN/DO_AN) có han < hiện tại và trang_thai IN (CHUA_NOP, CAN_SUA)'),
 ('NCKH_SO_MOC_QUA_HAN', N'Số mốc đề tài NCKH quá hạn chưa hoàn thành',     'SO', N'mốc', N'Như trên, loai NCKH');

INSERT INTO dbo.CVHT_QuyTacCanhBao (ma, ten, loai_canh_bao, id_chi_so, toan_tu, nguong, muc_do)
SELECT v.ma, v.ten, 'DE_TAI', cs.id, '>', 0, v.muc_do
FROM (VALUES
 ('DT_KL_CHAM_MOC',   N'Khóa luận/đồ án chậm mốc tiến độ', 'KL_SO_MOC_QUA_HAN',   'CAO'),
 ('DT_NCKH_CHAM_MOC', N'Đề tài NCKH chậm mốc tiến độ',     'NCKH_SO_MOC_QUA_HAN', 'TRUNG_BINH')
) AS v(ma, ten, ma_chi_so, muc_do)
JOIN dbo.CVHT_ChiSo cs ON cs.ma = v.ma_chi_so;
GO
