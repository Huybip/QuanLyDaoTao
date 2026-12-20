CREATE TABLE dbo.TaiKhoan (
  id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
  ten_dang_nhap NVARCHAR(100) NOT NULL UNIQUE,
  mat_khau_hash NVARCHAR(200) NOT NULL,
  ho_ten NVARCHAR(200) NOT NULL,
  vai_tro VARCHAR(30) NOT NULL REFERENCES dbo.sys_vai_tro(ma) CHECK (vai_tro NOT IN ('CONG_THANH_TOAN','EMAIL_SMS')),
  so_lan_sai INT NOT NULL DEFAULT 0,
  khoa_den DATETIME NULL,
  is_deleted BIT DEFAULT 0,
  created_time DATETIME DEFAULT GETDATE(),
  created_user_id NVARCHAR(36),
  last_modified_times DATETIME DEFAULT GETDATE(),
  last_modified_user_id NVARCHAR(36)
);
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_select_by_ten @ten_dang_nhap NVARCHAR(100) AS
  SELECT id, ten_dang_nhap, mat_khau_hash, ho_ten, vai_tro,
         CAST(CASE WHEN khoa_den > GETDATE() THEN 1 ELSE 0 END AS BIT) AS dang_khoa
  FROM dbo.TaiKhoan WHERE ten_dang_nhap = @ten_dang_nhap AND ISNULL(is_deleted, 0) = 0;
GO
-- Sai 5 lần liên tiếp thì khóa 15 phút; một câu UPDATE để không lệch khi gửi đồng thời
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_ghi_dang_nhap @id INT, @thanh_cong BIT AS
  UPDATE dbo.TaiKhoan SET
    so_lan_sai = CASE WHEN @thanh_cong = 1 OR so_lan_sai >= 4 THEN 0 ELSE so_lan_sai + 1 END,
    khoa_den = CASE WHEN @thanh_cong = 0 AND so_lan_sai >= 4 THEN DATEADD(MINUTE, 15, GETDATE()) ELSE NULL END
  WHERE id = @id;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_tao_quan_tri @mat_khau_hash NVARCHAR(200) AS
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE ten_dang_nhap = N'admin')
    INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten, vai_tro) VALUES (N'admin', @mat_khau_hash, N'Quản trị viên', 'QUAN_TRI');
