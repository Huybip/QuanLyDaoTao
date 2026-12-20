CREATE TABLE dbo.Nganh (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL, khoa_id INT NOT NULL REFERENCES dbo.Khoa(id),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.HocPhan (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL, bo_mon_id INT NOT NULL REFERENCES dbo.BoMon(id),
  so_tin_chi INT NOT NULL CHECK (so_tin_chi BETWEEN 1 AND 20), trang_thai VARCHAR(10) NOT NULL DEFAULT 'NHAP',
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.LopHocPhan (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, hoc_phan_id INT NOT NULL REFERENCES dbo.HocPhan(id),
  hoc_ky VARCHAR(20) NOT NULL, si_so_toi_da INT NOT NULL CHECK (si_so_toi_da BETWEEN 1 AND 500), giang_vien_id INT NULL REFERENCES dbo.TaiKhoan(id),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
INSERT dbo.sys_chuc_nang VALUES ('LOP_HP',N'Lớp học phần',6,0,0),
('DAO_TAO_SUA',N'Ngành: thêm, sửa',21,0,0),('HOC_PHAN_SUA',N'Học phần: thêm, sửa',22,0,0),('HOC_PHAN_DUYET',N'Học phần: phê duyệt',23,0,0),
('LOP_HP_SUA',N'Lớp học phần: thêm, sửa',24,0,0),('DAO_TAO_XUAT',N'Đào tạo: xuất dữ liệu',25,0,0);
INSERT dbo.sys_quyen SELECT 'QUAN_TRI', ma FROM dbo.sys_chuc_nang c WHERE NOT EXISTS (SELECT 1 FROM dbo.sys_quyen q WHERE q.vai_tro = 'QUAN_TRI' AND q.chuc_nang = c.ma);
INSERT dbo.sys_quyen (vai_tro, chuc_nang)
SELECT v.vai_tro, s.value FROM (VALUES
('PHONG_DAO_TAO','LOP_HP,DAO_TAO_SUA,HOC_PHAN_SUA,HOC_PHAN_DUYET,LOP_HP_SUA,DAO_TAO_XUAT'),
('KHOA','LOP_HP,HOC_PHAN_SUA,DAO_TAO_XUAT'), ('BO_MON','LOP_HP,HOC_PHAN_SUA'), ('GIANG_VIEN','LOP_HP')) v(vai_tro, ds)
CROSS APPLY STRING_SPLIT(v.ds, ',') s;
GO
CREATE FUNCTION dbo.fn_khoa_duoc (@tk INT) RETURNS TABLE AS RETURN
  SELECT k.id FROM dbo.Khoa k WHERE EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.TaiKhoan t ON t.id = r.tai_khoan_id
    WHERE t.id = @tk AND (r.vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO') OR (r.vai_tro = 'KHOA' AND t.khoa_id = k.id)));
GO
CREATE FUNCTION dbo.fn_bo_mon_duoc (@tk INT) RETURNS TABLE AS RETURN
  SELECT b.id FROM dbo.BoMon b WHERE b.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
    OR EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.TaiKhoan t ON t.id = r.tai_khoan_id WHERE t.id = @tk AND r.vai_tro = 'BO_MON' AND t.bo_mon_id = b.id);
GO
CREATE PROCEDURE dbo.DaoTao_select_all @loai VARCHAR(10), @tk INT AS
  IF @loai = 'nganh'
    SELECT n.id, n.ma, n.ten, n.khoa_id AS cha_id, k.ten AS ten_cha FROM dbo.Nganh n JOIN dbo.Khoa k ON k.id = n.khoa_id
    WHERE n.is_deleted = 0 AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY n.ma;
  ELSE IF @loai = 'hoc-phan'
    SELECT h.id, h.ma, h.ten, h.bo_mon_id AS cha_id, b.ten AS ten_cha, h.so_tin_chi AS so, h.trang_thai FROM dbo.HocPhan h JOIN dbo.BoMon b ON b.id = h.bo_mon_id
    WHERE h.is_deleted = 0 AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) ORDER BY h.ma;
  ELSE
    SELECT l.id, l.ma, h.ten, l.hoc_phan_id AS cha_id, h.ten AS ten_cha, l.si_so_toi_da AS so, l.hoc_ky, l.giang_vien_id, g.ho_ten AS ten_giang_vien
    FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id LEFT JOIN dbo.TaiKhoan g ON g.id = l.giang_vien_id
    WHERE l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk) ORDER BY l.hoc_ky DESC, l.ma;
GO
CREATE PROCEDURE dbo.DaoTao_lua_chon @loai VARCHAR(10), @tk INT AS
  IF @loai = 'nganh' SELECT 'CHA' AS nhom, id, ten FROM dbo.Khoa WHERE id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
  ELSE IF @loai = 'hoc-phan' SELECT 'CHA' AS nhom, id, ten FROM dbo.BoMon WHERE id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk));
  ELSE
    SELECT 'CHA' AS nhom, id, CONCAT(ma, N' - ', ten) AS ten FROM dbo.HocPhan WHERE trang_thai = 'DA_DUYET' AND bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
    UNION ALL
    SELECT 'GV', t.id, t.ho_ten FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'GIANG_VIEN' WHERE t.bi_khoa = 0;
GO
-- Trả id; -1 trùng mã, -2 ngoài phạm vi hoặc dữ liệu không hợp lệ, -3 đã duyệt nên cần quyền phê duyệt
CREATE PROCEDURE dbo.DaoTao_luu @loai VARCHAR(10), @id INT, @ma NVARCHAR(20), @ten NVARCHAR(200) = NULL, @cha_id INT, @so INT = NULL,
  @hoc_ky VARCHAR(20) = NULL, @giang_vien_id INT = NULL, @tk INT AS
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRY
    BEGIN TRAN;
    IF @loai = 'nganh'
    BEGIN
      IF @ten IS NULL OR @cha_id NOT IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
         OR (@id > 0 AND NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @id AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))))
      BEGIN ROLLBACK; RETURN -2; END
      IF @id = 0 BEGIN INSERT dbo.Nganh (ma, ten, khoa_id, created_user_id) VALUES (@ma, @ten, @cha_id, @tk); SET @id = SCOPE_IDENTITY(); END
      ELSE UPDATE dbo.Nganh SET ma = @ma, ten = @ten, khoa_id = @cha_id, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
    END
    ELSE IF @loai = 'hoc-phan'
    BEGIN
      IF @ten IS NULL OR @so IS NULL OR @so NOT BETWEEN 1 AND 20 OR @cha_id NOT IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
         OR (@id > 0 AND NOT EXISTS (SELECT 1 FROM dbo.HocPhan WHERE id = @id AND bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))))
      BEGIN ROLLBACK; RETURN -2; END
      IF EXISTS (SELECT 1 FROM dbo.HocPhan WHERE id = @id AND trang_thai = 'DA_DUYET') AND NOT EXISTS
         (SELECT 1 FROM dbo.sys_quyen q JOIN dbo.TaiKhoan_VaiTro r ON r.vai_tro = q.vai_tro WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'HOC_PHAN_DUYET')
      BEGIN ROLLBACK; RETURN -3; END
      IF @id = 0 BEGIN INSERT dbo.HocPhan (ma, ten, bo_mon_id, so_tin_chi, created_user_id) VALUES (@ma, @ten, @cha_id, @so, @tk); SET @id = SCOPE_IDENTITY(); END
      ELSE UPDATE dbo.HocPhan SET ma = @ma, ten = @ten, bo_mon_id = @cha_id, so_tin_chi = @so, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
    END
    ELSE
    BEGIN
      IF @so IS NULL OR @hoc_ky IS NULL
         OR NOT EXISTS (SELECT 1 FROM dbo.HocPhan WHERE id = @cha_id AND trang_thai = 'DA_DUYET' AND bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)))
         OR (@id > 0 AND NOT EXISTS (SELECT 1 FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @id AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))))
         OR (@giang_vien_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @giang_vien_id AND vai_tro = 'GIANG_VIEN'))
      BEGIN ROLLBACK; RETURN -2; END
      IF @id = 0 BEGIN INSERT dbo.LopHocPhan (ma, hoc_phan_id, hoc_ky, si_so_toi_da, giang_vien_id, created_user_id) VALUES (@ma, @cha_id, @hoc_ky, @so, @giang_vien_id, @tk); SET @id = SCOPE_IDENTITY(); END
      ELSE UPDATE dbo.LopHocPhan SET ma = @ma, hoc_phan_id = @cha_id, hoc_ky = @hoc_ky, si_so_toi_da = @so, giang_vien_id = @giang_vien_id, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
    END
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_DAO_TAO', @id, CONCAT(@loai, N' ', @ma));
    COMMIT;
    RETURN @id;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (2601, 2627) RETURN -1;
    THROW;
  END CATCH
GO
CREATE PROCEDURE dbo.HocPhan_duyet @id INT, @tk INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  UPDATE dbo.HocPhan SET trang_thai = 'DA_DUYET', last_modified_times = GETDATE(), last_modified_user_id = @tk
  WHERE id = @id AND trang_thai = 'NHAP' AND bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk));
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'DUYET_HOC_PHAN', @id);
  COMMIT;
  RETURN 1;
