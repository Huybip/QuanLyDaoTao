CREATE TABLE dbo.PhongHoc (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL, suc_chua INT NOT NULL CHECK (suc_chua BETWEEN 1 AND 1000),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
-- thu 2..7 = thứ hai..bảy, 8 = chủ nhật; lịch lặp hằng tuần trong cả học kỳ
CREATE TABLE dbo.LichHoc (id INT IDENTITY(1,1) PRIMARY KEY, lop_id INT NOT NULL REFERENCES dbo.LopHocPhan(id), thu INT NOT NULL CHECK (thu BETWEEN 2 AND 8),
  tiet_bat_dau INT NOT NULL CHECK (tiet_bat_dau BETWEEN 1 AND 14), so_tiet INT NOT NULL CHECK (so_tiet BETWEEN 1 AND 6),
  phong_id INT NOT NULL REFERENCES dbo.PhongHoc(id), CHECK (tiet_bat_dau + so_tiet - 1 <= 14));
INSERT dbo.sys_chuc_nang VALUES ('THOI_KHOA_BIEU_SUA',N'Thời khóa biểu: xếp lịch, quản lý phòng',27,0,0);
INSERT dbo.sys_quyen VALUES ('PHONG_DAO_TAO','THOI_KHOA_BIEU_SUA'), ('QUAN_TRI','THOI_KHOA_BIEU_SUA');
GO
CREATE PROCEDURE dbo.Phong_select_all AS SELECT id, ma, ten, suc_chua FROM dbo.PhongHoc WHERE is_deleted = 0 ORDER BY ma;
GO
CREATE PROCEDURE dbo.Phong_luu @id INT, @ma NVARCHAR(20), @ten NVARCHAR(200), @suc_chua INT, @nguoi INT AS
  SET XACT_ABORT ON;
  IF @suc_chua NOT BETWEEN 1 AND 1000 RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.PhongHoc WITH (UPDLOCK, HOLDLOCK) WHERE ma = @ma AND id <> @id) BEGIN ROLLBACK; RETURN -1; END
  IF @id = 0 BEGIN INSERT dbo.PhongHoc (ma, ten, suc_chua, created_user_id) VALUES (@ma, @ten, @suc_chua, @nguoi); SET @id = SCOPE_IDENTITY(); END
  ELSE UPDATE dbo.PhongHoc SET ma = @ma, ten = @ten, suc_chua = @suc_chua, last_modified_times = GETDATE(), last_modified_user_id = @nguoi WHERE id = @id AND is_deleted = 0;
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'LUU_PHONG', @id, @ma);
  COMMIT;
  RETURN @id;
GO
CREATE PROCEDURE dbo.Lich_select_all @tk INT AS
  SELECT s.id, s.lop_id, l.ma AS ma_lop, h.ten, l.hoc_ky, s.thu, s.tiet_bat_dau, s.so_tiet, s.phong_id, p.ma AS ma_phong, g.ho_ten AS giang_vien
  FROM dbo.LichHoc s JOIN dbo.LopHocPhan l ON l.id = s.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.PhongHoc p ON p.id = s.phong_id
  LEFT JOIN dbo.TaiKhoan g ON g.id = l.giang_vien_id
  WHERE l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk
    OR EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k WHERE k.lop_id = l.id AND k.sinh_vien_id = @tk AND k.huy_time IS NULL))
  ORDER BY l.hoc_ky DESC, s.thu, s.tiet_bat_dau;
GO
CREATE PROCEDURE dbo.Lich_lua_chon @tk INT AS
  SELECT 'LOP' AS nhom, l.id, CONCAT(l.ma, N' - ', h.ten, N' (', l.hoc_ky, N')') AS ten
  FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.is_deleted = 0 AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) ORDER BY l.hoc_ky DESC, l.ma;
GO
-- id; -1 trùng phòng, -2 không hợp lệ/ngoài phạm vi, -3 trùng giảng viên, -4 trùng lịch sinh viên đã đăng ký, -5 phòng nhỏ hơn sĩ số, -6 trùng lịch khác của lớp, -7 hệ thống bận
CREATE PROCEDURE dbo.Lich_luu @id INT, @lop INT, @thu INT, @tb INT, @n INT, @phong INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @thu NOT BETWEEN 2 AND 8 OR @tb NOT BETWEEN 1 AND 14 OR @n NOT BETWEEN 1 AND 6 OR @tb + @n - 1 > 14 RETURN -2;
  BEGIN TRAN;
  DECLARE @r INT, @hk VARCHAR(20), @gv INT, @si INT, @sc INT;
  EXEC @r = sp_getapplock @Resource = 'LichHoc', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; RETURN -7; END
  SELECT @hk = l.hoc_ky, @gv = l.giang_vien_id, @si = l.si_so_toi_da FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE l.id = @lop AND l.is_deleted = 0 AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk));
  SELECT @sc = suc_chua FROM dbo.PhongHoc WHERE id = @phong AND is_deleted = 0;
  IF @hk IS NULL OR @sc IS NULL OR (@id > 0 AND NOT EXISTS (SELECT 1 FROM dbo.LichHoc WHERE id = @id AND lop_id = @lop)) BEGIN ROLLBACK; RETURN -2; END
  IF @sc < @si BEGIN ROLLBACK; RETURN -5; END
  IF EXISTS (SELECT 1 FROM dbo.LichHoc s WHERE s.id <> @id AND s.lop_id = @lop AND s.thu = @thu AND s.tiet_bat_dau <= @tb + @n - 1 AND @tb <= s.tiet_bat_dau + s.so_tiet - 1) BEGIN ROLLBACK; RETURN -6; END
  IF EXISTS (SELECT 1 FROM dbo.LichHoc s JOIN dbo.LopHocPhan l ON l.id = s.lop_id WHERE s.id <> @id AND l.hoc_ky = @hk AND s.phong_id = @phong
             AND s.thu = @thu AND s.tiet_bat_dau <= @tb + @n - 1 AND @tb <= s.tiet_bat_dau + s.so_tiet - 1) BEGIN ROLLBACK; RETURN -1; END
  IF @gv IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.LichHoc s JOIN dbo.LopHocPhan l ON l.id = s.lop_id WHERE s.id <> @id AND l.hoc_ky = @hk AND l.giang_vien_id = @gv
             AND s.thu = @thu AND s.tiet_bat_dau <= @tb + @n - 1 AND @tb <= s.tiet_bat_dau + s.so_tiet - 1) BEGIN ROLLBACK; RETURN -3; END
  IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan a JOIN dbo.DangKyHocPhan b ON b.sinh_vien_id = a.sinh_vien_id AND b.huy_time IS NULL AND b.lop_id <> @lop
             JOIN dbo.LopHocPhan l2 ON l2.id = b.lop_id AND l2.hoc_ky = @hk JOIN dbo.LichHoc s ON s.lop_id = b.lop_id
             WHERE a.lop_id = @lop AND a.huy_time IS NULL AND s.thu = @thu AND s.tiet_bat_dau <= @tb + @n - 1 AND @tb <= s.tiet_bat_dau + s.so_tiet - 1) BEGIN ROLLBACK; RETURN -4; END
  IF @id = 0 BEGIN INSERT dbo.LichHoc (lop_id, thu, tiet_bat_dau, so_tiet, phong_id) VALUES (@lop, @thu, @tb, @n, @phong); SET @id = SCOPE_IDENTITY(); END
  ELSE UPDATE dbo.LichHoc SET thu = @thu, tiet_bat_dau = @tb, so_tiet = @n, phong_id = @phong WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_LICH', @id, CONCAT(N'lop=', @lop, N' thu=', @thu, N' tiet=', @tb, N'+', @n));
  COMMIT;
  RETURN @id;
GO
CREATE PROCEDURE dbo.Lich_delete @id INT, @tk INT AS
  SET XACT_ABORT ON;
  DELETE s FROM dbo.LichHoc s JOIN dbo.LopHocPhan l ON l.id = s.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE s.id = @id AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk));
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'XOA_LICH', @id);
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.DangKy_insert @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  EXEC sp_getapplock @Resource = 'LichHoc', @LockMode = 'Shared', @LockOwner = 'Transaction', @LockTimeout = 10000;
  -- khóa dòng sinh viên rồi dòng lớp: hai yêu cầu cùng lúc không vượt được tín chỉ hay sĩ số
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WITH (UPDLOCK) JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'SINH_VIEN' WHERE t.id = @sv)
  BEGIN ROLLBACK; RETURN -5; END
  DECLARE @hk VARCHAR(20), @hp INT, @si_so INT, @tc INT, @max INT;
  SELECT @hk = l.hoc_ky, @hp = l.hoc_phan_id, @si_so = l.si_so_toi_da, @tc = h.so_tin_chi
  FROM dbo.LopHocPhan l WITH (UPDLOCK) JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @lop AND l.is_deleted = 0;
  SELECT @max = tin_chi_toi_da FROM dbo.DotDangKy WHERE hoc_ky = @hk AND is_deleted = 0 AND GETDATE() BETWEEN tu_ngay AND den_ngay;
  IF @max IS NULL BEGIN ROLLBACK; RETURN -1; END
  IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
             WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_ky = @hk AND l.hoc_phan_id = @hp)
  BEGIN ROLLBACK; RETURN -3; END
  IF (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL) >= @si_so BEGIN ROLLBACK; RETURN -2; END
  IF @tc + ISNULL((SELECT SUM(h.so_tin_chi) FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
                   WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_ky = @hk), 0) > @max
  BEGIN ROLLBACK; RETURN -4; END
  IF EXISTS (SELECT 1 FROM dbo.LichHoc n
             JOIN dbo.LichHoc c ON c.thu = n.thu AND c.tiet_bat_dau <= n.tiet_bat_dau + n.so_tiet - 1 AND n.tiet_bat_dau <= c.tiet_bat_dau + c.so_tiet - 1
             JOIN dbo.DangKyHocPhan k ON k.lop_id = c.lop_id AND k.sinh_vien_id = @sv AND k.huy_time IS NULL
             JOIN dbo.LopHocPhan l ON l.id = c.lop_id AND l.hoc_ky = @hk WHERE n.lop_id = @lop)
  BEGIN ROLLBACK; RETURN -6; END
  INSERT dbo.DangKyHocPhan (sinh_vien_id, lop_id) VALUES (@sv, @lop);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@sv, 'DANG_KY_LOP', @lop);
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.DangKy_select_all @sv INT AS
  SELECT l.id AS lop_id, l.ma, h.ten, h.so_tin_chi, l.hoc_ky, l.si_so_toi_da,
    (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = l.id AND huy_time IS NULL) AS da_dang_ky,
    g.ho_ten AS giang_vien,
    (SELECT STRING_AGG(CONCAT(CASE WHEN s.thu = 8 THEN N'CN' ELSE CONCAT(N'Thứ ', s.thu) END, N' tiết ', s.tiet_bat_dau, N'-', s.tiet_bat_dau + s.so_tiet - 1, N' ', p.ma), N'; ')
     FROM dbo.LichHoc s JOIN dbo.PhongHoc p ON p.id = s.phong_id WHERE s.lop_id = l.id) AS lich, CAST(CASE WHEN m.id IS NULL THEN 0 ELSE 1 END AS BIT) AS da_chon,
    CAST(CASE WHEN d.id IS NULL THEN 0 ELSE 1 END AS BIT) AS dang_mo, d.tin_chi_toi_da
  FROM dbo.LopHocPhan l
  JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  LEFT JOIN dbo.TaiKhoan g ON g.id = l.giang_vien_id
  LEFT JOIN dbo.DangKyHocPhan m ON m.lop_id = l.id AND m.sinh_vien_id = @sv AND m.huy_time IS NULL
  LEFT JOIN dbo.DotDangKy d ON d.hoc_ky = l.hoc_ky AND d.is_deleted = 0 AND GETDATE() BETWEEN d.tu_ngay AND d.den_ngay
  WHERE l.is_deleted = 0 AND (d.id IS NOT NULL OR m.id IS NOT NULL)
  ORDER BY l.hoc_ky DESC, h.ten, l.ma;
