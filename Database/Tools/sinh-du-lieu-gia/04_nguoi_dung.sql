DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

DECLARE @mk NVARCHAR(200) = N'AQAAAAIAAYagAAAAEA252UbIwEtpshZQZQOy+xgz8rVxUsIWfhsKX3gYU+iVnnuVCWJNXUZ6BNaDieG3Fw=='; -- băm của mật khẩu dev: Essoft@Demo2026

SELECT * INTO #nd FROM (VALUES
  (N'demo_pdt01', N'Lê Thị Hồng Nhung', 'PHONG_DAO_TAO', NULL, NULL), (N'demo_tc01', N'Phạm Văn Long', 'PHONG_TAI_CHINH', NULL, NULL),
  (N'demo_kt01', N'Đỗ Thị Thu Hà', 'KHAO_THI', NULL, NULL),
  (N'demo_khoa_cntt', N'Nguyễn Quang Hải', 'KHOA', N'CNTT', NULL), (N'demo_khoa_kt', N'Trần Thị Bích Ngọc', 'KHOA', N'KT', NULL), (N'demo_khoa_nn', N'Vũ Minh Tuấn', 'KHOA', N'NN', NULL),
  (N'demo_bm_cnpm', N'Hoàng Đức Anh', 'BO_MON', NULL, N'CNPM'), (N'demo_bm_ketoan', N'Bùi Thanh Tâm', 'BO_MON', NULL, N'KETOAN'), (N'demo_bm_tienganh', N'Đặng Thu Phương', 'BO_MON', NULL, N'TIENGANH'),
  (N'demo_gv01', N'Nguyễn Văn Hùng', 'GIANG_VIEN', NULL, N'CNPM'), (N'demo_gv02', N'Trần Thị Mai', 'GIANG_VIEN', NULL, N'HTTT'),
  (N'demo_gv03', N'Lê Quang Minh', 'GIANG_VIEN', NULL, N'KHMT'), (N'demo_gv04', N'Phạm Thu Hà', 'GIANG_VIEN', NULL, N'KETOAN'),
  (N'demo_gv05', N'Hoàng Đức Thịnh', 'GIANG_VIEN', NULL, N'QTKD'), (N'demo_gv06', N'Vũ Thị Lan', 'GIANG_VIEN', NULL, N'TCNH'),
  (N'demo_gv07', N'Đặng Quốc Bảo', 'GIANG_VIEN', NULL, N'TIENGANH'), (N'demo_gv08', N'Ngô Minh Khoa', 'GIANG_VIEN', NULL, N'TIENGNHAT'),
  (N'demo_gv09', N'Đỗ Thị Hương', 'GIANG_VIEN', NULL, N'CNPM'), (N'demo_gv10', N'Bùi Văn Dũng', 'GIANG_VIEN', NULL, N'KHMT'),
  (N'demo_cv01', N'Phan Thị Thanh Vân', 'CO_VAN_HOC_TAP', N'CNTT', NULL), (N'demo_cv02', N'Võ Hoàng Nam', 'CO_VAN_HOC_TAP', N'KT', NULL),
  (N'demo_cv03', N'Huỳnh Ngọc Linh', 'CO_VAN_HOC_TAP', N'NN', NULL)
) v(ten_dang_nhap, ho_ten, vai_tro, khoa, bm);

-- Email giả dùng tên miền .test (không tồn tại) nên không thể gửi nhầm tới người thật
INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten, khoa_id, bo_mon_id, created_user_id, email)
SELECT n.ten_dang_nhap, @mk, n.ho_ten, COALESCE(k.id, b.khoa_id), b.id, @dau, CONCAT(n.ten_dang_nhap, N'@demo.essoft.test')
FROM #nd n LEFT JOIN dbo.Khoa k ON k.ma = n.khoa AND k.created_user_id = @dau LEFT JOIN dbo.BoMon b ON b.ma = n.bm AND b.created_user_id = @dau;

INSERT dbo.TaiKhoan_VaiTro (tai_khoan_id, vai_tro) SELECT t.id, n.vai_tro FROM #nd n JOIN dbo.TaiKhoan t ON t.ten_dang_nhap = n.ten_dang_nhap;
DROP TABLE #nd;
