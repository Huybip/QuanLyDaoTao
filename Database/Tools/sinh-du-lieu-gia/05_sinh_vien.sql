DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

DECLARE @mk NVARCHAR(200) = N'AQAAAAIAAYagAAAAEA252UbIwEtpshZQZQOy+xgz8rVxUsIWfhsKX3gYU+iVnnuVCWJNXUZ6BNaDieG3Fw=='; -- băm của mật khẩu dev: Essoft@Demo2026

SELECT TOP (20) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n INTO #so FROM sys.all_objects;
SELECT * INTO #ho FROM (VALUES (1,N'Nguyễn'),(2,N'Trần'),(3,N'Lê'),(4,N'Phạm'),(5,N'Hoàng'),(6,N'Huỳnh'),(7,N'Phan'),(8,N'Vũ'),(9,N'Võ'),(10,N'Đặng'),(11,N'Bùi'),(12,N'Đỗ')) v(i, ten);
SELECT * INTO #dem FROM (VALUES (1,N'Minh'),(2,N'Quốc'),(3,N'Ngọc'),(4,N'Thanh'),(5,N'Hữu'),(6,N'Thu'),(7,N'Gia'),(8,N'Anh')) v(i, ten);
SELECT * INTO #ten FROM (VALUES (1,N'An'),(2,N'Bình'),(3,N'Châu'),(4,N'Dũng'),(5,N'Giang'),(6,N'Hà'),(7,N'Hiếu'),(8,N'Khánh'),(9,N'Linh'),(10,N'Long'),(11,N'Nam'),(12,N'Phúc'),(13,N'Quân'),(14,N'Trang'),(15,N'Uyên'),(16,N'Vy')) v(i, ten);

-- 6 ngành cho mỗi khóa K17-K20; mỗi lớp có 20 sinh viên và một cố vấn học tập
SELECT ROW_NUMBER() OVER (ORDER BY k.khoa_hoc, n.stt) AS stt,
  CONCAT(n.ma, k.khoa_hoc, N'A') AS ma, CONCAT(n.ten, N' K', k.khoa_hoc, N'A') AS ten,
  n.nganh, k.khoa_hoc, n.cv
INTO #lop
FROM (VALUES
  (1, N'CNTT', N'Công nghệ thông tin', N'7480201', N'demo_cv01'), (2, N'KTPM', N'Kỹ thuật phần mềm', N'7480103', N'demo_cv01'),
  (3, N'KT', N'Kế toán', N'7340301', N'demo_cv02'), (4, N'QTKD', N'Quản trị kinh doanh', N'7340101', N'demo_cv02'),
  (5, N'NNA', N'Ngôn ngữ Anh', N'7220201', N'demo_cv03'), (6, N'NNN', N'Ngôn ngữ Nhật', N'7220209', N'demo_cv03')
) n(stt, ma, ten, nganh, cv)
CROSS JOIN (VALUES (17), (18), (19), (20)) k(khoa_hoc);

INSERT dbo.LopHanhChinh (ma, ten, nganh_id, khoa_hoc, co_van_id, created_user_id)
SELECT l.ma, l.ten, g.id, l.khoa_hoc, c.id, @dau
FROM #lop l JOIN dbo.Nganh g ON g.ma = l.nganh AND g.created_user_id = @dau JOIN dbo.TaiKhoan c ON c.ten_dang_nhap = l.cv;

SELECT l.ma AS lop_ma,
  CONCAT(RIGHT(CONCAT(N'0', l.khoa_hoc + 6), 2), RIGHT(CONCAT(N'00000', 1000 + ROW_NUMBER() OVER (PARTITION BY l.khoa_hoc ORDER BY l.stt, s.n)), 5)) AS ma_sv,
  CONCAT(h.ten, N' ', d.ten, N' ', t.ten) AS ho_ten
INTO #sv FROM #lop l CROSS JOIN #so s
JOIN #ho h ON h.i = (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|ho', l.stt, '|', s.n))) & 2147483647) % 12 + 1
JOIN #dem d ON d.i = (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|dem', l.stt, '|', s.n))) & 2147483647) % 8 + 1
JOIN #ten t ON t.i = (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|ten', l.stt, '|', s.n))) & 2147483647) % 16 + 1;

INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten, created_user_id, email)
SELECT CONCAT(N'demo_', LOWER(ma_sv)), @mk, ho_ten, @dau, CONCAT(N'demo_', LOWER(ma_sv), N'@demo.essoft.test') FROM #sv;

INSERT dbo.TaiKhoan_VaiTro (tai_khoan_id, vai_tro) SELECT t.id, 'SINH_VIEN' FROM #sv v JOIN dbo.TaiKhoan t ON t.ten_dang_nhap = CONCAT(N'demo_', LOWER(v.ma_sv));

INSERT dbo.SinhVien (tai_khoan_id, ma_sv, lop_hanh_chinh_id, trang_thai, created_user_id)
SELECT t.id, v.ma_sv, l.id, 'DANG_HOC', @dau
FROM #sv v JOIN dbo.TaiKhoan t ON t.ten_dang_nhap = CONCAT(N'demo_', LOWER(v.ma_sv)) JOIN dbo.LopHanhChinh l ON l.ma = v.lop_ma AND l.created_user_id = @dau;
DROP TABLE #sv, #lop, #ten, #dem, #ho, #so;
