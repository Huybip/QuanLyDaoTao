DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Dữ liệu giả chỉ có hai học kỳ nên hạ yêu cầu ngành xuống 24 tín chỉ, thời gian chuẩn 1 năm (2 học kỳ) để có người đủ điều kiện.
-- Chuẩn đầu ra: khoảng 85% đạt ngoại ngữ, 90% đạt tin học. Công nhận lớp CNTT K17 bằng chính thủ tục của hệ thống (người thực hiện: demo_pdt01).
DECLARE @pdt INT = (SELECT id FROM dbo.TaiKhoan WHERE ten_dang_nhap = N'demo_pdt01' AND created_user_id = @dau);
UPDATE dbo.Nganh SET tin_chi_toi_thieu = 24, so_nam_chuan = 1 WHERE created_user_id = @dau;

INSERT dbo.ChuanDauRa (sinh_vien_id, ngoai_ngu, tin_hoc, ghi_chu, last_modified_user_id)
SELECT s.tai_khoan_id, CASE WHEN (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|nn', '|', s.tai_khoan_id))) & 2147483647) % 100 < 85 THEN 1 ELSE 0 END, CASE WHEN (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|th', '|', s.tai_khoan_id))) & 2147483647) % 100 < 90 THEN 1 ELSE 0 END, N'Dữ liệu giả', @dau
FROM dbo.SinhVien s WHERE s.created_user_id = @dau;

DECLARE @ds NVARCHAR(MAX) = (SELECT STRING_AGG(CAST(x.sinh_vien_id AS NVARCHAR(10)), ',') FROM dbo.fn_xet_tot_nghiep() x
  JOIN dbo.SinhVien sv ON sv.tai_khoan_id = x.sinh_vien_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
  WHERE x.du_dieu_kien = 1 AND l.ma = N'CNTT17A' AND l.created_user_id = @dau);
DECLARE @ngay DATE = CAST(GETDATE() AS DATE);
IF @ds IS NOT NULL EXEC dbo.TotNghiep_cong_nhan @ds, N'QĐ-DEMO-01', @ngay, @pdt;
