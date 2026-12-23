DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Đơn giá theo ngành (giá mẫu), hạn đóng, vài khoản miễn giảm; học phí lập bằng chính thủ tục của hệ thống (người thực hiện: demo_tc01)
DECLARE @tc INT = (SELECT id FROM dbo.TaiKhoan WHERE ten_dang_nhap = N'demo_tc01' AND created_user_id = @dau);

INSERT dbo.DonGiaTinChi (nganh_id, khoa_hoc, don_gia, created_user_id)
SELECT g.id, NULL, v.gia, @dau FROM (VALUES (N'7480201', 620000.00), (N'7480103', 620000.00), (N'7480104', 600000.00), (N'7340301', 520000.00),
  (N'7340101', 520000.00), (N'7340201', 540000.00), (N'7220201', 560000.00), (N'7220209', 580000.00)) v(ma, gia)
JOIN dbo.Nganh g ON g.ma = v.ma AND g.created_user_id = @dau;

INSERT dbo.HanDongHocPhi (hoc_ky, han_dong, created_user_id) VALUES
  ('2025-2026.2', '2026-03-15', @dau), ('2026-2027.1', DATEADD(DAY, 45, CAST(GETDATE() AS DATE)), @dau);

INSERT dbo.MienGiam (sinh_vien_id, hoc_ky, phan_tram, ly_do, created_user_id)
SELECT x.tai_khoan_id, NULL, CASE WHEN x.r % 2 = 0 THEN 50 ELSE 100 END, CASE WHEN x.r % 2 = 0 THEN N'Diện chính sách (dữ liệu giả)' ELSE N'Học bổng toàn phần (dữ liệu giả)' END, @dau
FROM (SELECT s.tai_khoan_id, ROW_NUMBER() OVER (ORDER BY (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|mg', '|', s.tai_khoan_id))) & 2147483647)) AS r FROM dbo.SinhVien s WHERE s.created_user_id = @dau) x WHERE x.r <= 6;

UPDATE dbo.MienGiam SET loai = 'NHA_NUOC' WHERE created_user_id = @dau AND phan_tram = 50;

EXEC dbo.HocPhi_lap '2025-2026.2', NULL, @tc;
EXEC dbo.HocPhi_lap '2026-2027.1', NULL, @tc;

-- Học kỳ đã qua: khoảng 70% đóng đủ, 20% đóng một nửa, 10% chưa đóng (quá hạn). Học kỳ hiện tại chưa ai đóng.
INSERT dbo.ThanhToan (phieu_id, so_tien, hinh_thuc, ma_giao_dich, thoi_gian, nguoi_ghi)
SELECT f.id, CASE WHEN f.h % 10 < 7 THEN f.phai_dong ELSE ROUND(f.phai_dong / 2, 0) END, CASE WHEN f.id % 2 = 0 THEN 'TIEN_MAT' ELSE 'CHUYEN_KHOAN' END,
  CASE WHEN f.id % 2 = 0 THEN NULL ELSE CONCAT(N'DEMO', f.id) END, DATEADD(DAY, f.h % 20, CAST('2026-02-20' AS DATETIME)), @tc
FROM (SELECT p.id, p.phai_dong, (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|tt', '|', p.id))) & 2147483647) AS h FROM dbo.PhieuHocPhi p WHERE p.hoc_ky = '2025-2026.2'
      AND p.sinh_vien_id IN (SELECT id FROM dbo.TaiKhoan WHERE created_user_id = @dau)) f
WHERE f.phai_dong > 0 AND f.h % 10 < 9;

-- Một sinh viên nợ quá hạn được miễn trừ tạm thời để thử luồng ngoại lệ (các sinh viên nợ quá hạn còn lại bị chặn đăng ký và tải bảng điểm)
INSERT dbo.MienTruCongNo (sinh_vien_id, den_ngay, ly_do, created_user_id)
SELECT TOP (1) v.sinh_vien_id, DATEADD(DAY, 30, CAST(GETDATE() AS DATE)), N'Xin gia hạn đóng học phí (dữ liệu giả)', @dau
FROM dbo.v_hoc_phi v WHERE v.hoc_ky = '2025-2026.2' AND v.con_no > 0 AND v.sinh_vien_id IN (SELECT id FROM dbo.TaiKhoan WHERE created_user_id = @dau) ORDER BY v.sinh_vien_id;
