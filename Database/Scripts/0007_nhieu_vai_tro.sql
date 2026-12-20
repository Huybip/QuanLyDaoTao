ALTER TABLE dbo.TaiKhoan ADD bi_khoa BIT NOT NULL DEFAULT 0, phien_ban INT NOT NULL DEFAULT 0;
GO
INSERT dbo.sys_vai_tro (ma, ten, nhom) VALUES ('KHOA', N'Khoa', 'QUAN_LY'), ('BO_MON', N'Bộ môn', 'QUAN_LY');
CREATE TABLE dbo.TaiKhoan_VaiTro (
  tai_khoan_id INT NOT NULL REFERENCES dbo.TaiKhoan(id),
  vai_tro VARCHAR(30) NOT NULL REFERENCES dbo.sys_vai_tro(ma),
  PRIMARY KEY (tai_khoan_id, vai_tro)
);
CREATE TABLE dbo.sys_nhat_ky (
  id BIGINT IDENTITY(1,1) PRIMARY KEY,
  nguoi_thuc_hien INT NOT NULL,
  hanh_dong VARCHAR(30) NOT NULL,
  doi_tuong_id INT NOT NULL,
  noi_dung NVARCHAR(1000) NULL,
  created_time DATETIME NOT NULL DEFAULT GETDATE()
);
GO
INSERT dbo.TaiKhoan_VaiTro (tai_khoan_id, vai_tro) SELECT id, vai_tro FROM dbo.TaiKhoan WHERE vai_tro <> 'KHOA_BO_MON';
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'ALTER TABLE dbo.TaiKhoan DROP CONSTRAINT ' + QUOTENAME(o.name) + N';'
FROM sys.objects o
WHERE o.parent_object_id = OBJECT_ID('dbo.TaiKhoan') AND o.object_id IN (
  SELECT object_id FROM sys.check_constraints WHERE parent_column_id = COLUMNPROPERTY(OBJECT_ID('dbo.TaiKhoan'), 'vai_tro', 'ColumnId')
  UNION SELECT constraint_object_id FROM sys.foreign_key_columns WHERE parent_object_id = OBJECT_ID('dbo.TaiKhoan'));
EXEC sp_executesql @sql;
GO
ALTER TABLE dbo.TaiKhoan DROP COLUMN vai_tro;
DELETE dbo.sys_vai_tro WHERE ma = 'KHOA_BO_MON';
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_select_by_ten @ten_dang_nhap NVARCHAR(100) AS
  SELECT t.id, t.ten_dang_nhap, t.mat_khau_hash, t.ho_ten, t.phien_ban,
    (SELECT STRING_AGG(vai_tro, ',') FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = t.id) AS vai_tro,
    CAST(CASE WHEN t.bi_khoa = 1 OR t.khoa_den > GETDATE() THEN 1 ELSE 0 END AS BIT) AS dang_khoa
  FROM dbo.TaiKhoan t WHERE t.ten_dang_nhap = @ten_dang_nhap AND ISNULL(t.is_deleted, 0) = 0;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_kiem_tra_phien @id INT, @phien_ban INT AS
  SELECT id FROM dbo.TaiKhoan WHERE id = @id AND phien_ban = @phien_ban AND bi_khoa = 0 AND ISNULL(is_deleted, 0) = 0;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_ghi_dang_nhap @id INT, @thanh_cong BIT AS
  UPDATE dbo.TaiKhoan SET
    so_lan_sai = CASE WHEN @thanh_cong = 1 OR so_lan_sai >= 4 THEN 0 ELSE so_lan_sai + 1 END,
    khoa_den = CASE WHEN @thanh_cong = 0 AND so_lan_sai >= 4 THEN DATEADD(MINUTE, 15, GETDATE()) ELSE NULL END
  WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id)
  VALUES (@id, CASE WHEN @thanh_cong = 1 THEN 'DANG_NHAP' ELSE 'DANG_NHAP_SAI' END, @id);
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_tao_quan_tri @mat_khau_hash NVARCHAR(200) AS
  SET XACT_ABORT ON;
  IF EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE ten_dang_nhap = N'admin') RETURN;
  BEGIN TRAN;
  INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten) VALUES (N'admin', @mat_khau_hash, N'Quản trị viên');
  INSERT dbo.TaiKhoan_VaiTro VALUES (SCOPE_IDENTITY(), 'QUAN_TRI');
  COMMIT;
GO
CREATE OR ALTER PROCEDURE dbo.sys_vai_tro_select_gan_duoc AS
  SELECT ma, ten FROM dbo.sys_vai_tro WHERE la_he_thong_ngoai = 0 ORDER BY nhom, ten;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_select_all @search_key NVARCHAR(100), @page_index INT, @page_size INT AS
  SELECT t.id, t.ten_dang_nhap, t.ho_ten, t.bi_khoa, COUNT(*) OVER () AS total_count,
    (SELECT STRING_AGG(vai_tro, ',') FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = t.id) AS vai_tro
  FROM dbo.TaiKhoan t
  WHERE ISNULL(t.is_deleted, 0) = 0
    AND (@search_key = N'' OR CHARINDEX(@search_key, t.ten_dang_nhap) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY t.id
  OFFSET @page_index * @page_size ROWS FETCH NEXT @page_size ROWS ONLY;
GO
-- Trả id; -1 trùng tên, -2 vai trò không hợp lệ, -3 tự khóa/tự bỏ quyền, -4 không tồn tại
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_luu
  @id INT, @ten_dang_nhap NVARCHAR(100), @ho_ten NVARCHAR(200), @mat_khau_hash NVARCHAR(200) = NULL,
  @vai_tro VARCHAR(500), @bi_khoa BIT, @nguoi_thuc_hien INT AS
  SET NOCOUNT ON; SET XACT_ABORT ON;
  DECLARE @r TABLE (ma VARCHAR(30) PRIMARY KEY);
  INSERT @r SELECT DISTINCT value FROM STRING_SPLIT(@vai_tro, ',') WHERE value <> '';
  IF NOT EXISTS (SELECT 1 FROM @r)
     OR EXISTS (SELECT 1 FROM @r r WHERE NOT EXISTS (SELECT 1 FROM dbo.sys_vai_tro v WHERE v.ma = r.ma AND v.la_he_thong_ngoai = 0))
     RETURN -2;
  IF @id = @nguoi_thuc_hien AND (@bi_khoa = 1 OR NOT EXISTS (SELECT 1 FROM @r WHERE ma = 'QUAN_TRI')) RETURN -3;
  BEGIN TRAN;
  IF @id = 0
  BEGIN
    IF EXISTS (SELECT 1 FROM dbo.TaiKhoan WITH (UPDLOCK, HOLDLOCK) WHERE ten_dang_nhap = @ten_dang_nhap)
    BEGIN ROLLBACK; RETURN -1; END
    INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten, bi_khoa, created_user_id)
    VALUES (@ten_dang_nhap, @mat_khau_hash, @ho_ten, @bi_khoa, @nguoi_thuc_hien);
    SET @id = SCOPE_IDENTITY();
  END
  ELSE
  BEGIN
    UPDATE dbo.TaiKhoan SET ho_ten = @ho_ten, bi_khoa = @bi_khoa,
      mat_khau_hash = ISNULL(@mat_khau_hash, mat_khau_hash), phien_ban = phien_ban + 1,
      so_lan_sai = 0, khoa_den = NULL, last_modified_times = GETDATE(), last_modified_user_id = @nguoi_thuc_hien
    WHERE id = @id AND ISNULL(is_deleted, 0) = 0;
    IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -4; END
  END
  DELETE dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @id;
  INSERT dbo.TaiKhoan_VaiTro SELECT @id, ma FROM @r;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung)
  VALUES (@nguoi_thuc_hien, 'LUU_TAI_KHOAN', @id, CONCAT(N'vai_tro=', @vai_tro, N'; bi_khoa=', @bi_khoa,
    CASE WHEN @mat_khau_hash IS NULL THEN N'' ELSE N'; dat_mat_khau' END));
  COMMIT;
  RETURN @id;
