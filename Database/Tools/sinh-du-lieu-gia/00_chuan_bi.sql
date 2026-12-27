DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Xóa dữ liệu giả cũ (chỉ dòng có created_user_id = @dau), theo thứ tự ngược phụ thuộc
IF '$xoa_truoc$' = '1'
BEGIN
  DECLARE @tk TABLE (id INT PRIMARY KEY);
  INSERT @tk SELECT id FROM dbo.TaiKhoan WHERE created_user_id = @dau;

  DELETE FROM dbo.ChuongTrinhHocPhan WHERE nganh_id IN (SELECT id FROM dbo.Nganh WHERE created_user_id = @dau) OR hoc_phan_id IN (SELECT id FROM dbo.HocPhan WHERE created_user_id = @dau);
  DELETE FROM dbo.NhomTuChon WHERE nganh_id IN (SELECT id FROM dbo.Nganh WHERE created_user_id = @dau);
  DELETE FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id IN (SELECT id FROM dbo.HocPhan WHERE created_user_id = @dau) OR tien_quyet_id IN (SELECT id FROM dbo.HocPhan WHERE created_user_id = @dau);
  DELETE FROM dbo.TotNghiep WHERE sinh_vien_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.ChuanDauRa WHERE sinh_vien_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.MienTruCongNo WHERE created_user_id = @dau OR sinh_vien_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.ThongBao WHERE nguoi_nhan_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.GiaoDichOnline WHERE phieu_id IN (SELECT id FROM dbo.PhieuHocPhi WHERE sinh_vien_id IN (SELECT id FROM @tk));
  DELETE FROM dbo.ThanhToan WHERE phieu_id IN (SELECT id FROM dbo.PhieuHocPhi WHERE sinh_vien_id IN (SELECT id FROM @tk));
  DELETE FROM dbo.PhieuHocPhi WHERE sinh_vien_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.MienGiam WHERE created_user_id = @dau OR sinh_vien_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.DonGiaTinChi WHERE created_user_id = @dau;
  DELETE FROM dbo.HanDongHocPhi WHERE created_user_id = @dau;
  DELETE FROM dbo.ThiSinh WHERE phong_thi_id IN (SELECT p.id FROM dbo.PhongThi p JOIN dbo.LichThi t ON t.id = p.lich_thi_id WHERE t.lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau))
    OR dang_ky_id IN (SELECT id FROM dbo.DangKyHocPhan WHERE sinh_vien_id IN (SELECT id FROM @tk) OR lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau));
  DELETE FROM dbo.PhongThi WHERE lich_thi_id IN (SELECT id FROM dbo.LichThi WHERE lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau));
  DELETE FROM dbo.LichThi WHERE lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau);
  DELETE FROM dbo.DiemSinhVien WHERE dang_ky_id IN (SELECT id FROM dbo.DangKyHocPhan
    WHERE sinh_vien_id IN (SELECT id FROM @tk) OR lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau));
  DELETE FROM dbo.DangKyHocPhan WHERE sinh_vien_id IN (SELECT id FROM @tk) OR lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau);
  DELETE FROM dbo.LichHoc WHERE lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau);
  DELETE FROM dbo.SinhVien WHERE created_user_id = @dau;
  DELETE FROM dbo.LopHanhChinh WHERE created_user_id = @dau;
  DELETE FROM dbo.LopHocPhan WHERE created_user_id = @dau;
  DELETE FROM dbo.DotDangKy WHERE created_user_id = @dau;
  DELETE FROM dbo.PhongHoc WHERE created_user_id = @dau;
  DELETE FROM dbo.HocPhan WHERE created_user_id = @dau;
  DELETE FROM dbo.Nganh WHERE created_user_id = @dau;
  DELETE FROM dbo.sys_nhat_ky WHERE nguoi_thuc_hien IN (SELECT id FROM @tk);
  DELETE FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id IN (SELECT id FROM @tk);
  DELETE FROM dbo.TaiKhoan WHERE created_user_id = @dau;
  DELETE FROM dbo.BoMon WHERE created_user_id = @dau;
  DELETE FROM dbo.Khoa WHERE created_user_id = @dau;

  -- Đặt lại IDENTITY về giá trị lớn nhất còn lại
  DECLARE @ten SYSNAME, @sql NVARCHAR(400);
  DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT v FROM (VALUES (N'Khoa'),(N'BoMon'),(N'Nganh'),(N'HocPhan'),(N'PhongHoc'),(N'DotDangKy'),(N'LopHocPhan'),
    (N'LichHoc'),(N'DangKyHocPhan'),(N'DiemSinhVien'),(N'LopHanhChinh'),(N'SinhVien'),(N'TaiKhoan'),(N'LichThi'),(N'PhongThi'),(N'ThiSinh'),(N'DonGiaTinChi'),(N'MienGiam'),(N'PhieuHocPhi'),(N'ThanhToan'),(N'GiaoDichOnline'),(N'ThongBao'),(N'MienTruCongNo')) x(v);
  OPEN c; FETCH NEXT FROM c INTO @ten;
  WHILE @@FETCH_STATUS = 0
  BEGIN
    -- Bảng chưa từng có dòng nào thì bỏ qua (RESEED sẽ làm dòng đầu có id = 0)
    SET @sql = N'IF EXISTS (SELECT 1 FROM sys.identity_columns WHERE object_id = OBJECT_ID(N''dbo.' + @ten + N''') AND last_value IS NOT NULL) BEGIN DECLARE @m INT = ISNULL((SELECT MAX(id) FROM dbo.' + QUOTENAME(@ten) + N'), 0); DBCC CHECKIDENT (N''dbo.' + @ten + N''', RESEED, @m) WITH NO_INFOMSGS; END';
    EXEC (@sql);
    FETCH NEXT FROM c INTO @ten;
  END
  CLOSE c; DEALLOCATE c;
END

-- Đã có dữ liệu giả mà không xóa trước thì dừng
IF '$xoa_truoc$' <> '1' AND EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE created_user_id = @dau)
  THROW 50001, N'Đã có dữ liệu giả. Dùng --xoa-truoc để xóa rồi sinh lại.', 1;

-- Không trộn dữ liệu giả với dữ liệu thật ở các bảng nghiệp vụ (tài khoản admin thật được bỏ qua)
IF EXISTS (SELECT 1 FROM dbo.Khoa WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.BoMon WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.Nganh WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.HocPhan WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.PhongHoc WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.DotDangKy WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.LopHocPhan WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.LopHanhChinh WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.SinhVien WHERE ISNULL(created_user_id, N'') <> @dau)
  OR EXISTS (SELECT 1 FROM dbo.LichThi WHERE ISNULL(created_user_id, N'') <> @dau)
  THROW 50002, N'Database đã có dữ liệu thật ở các bảng nghiệp vụ. Hãy dùng database trống (chỉ có tài khoản admin).', 1;
