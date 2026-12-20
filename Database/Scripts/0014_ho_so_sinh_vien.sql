-- Lớp hành chính quyết định ngành, khóa và cố vấn học tập của sinh viên trong lớp
CREATE TABLE dbo.LopHanhChinh (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL, nganh_id INT NOT NULL REFERENCES dbo.Nganh(id),
  khoa_hoc INT NOT NULL CHECK (khoa_hoc BETWEEN 1 AND 99), co_van_id INT NULL REFERENCES dbo.TaiKhoan(id),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.SinhVien (id INT IDENTITY(1,1) PRIMARY KEY, tai_khoan_id INT NOT NULL UNIQUE REFERENCES dbo.TaiKhoan(id), ma_sv NVARCHAR(20) NOT NULL UNIQUE,
  lop_hanh_chinh_id INT NOT NULL REFERENCES dbo.LopHanhChinh(id), trang_thai VARCHAR(12) NOT NULL DEFAULT 'DANG_HOC' CHECK (trang_thai IN ('DANG_HOC','BAO_LUU','THOI_HOC','TOT_NGHIEP')),
  created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
INSERT dbo.sys_chuc_nang VALUES ('HO_SO',N'Hồ sơ của tôi',30,0,0), ('SINH_VIEN_SUA',N'Sinh viên, lớp hành chính: thêm, sửa',31,0,0);
INSERT dbo.sys_quyen VALUES ('SINH_VIEN','HO_SO'), ('PHONG_DAO_TAO','SINH_VIEN_SUA'), ('QUAN_TRI','SINH_VIEN_SUA');
GO
-- Phạm vi xem: Quản trị, Phòng đào tạo toàn trường; Khoa theo ngành của khoa; Cố vấn theo lớp mình phụ trách
CREATE PROCEDURE dbo.LopHc_select_all @tk INT AS
  SELECT l.id, l.ma, l.ten, l.nganh_id, n.ten AS ten_nganh, l.khoa_hoc, l.co_van_id, c.ho_ten AS ten_co_van,
    (SELECT COUNT(*) FROM dbo.SinhVien WHERE lop_hanh_chinh_id = l.id) AS si_so
  FROM dbo.LopHanhChinh l JOIN dbo.Nganh n ON n.id = l.nganh_id LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id
  WHERE l.is_deleted = 0 AND (n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk) ORDER BY l.khoa_hoc DESC, l.ma;
GO
CREATE PROCEDURE dbo.SinhVien_lua_chon @tk INT AS
  SELECT 'NGANH' AS nhom, id, ten FROM dbo.Nganh WHERE is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
  UNION ALL SELECT 'CVHT', t.id, t.ho_ten FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'CO_VAN_HOC_TAP' WHERE t.bi_khoa = 0
  UNION ALL SELECT 'LOP', l.id, CONCAT(l.ma, N' - ', l.ten) FROM dbo.LopHanhChinh l JOIN dbo.Nganh n ON n.id = l.nganh_id WHERE l.is_deleted = 0 AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
  UNION ALL SELECT 'TK', t.id, CONCAT(t.ho_ten, N' (', t.ten_dang_nhap, N')') FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'SINH_VIEN'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SinhVien s WHERE s.tai_khoan_id = t.id);
GO
-- id; -1 trùng mã, -2 ngoài phạm vi hoặc không hợp lệ
CREATE PROCEDURE dbo.LopHc_luu @id INT, @ma NVARCHAR(20), @ten NVARCHAR(200), @nganh INT, @khoa_hoc INT, @co_van INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @khoa_hoc NOT BETWEEN 1 AND 99 OR @nganh NOT IN (SELECT n.id FROM dbo.Nganh n WHERE n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)))
     OR (@co_van IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @co_van AND vai_tro = 'CO_VAN_HOC_TAP')) RETURN -2;
  BEGIN TRY
    BEGIN TRAN;
    IF @id = 0 BEGIN INSERT dbo.LopHanhChinh (ma, ten, nganh_id, khoa_hoc, co_van_id, created_user_id) VALUES (@ma, @ten, @nganh, @khoa_hoc, @co_van, @tk); SET @id = SCOPE_IDENTITY(); END
    ELSE BEGIN
      UPDATE l SET ma = @ma, ten = @ten, nganh_id = @nganh, khoa_hoc = @khoa_hoc, co_van_id = @co_van, last_modified_times = GETDATE(), last_modified_user_id = @tk
      FROM dbo.LopHanhChinh l JOIN dbo.Nganh n ON n.id = l.nganh_id WHERE l.id = @id AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
      IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
    END
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_LOP_HC', @id, @ma);
    COMMIT;
    RETURN @id;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (2601, 2627) RETURN -1;
    THROW;
  END CATCH
GO
CREATE PROCEDURE dbo.SinhVien_select_all @search_key NVARCHAR(100), @tk INT AS
  SELECT TOP 200 s.id, s.tai_khoan_id, s.ma_sv, t.ho_ten, s.lop_hanh_chinh_id AS lop_id, l.ma AS ma_lop, n.ten AS ten_nganh, l.khoa_hoc, c.ho_ten AS ten_co_van, s.trang_thai
  FROM dbo.SinhVien s JOIN dbo.TaiKhoan t ON t.id = s.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id
  WHERE (n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk)
    AND (@search_key = N'' OR CHARINDEX(@search_key, s.ma_sv) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY s.ma_sv;
GO
CREATE PROCEDURE dbo.SinhVien_cua_toi @tk INT AS
  SELECT s.id, s.tai_khoan_id, s.ma_sv, t.ho_ten, s.lop_hanh_chinh_id AS lop_id, l.ma AS ma_lop, n.ten AS ten_nganh, l.khoa_hoc, c.ho_ten AS ten_co_van, s.trang_thai
  FROM dbo.SinhVien s JOIN dbo.TaiKhoan t ON t.id = s.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id WHERE s.tai_khoan_id = @tk;
GO
CREATE PROCEDURE dbo.SinhVien_luu @id INT, @tai_khoan INT, @ma_sv NVARCHAR(20), @lop INT, @trang_thai VARCHAR(12), @tk INT AS
  SET XACT_ABORT ON;
  IF @trang_thai NOT IN ('DANG_HOC','BAO_LUU','THOI_HOC','TOT_NGHIEP') RETURN -2;
  IF NOT EXISTS (SELECT 1 FROM dbo.LopHanhChinh l JOIN dbo.Nganh n ON n.id = l.nganh_id WHERE l.id = @lop AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) RETURN -2;
  BEGIN TRY
    BEGIN TRAN;
    IF @id = 0
    BEGIN
      IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tai_khoan AND vai_tro = 'SINH_VIEN') BEGIN ROLLBACK; RETURN -2; END
      INSERT dbo.SinhVien (tai_khoan_id, ma_sv, lop_hanh_chinh_id, trang_thai, created_user_id) VALUES (@tai_khoan, @ma_sv, @lop, @trang_thai, @tk);
      SET @id = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
      UPDATE s SET ma_sv = @ma_sv, lop_hanh_chinh_id = @lop, trang_thai = @trang_thai, last_modified_times = GETDATE(), last_modified_user_id = @tk
      FROM dbo.SinhVien s JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
      WHERE s.id = @id AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
      IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
    END
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_SINH_VIEN', @id, @ma_sv);
    COMMIT;
    RETURN @id;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (2601, 2627) RETURN -1;
    THROW;
  END CATCH
GO
CREATE OR ALTER PROCEDURE dbo.Diem_lop_chi_tiet @lop INT, @tk INT AS
  SELECT k.id AS dang_ky_id, COALESCE(sv.ma_sv, t.ten_dang_nhap) AS ten_dang_nhap, t.ho_ten, d.diem_cc, d.diem_gk, d.diem_ck, x.tong_ket, q.chu, q.he4
  FROM dbo.DangKyHocPhan k
  JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.TaiKhoan t ON t.id = k.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = t.id
  LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
  OUTER APPLY (SELECT CASE WHEN d.diem_cc IS NULL OR d.diem_gk IS NULL OR d.diem_ck IS NULL THEN NULL
    ELSE CAST(ROUND((d.diem_cc * l.trong_so_cc + d.diem_gk * l.trong_so_gk + d.diem_ck * l.trong_so_ck) / 100.0, 1) AS DECIMAL(3,1)) END AS tong_ket) x
  OUTER APPLY (SELECT TOP 1 chu, he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q
  WHERE k.lop_id = @lop AND k.huy_time IS NULL AND l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk)
  ORDER BY COALESCE(sv.ma_sv, t.ten_dang_nhap);
