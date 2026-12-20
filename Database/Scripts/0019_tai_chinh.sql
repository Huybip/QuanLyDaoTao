-- Học phí = tổng tín chỉ đã đăng ký trong học kỳ x đơn giá một tín chỉ, trừ miễn giảm. Đơn giá chọn theo (ngành, khóa) cụ thể nhất.
-- Dòng đơn giá mặc định (không ngành, không khóa) bên dưới chỉ là giá mẫu 500.000 đ/tín chỉ: sửa theo biểu phí của trường.
CREATE TABLE dbo.DonGiaTinChi (id INT IDENTITY(1,1) PRIMARY KEY, nganh_id INT NULL REFERENCES dbo.Nganh(id), khoa_hoc INT NULL CHECK (khoa_hoc BETWEEN 1 AND 99),
  don_gia DECIMAL(18,2) NOT NULL CHECK (don_gia > 0),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
INSERT dbo.DonGiaTinChi (nganh_id, khoa_hoc, don_gia) VALUES (NULL, NULL, 500000);
-- Miễn giảm theo phần trăm cho một sinh viên; hoc_ky để trống nghĩa là mọi học kỳ. Nhiều khoản cộng lại, tối đa 100%.
CREATE TABLE dbo.MienGiam (id INT IDENTITY(1,1) PRIMARY KEY, sinh_vien_id INT NOT NULL REFERENCES dbo.TaiKhoan(id), hoc_ky VARCHAR(20) NULL,
  phan_tram DECIMAL(5,2) NOT NULL CHECK (phan_tram > 0 AND phan_tram <= 100), ly_do NVARCHAR(200) NOT NULL,
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.HanDongHocPhi (hoc_ky VARCHAR(20) PRIMARY KEY, han_dong DATE NOT NULL, created_user_id NVARCHAR(36));
-- Phiếu học phí là ảnh chụp số liệu tại lúc lập; lập lại chỉ cập nhật phiếu chưa có thanh toán
CREATE TABLE dbo.PhieuHocPhi (id INT IDENTITY(1,1) PRIMARY KEY, sinh_vien_id INT NOT NULL REFERENCES dbo.TaiKhoan(id), hoc_ky VARCHAR(20) NOT NULL,
  tong_tin_chi INT NOT NULL, don_gia DECIMAL(18,2) NOT NULL, mien_giam DECIMAL(5,2) NOT NULL, phai_dong DECIMAL(18,2) NOT NULL CHECK (phai_dong >= 0), han_dong DATE NULL,
  created_time DATETIME DEFAULT GETDATE(), UNIQUE (sinh_vien_id, hoc_ky));
-- Thanh toán ghi tay (tiền mặt, chuyển khoản). Chưa nối cổng thanh toán; ma_giao_dich không được trùng để tránh ghi hai lần.
CREATE TABLE dbo.ThanhToan (id INT IDENTITY(1,1) PRIMARY KEY, phieu_id INT NOT NULL REFERENCES dbo.PhieuHocPhi(id), so_tien DECIMAL(18,2) NOT NULL CHECK (so_tien > 0),
  hinh_thuc VARCHAR(20) NOT NULL CHECK (hinh_thuc IN ('TIEN_MAT','CHUYEN_KHOAN')), ma_giao_dich NVARCHAR(50) NULL, thoi_gian DATETIME NOT NULL DEFAULT GETDATE(), nguoi_ghi INT NULL);
CREATE UNIQUE INDEX UX_ThanhToan_ma ON dbo.ThanhToan (ma_giao_dich) WHERE ma_giao_dich IS NOT NULL;
INSERT dbo.sys_chuc_nang VALUES ('TAI_CHINH_SUA', N'Tài chính: lập học phí, ghi thanh toán, đơn giá, miễn giảm', 34, 0, 0);
INSERT dbo.sys_quyen VALUES ('PHONG_TAI_CHINH', 'TAI_CHINH_SUA'), ('QUAN_TRI', 'TAI_CHINH_SUA');
GO
CREATE VIEW dbo.v_hoc_phi AS
SELECT f.id, f.sinh_vien_id, f.hoc_ky, f.tong_tin_chi, f.don_gia, f.mien_giam, f.phai_dong, ISNULL(p.da_dong, 0) AS da_dong, f.phai_dong - ISNULL(p.da_dong, 0) AS con_no, f.han_dong,
  CASE WHEN f.phai_dong - ISNULL(p.da_dong, 0) <= 0 THEN 'DA_DONG' WHEN f.han_dong < CAST(GETDATE() AS DATE) THEN 'QUA_HAN'
       WHEN ISNULL(p.da_dong, 0) > 0 THEN 'DONG_MOT_PHAN' ELSE 'CHUA_DONG' END AS trang_thai
FROM dbo.PhieuHocPhi f OUTER APPLY (SELECT SUM(so_tien) AS da_dong FROM dbo.ThanhToan WHERE phieu_id = f.id) p;
GO
CREATE PROCEDURE dbo.HocPhi_cua_toi @tk INT AS
  SELECT v.id, v.hoc_ky, v.tong_tin_chi, v.don_gia, v.mien_giam, v.phai_dong, v.da_dong, v.con_no, v.han_dong, v.trang_thai
  FROM dbo.v_hoc_phi v WHERE v.sinh_vien_id = @tk ORDER BY v.hoc_ky DESC;
GO
CREATE PROCEDURE dbo.HocPhi_hoc_ky AS
  SELECT hoc_ky FROM (SELECT hoc_ky FROM dbo.DotDangKy WHERE is_deleted = 0 UNION SELECT hoc_ky FROM dbo.PhieuHocPhi) x ORDER BY hoc_ky DESC;
GO
CREATE PROCEDURE dbo.HocPhi_select_all @hoc_ky VARCHAR(20), @search_key NVARCHAR(100) AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.PhieuHocPhi));
  SELECT TOP (500) v.id, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, l.ma AS ma_lop, v.hoc_ky, v.tong_tin_chi, v.don_gia, v.mien_giam, v.phai_dong, v.da_dong, v.con_no, v.han_dong, v.trang_thai
  FROM dbo.v_hoc_phi v JOIN dbo.TaiKhoan u ON u.id = v.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id LEFT JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
  WHERE v.hoc_ky = @hk AND (@search_key = N'' OR CHARINDEX(@search_key, COALESCE(sv.ma_sv, u.ten_dang_nhap)) > 0 OR CHARINDEX(@search_key, u.ho_ten) > 0)
  ORDER BY CASE v.trang_thai WHEN 'QUA_HAN' THEN 0 WHEN 'CHUA_DONG' THEN 1 WHEN 'DONG_MOT_PHAN' THEN 2 ELSE 3 END, COALESCE(sv.ma_sv, u.ten_dang_nhap);
GO
-- Lập học phí cho mọi sinh viên có đăng ký trong học kỳ. Phiếu đã có thanh toán thì giữ nguyên (so_bo_qua);
-- sinh viên không tìm được đơn giá thì bỏ qua (so_thieu_don_gia). Phiếu chưa thanh toán của sinh viên đã hủy hết lớp bị xóa.
CREATE PROCEDURE dbo.HocPhi_lap @hoc_ky VARCHAR(20), @han_dong DATE, @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @moi INT, @cap INT, @bo INT, @thieu INT, @han DATE;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'HocPhi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; SELECT -1 AS so_moi, 0 AS so_cap_nhat, 0 AS so_bo_qua, 0 AS so_thieu_don_gia; RETURN; END
  IF @han_dong IS NOT NULL
  BEGIN
    UPDATE dbo.HanDongHocPhi SET han_dong = @han_dong WHERE hoc_ky = @hoc_ky;
    IF @@ROWCOUNT = 0 INSERT dbo.HanDongHocPhi (hoc_ky, han_dong) VALUES (@hoc_ky, @han_dong);
  END
  SELECT @han = han_dong FROM dbo.HanDongHocPhi WHERE hoc_ky = @hoc_ky;
  SELECT k.sinh_vien_id AS sv, SUM(h.so_tin_chi) AS tc INTO #t
  FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.hoc_ky = @hoc_ky AND l.is_deleted = 0 JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE k.huy_time IS NULL GROUP BY k.sinh_vien_id;
  SELECT t.sv, t.tc, p.don_gia, ISNULL(m.pt, 0) AS mg INTO #tinh
  FROM #t t LEFT JOIN dbo.SinhVien s ON s.tai_khoan_id = t.sv LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s.lop_hanh_chinh_id
  OUTER APPLY (SELECT TOP (1) g.don_gia FROM dbo.DonGiaTinChi g
               WHERE g.is_deleted = 0 AND (g.nganh_id IS NULL OR g.nganh_id = lh.nganh_id) AND (g.khoa_hoc IS NULL OR g.khoa_hoc = lh.khoa_hoc)
               ORDER BY CASE WHEN g.nganh_id IS NOT NULL THEN 2 ELSE 0 END + CASE WHEN g.khoa_hoc IS NOT NULL THEN 1 ELSE 0 END DESC) p
  OUTER APPLY (SELECT CASE WHEN SUM(phan_tram) > 100 THEN 100 ELSE SUM(phan_tram) END AS pt FROM dbo.MienGiam
               WHERE sinh_vien_id = t.sv AND is_deleted = 0 AND (hoc_ky IS NULL OR hoc_ky = @hoc_ky)) m;
  UPDATE f SET tong_tin_chi = x.tc, don_gia = x.don_gia, mien_giam = x.mg, phai_dong = ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), han_dong = @han
  FROM dbo.PhieuHocPhi f JOIN #tinh x ON x.sv = f.sinh_vien_id
  WHERE f.hoc_ky = @hoc_ky AND x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SET @cap = @@ROWCOUNT;
  INSERT dbo.PhieuHocPhi (sinh_vien_id, hoc_ky, tong_tin_chi, don_gia, mien_giam, phai_dong, han_dong)
  SELECT x.sv, @hoc_ky, x.tc, x.don_gia, x.mg, ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), @han FROM #tinh x
  WHERE x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.PhieuHocPhi WHERE sinh_vien_id = x.sv AND hoc_ky = @hoc_ky);
  SET @moi = @@ROWCOUNT;
  DELETE f FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND NOT EXISTS (SELECT 1 FROM #t WHERE sv = f.sinh_vien_id) AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @bo = COUNT(*) FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @thieu = COUNT(*) FROM #tinh WHERE don_gia IS NULL;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LAP_HOC_PHI', 0, CONCAT(@hoc_ky, N': mới ', @moi, N', cập nhật ', @cap));
  COMMIT;
  SELECT @moi AS so_moi, @cap AS so_cap_nhat, @bo AS so_bo_qua, @thieu AS so_thieu_don_gia;
GO
-- id thanh toán; -1 trùng mã giao dịch, -2 không có phiếu, -3 vượt số còn nợ, -4 dữ liệu không hợp lệ
CREATE PROCEDURE dbo.HocPhi_thanh_toan @phieu INT, @so_tien DECIMAL(18,2), @hinh_thuc VARCHAR(20), @ma_gd NVARCHAR(50), @tk INT AS
  SET XACT_ABORT ON;
  IF @so_tien <= 0 OR @hinh_thuc NOT IN ('TIEN_MAT','CHUYEN_KHOAN') RETURN -4;
  DECLARE @phai DECIMAL(18,2), @da DECIMAL(18,2), @id INT;
  BEGIN TRY
    BEGIN TRAN;
    SELECT @phai = phai_dong FROM dbo.PhieuHocPhi WITH (UPDLOCK, HOLDLOCK) WHERE id = @phieu;
    IF @phai IS NULL BEGIN ROLLBACK; RETURN -2; END
    SELECT @da = ISNULL(SUM(so_tien), 0) FROM dbo.ThanhToan WHERE phieu_id = @phieu;
    IF @so_tien > @phai - @da BEGIN ROLLBACK; RETURN -3; END
    INSERT dbo.ThanhToan (phieu_id, so_tien, hinh_thuc, ma_giao_dich, nguoi_ghi) VALUES (@phieu, @so_tien, @hinh_thuc, NULLIF(LTRIM(RTRIM(@ma_gd)), N''), @tk);
    SET @id = SCOPE_IDENTITY();
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'GHI_THANH_TOAN', @phieu, CONCAT(CAST(@so_tien AS BIGINT), N' ', @hinh_thuc));
    COMMIT;
    RETURN @id;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (2601, 2627) RETURN -1;
    THROW;
  END CATCH
GO
CREATE PROCEDURE dbo.DonGia_select_all AS
  SELECT g.id, g.nganh_id, n.ten AS ten_nganh, g.khoa_hoc, g.don_gia FROM dbo.DonGiaTinChi g LEFT JOIN dbo.Nganh n ON n.id = g.nganh_id
  WHERE g.is_deleted = 0 ORDER BY CASE WHEN g.nganh_id IS NULL THEN 0 ELSE 1 END, n.ten, g.khoa_hoc;
GO
-- id; -1 đã có đơn giá cho cùng ngành và khóa, -2 không hợp lệ
CREATE PROCEDURE dbo.DonGia_luu @id INT, @nganh INT, @khoa_hoc INT, @don_gia DECIMAL(18,2), @tk INT AS
  SET XACT_ABORT ON;
  IF @don_gia <= 0 OR (@khoa_hoc IS NOT NULL AND @khoa_hoc NOT BETWEEN 1 AND 99) OR (@nganh IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0)) RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.DonGiaTinChi WITH (UPDLOCK, HOLDLOCK) WHERE id <> @id AND is_deleted = 0 AND ISNULL(nganh_id, 0) = ISNULL(@nganh, 0) AND ISNULL(khoa_hoc, 0) = ISNULL(@khoa_hoc, 0))
  BEGIN ROLLBACK; RETURN -1; END
  IF @id = 0 BEGIN INSERT dbo.DonGiaTinChi (nganh_id, khoa_hoc, don_gia, created_user_id) VALUES (@nganh, @khoa_hoc, @don_gia, @tk); SET @id = SCOPE_IDENTITY(); END
  ELSE BEGIN
    UPDATE dbo.DonGiaTinChi SET nganh_id = @nganh, khoa_hoc = @khoa_hoc, don_gia = @don_gia, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id AND is_deleted = 0;
    IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_DON_GIA', @id, CAST(@don_gia AS NVARCHAR(30)));
  COMMIT;
  RETURN @id;
GO
CREATE PROCEDURE dbo.MienGiam_select_all AS
  SELECT TOP (200) m.id, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, m.hoc_ky, m.phan_tram, m.ly_do
  FROM dbo.MienGiam m JOIN dbo.TaiKhoan u ON u.id = m.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id WHERE m.is_deleted = 0 ORDER BY m.id DESC;
GO
-- id; -2 không có sinh viên với mã này
CREATE PROCEDURE dbo.MienGiam_luu @ma_sv NVARCHAR(20), @hoc_ky VARCHAR(20), @phan_tram DECIMAL(5,2), @ly_do NVARCHAR(200), @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @sv INT = (SELECT tai_khoan_id FROM dbo.SinhVien WHERE ma_sv = @ma_sv), @id INT;
  IF @sv IS NULL OR @phan_tram <= 0 OR @phan_tram > 100 RETURN -2;
  BEGIN TRAN;
  INSERT dbo.MienGiam (sinh_vien_id, hoc_ky, phan_tram, ly_do, created_user_id) VALUES (@sv, @hoc_ky, @phan_tram, @ly_do, @tk);
  SET @id = SCOPE_IDENTITY();
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'THEM_MIEN_GIAM', @id, CONCAT(@ma_sv, N' ', @phan_tram, N'%'));
  COMMIT;
  RETURN @id;
GO
CREATE PROCEDURE dbo.MienGiam_delete @id INT, @tk INT AS
  UPDATE dbo.MienGiam SET is_deleted = 1, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id AND is_deleted = 0;
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'XOA_MIEN_GIAM', @id);
  RETURN 1;
GO
CREATE PROCEDURE dbo.TaiChinh_lua_chon AS SELECT 'NGANH' AS nhom, id, CONCAT(ma, N' - ', ten) AS ten FROM dbo.Nganh WHERE is_deleted = 0 ORDER BY ma;
