-- Hồ sơ giảng viên. Bộ môn lấy từ TaiKhoan.bo_mon_id (gán ở màn Khoa & Bộ môn), không lưu lần hai.
CREATE TABLE dbo.GiangVien (id INT IDENTITY(1,1) PRIMARY KEY, tai_khoan_id INT NOT NULL UNIQUE REFERENCES dbo.TaiKhoan(id), ma_gv NVARCHAR(20) NOT NULL UNIQUE,
  hoc_vi NVARCHAR(50) NULL, trang_thai VARCHAR(12) NOT NULL DEFAULT 'DANG_DAY' CHECK (trang_thai IN ('DANG_DAY','NGHI_PHEP','NGHI_VIEC')),
  created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
INSERT dbo.sys_chuc_nang VALUES ('GIANG_VIEN_SUA', N'Giảng viên: thêm, sửa hồ sơ', 42, 0, 0);
INSERT dbo.sys_quyen VALUES ('KHOA','GIANG_VIEN_SUA'), ('QUAN_TRI','GIANG_VIEN_SUA');
INSERT dbo.sys_quyen SELECT 'GIANG_VIEN', 'HO_SO' WHERE NOT EXISTS (SELECT 1 FROM dbo.sys_quyen WHERE vai_tro = 'GIANG_VIEN' AND chuc_nang = 'HO_SO');
GO
-- Kèm số lớp và tổng tín chỉ được phân công trong học kỳ (bỏ trống: học kỳ mới nhất có lớp)
CREATE PROCEDURE dbo.GiangVien_select_all @search_key NVARCHAR(100), @hoc_ky VARCHAR(20), @tk INT AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.LopHocPhan WHERE is_deleted = 0));
  SELECT TOP (200) g.id, g.tai_khoan_id, g.ma_gv, t.ho_ten, b.ten AS ten_bo_mon, g.hoc_vi, g.trang_thai, @hk AS hoc_ky, d.so_lop, d.tong_tin_chi
  FROM dbo.GiangVien g JOIN dbo.TaiKhoan t ON t.id = g.tai_khoan_id JOIN dbo.BoMon b ON b.id = t.bo_mon_id
  CROSS APPLY (SELECT COUNT(*) AS so_lop, ISNULL(SUM(h.so_tin_chi), 0) AS tong_tin_chi FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
               WHERE l.giang_vien_id = g.tai_khoan_id AND l.hoc_ky = @hk AND l.is_deleted = 0) d
  WHERE t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
    AND (@search_key = N'' OR CHARINDEX(@search_key, g.ma_gv) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY g.ma_gv;
GO
CREATE PROCEDURE dbo.GiangVien_cua_toi @tk INT AS
  SELECT g.id, g.tai_khoan_id, g.ma_gv, t.ho_ten, b.ten AS ten_bo_mon, g.hoc_vi, g.trang_thai
  FROM dbo.GiangVien g JOIN dbo.TaiKhoan t ON t.id = g.tai_khoan_id LEFT JOIN dbo.BoMon b ON b.id = t.bo_mon_id WHERE g.tai_khoan_id = @tk;
GO
-- Tài khoản giảng viên đã gán bộ môn trong phạm vi và chưa có hồ sơ
CREATE PROCEDURE dbo.GiangVien_lua_chon @tk INT AS
  SELECT 'TK' AS nhom, t.id, CONCAT(t.ho_ten, N' (', t.ten_dang_nhap, N')') AS ten
  FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'GIANG_VIEN'
  WHERE t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) AND NOT EXISTS (SELECT 1 FROM dbo.GiangVien g WHERE g.tai_khoan_id = t.id);
GO
-- id; -1 trùng mã hoặc đã có hồ sơ, -2 ngoài phạm vi hoặc không hợp lệ
CREATE PROCEDURE dbo.GiangVien_luu @id INT, @tai_khoan INT, @ma_gv NVARCHAR(20), @hoc_vi NVARCHAR(50), @trang_thai VARCHAR(12), @tk INT AS
  SET XACT_ABORT ON;
  IF @trang_thai NOT IN ('DANG_DAY','NGHI_PHEP','NGHI_VIEC') RETURN -2;
  IF @id <> 0 SET @tai_khoan = (SELECT tai_khoan_id FROM dbo.GiangVien WHERE id = @id);
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'GIANG_VIEN'
                 WHERE t.id = @tai_khoan AND t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))) RETURN -2;
  BEGIN TRY
    BEGIN TRAN;
    IF @id = 0
    BEGIN
      INSERT dbo.GiangVien (tai_khoan_id, ma_gv, hoc_vi, trang_thai, created_user_id) VALUES (@tai_khoan, @ma_gv, @hoc_vi, @trang_thai, @tk);
      SET @id = SCOPE_IDENTITY();
    END
    ELSE UPDATE dbo.GiangVien SET ma_gv = @ma_gv, hoc_vi = @hoc_vi, trang_thai = @trang_thai, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_GIANG_VIEN', @id, @ma_gv);
    COMMIT;
    RETURN @id;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (2601, 2627) RETURN -1;
    THROW;
  END CATCH
GO
