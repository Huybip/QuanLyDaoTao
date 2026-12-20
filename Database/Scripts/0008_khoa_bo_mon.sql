CREATE TABLE dbo.Khoa (id INT IDENTITY(1,1) PRIMARY KEY, ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL,
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.BoMon (id INT IDENTITY(1,1) PRIMARY KEY, khoa_id INT NOT NULL REFERENCES dbo.Khoa(id), ma NVARCHAR(20) NOT NULL UNIQUE, ten NVARCHAR(200) NOT NULL,
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
ALTER TABLE dbo.TaiKhoan ADD khoa_id INT NULL REFERENCES dbo.Khoa(id), bo_mon_id INT NULL REFERENCES dbo.BoMon(id);
GO
-- Phạm vi: Quản trị và Phòng đào tạo thấy toàn trường; Khoa thấy khoa mình; còn lại chỉ thấy đơn vị được gán
CREATE OR ALTER PROCEDURE dbo.DonVi_select_all @tai_khoan_id INT AS
  DECLARE @tat_ca BIT = 0, @la_khoa BIT = 0, @khoa INT, @bm INT;
  IF EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tai_khoan_id AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO')) SET @tat_ca = 1;
  IF EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tai_khoan_id AND vai_tro = 'KHOA') SET @la_khoa = 1;
  SELECT @khoa = khoa_id, @bm = bo_mon_id FROM dbo.TaiKhoan WHERE id = @tai_khoan_id;
  SELECT 'KHOA' AS loai, id, id AS khoa_id, ma, ten FROM dbo.Khoa WHERE is_deleted = 0 AND (@tat_ca = 1 OR id = @khoa)
  UNION ALL
  SELECT 'BO_MON', id, khoa_id, ma, ten FROM dbo.BoMon WHERE is_deleted = 0 AND (@tat_ca = 1 OR id = @bm OR (@la_khoa = 1 AND khoa_id = @khoa))
  ORDER BY khoa_id, loai DESC, ten;
GO
CREATE OR ALTER PROCEDURE dbo.DonVi_insert @loai VARCHAR(10), @khoa_id INT, @ma NVARCHAR(20), @ten NVARCHAR(200), @nguoi INT AS
  SET XACT_ABORT ON;
  IF @loai = 'KHOA' AND EXISTS (SELECT 1 FROM dbo.Khoa WHERE ma = @ma) RETURN -1;
  IF @loai = 'BO_MON' AND EXISTS (SELECT 1 FROM dbo.BoMon WHERE ma = @ma) RETURN -1;
  IF @loai = 'BO_MON' AND NOT EXISTS (SELECT 1 FROM dbo.Khoa WHERE id = @khoa_id) RETURN -2;
  BEGIN TRAN;
  IF @loai = 'KHOA' INSERT dbo.Khoa (ma, ten, created_user_id) VALUES (@ma, @ten, @nguoi);
  ELSE INSERT dbo.BoMon (khoa_id, ma, ten, created_user_id) VALUES (@khoa_id, @ma, @ten, @nguoi);
  DECLARE @id INT = SCOPE_IDENTITY();
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'TAO_DON_VI', @id, CONCAT(@loai, N' ', @ma, N' ', @ten));
  COMMIT;
  RETURN @id;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_gan_don_vi @id INT, @khoa_id INT = NULL, @bo_mon_id INT = NULL, @nguoi INT AS
  SET XACT_ABORT ON;
  IF @bo_mon_id IS NOT NULL SELECT @khoa_id = khoa_id FROM dbo.BoMon WHERE id = @bo_mon_id;
  BEGIN TRAN;
  UPDATE dbo.TaiKhoan SET khoa_id = @khoa_id, bo_mon_id = @bo_mon_id WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'GAN_DON_VI', @id, CONCAT(N'khoa=', @khoa_id, N'; bo_mon=', @bo_mon_id));
  COMMIT;
GO
CREATE OR ALTER PROCEDURE dbo.sys_nhat_ky_select_all AS
  SELECT TOP 200 n.id, t.ten_dang_nhap, n.hanh_dong, n.doi_tuong_id, n.noi_dung, n.created_time
  FROM dbo.sys_nhat_ky n LEFT JOIN dbo.TaiKhoan t ON t.id = n.nguoi_thuc_hien ORDER BY n.id DESC;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_select_all @search_key NVARCHAR(100), @page_index INT, @page_size INT AS
  SELECT t.id, t.ten_dang_nhap, t.ho_ten, t.bi_khoa, t.khoa_id, t.bo_mon_id, COUNT(*) OVER () AS total_count,
    (SELECT STRING_AGG(vai_tro, ',') FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = t.id) AS vai_tro
  FROM dbo.TaiKhoan t
  WHERE ISNULL(t.is_deleted, 0) = 0
    AND (@search_key = N'' OR CHARINDEX(@search_key, t.ten_dang_nhap) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY t.id
  OFFSET @page_index * @page_size ROWS FETCH NEXT @page_size ROWS ONLY;
