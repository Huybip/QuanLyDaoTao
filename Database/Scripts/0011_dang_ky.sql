CREATE TABLE dbo.DotDangKy (id INT IDENTITY(1,1) PRIMARY KEY, hoc_ky VARCHAR(20) NOT NULL, tu_ngay DATETIME NOT NULL, den_ngay DATETIME NOT NULL, tin_chi_toi_da INT NOT NULL,
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36),
  CHECK (den_ngay > tu_ngay), CHECK (tin_chi_toi_da BETWEEN 1 AND 50));
CREATE TABLE dbo.DangKyHocPhan (id INT IDENTITY(1,1) PRIMARY KEY, sinh_vien_id INT NOT NULL REFERENCES dbo.TaiKhoan(id),
  lop_id INT NOT NULL REFERENCES dbo.LopHocPhan(id), created_time DATETIME NOT NULL DEFAULT GETDATE(), huy_time DATETIME NULL);
INSERT dbo.sys_chuc_nang VALUES ('DANG_KY',N'Đăng ký tín chỉ',7,0,0), ('DOT_DK',N'Đợt đăng ký',7,0,0), ('DOT_DK_SUA',N'Đợt đăng ký: thêm, sửa',26,0,0);
INSERT dbo.sys_quyen VALUES ('SINH_VIEN','DANG_KY'), ('PHONG_DAO_TAO','DOT_DK'), ('PHONG_DAO_TAO','DOT_DK_SUA'), ('QUAN_TRI','DOT_DK'), ('QUAN_TRI','DOT_DK_SUA');
GO
CREATE UNIQUE INDEX UX_DangKy ON dbo.DangKyHocPhan (sinh_vien_id, lop_id) WHERE huy_time IS NULL;
GO
-- Lớp đã có người đăng ký: không đổi học phần, học kỳ, không hạ sĩ số dưới số đã đăng ký
CREATE TRIGGER dbo.trg_LopHocPhan_bao_ve ON dbo.LopHocPhan AFTER UPDATE AS
  IF EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON d.id = i.id
    CROSS APPLY (SELECT COUNT(*) AS n FROM dbo.DangKyHocPhan WHERE lop_id = i.id AND huy_time IS NULL) c
    WHERE c.n > 0 AND (i.hoc_phan_id <> d.hoc_phan_id OR i.hoc_ky <> d.hoc_ky OR i.si_so_toi_da < c.n))
    THROW 50001, N'Lớp đã có sinh viên đăng ký, không đổi được học phần, học kỳ hoặc hạ sĩ số.', 1;
GO
CREATE PROCEDURE dbo.DotDk_select_all AS
  SELECT id, hoc_ky, tu_ngay, den_ngay, tin_chi_toi_da FROM dbo.DotDangKy WHERE is_deleted = 0 ORDER BY tu_ngay DESC;
GO
CREATE PROCEDURE dbo.DotDk_luu @id INT, @hoc_ky VARCHAR(20), @tu_ngay DATETIME, @den_ngay DATETIME, @tin_chi_toi_da INT, @nguoi INT AS
  SET XACT_ABORT ON;
  IF @den_ngay <= @tu_ngay OR @tin_chi_toi_da NOT BETWEEN 1 AND 50 RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.DotDangKy WITH (UPDLOCK, HOLDLOCK) WHERE hoc_ky = @hoc_ky AND id <> @id AND is_deleted = 0 AND tu_ngay < @den_ngay AND den_ngay > @tu_ngay)
  BEGIN ROLLBACK; RETURN -1; END
  IF @id = 0 BEGIN INSERT dbo.DotDangKy (hoc_ky, tu_ngay, den_ngay, tin_chi_toi_da, created_user_id) VALUES (@hoc_ky, @tu_ngay, @den_ngay, @tin_chi_toi_da, @nguoi); SET @id = SCOPE_IDENTITY(); END
  ELSE UPDATE dbo.DotDangKy SET hoc_ky = @hoc_ky, tu_ngay = @tu_ngay, den_ngay = @den_ngay, tin_chi_toi_da = @tin_chi_toi_da, last_modified_times = GETDATE(), last_modified_user_id = @nguoi WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'LUU_DOT_DK', @id, @hoc_ky);
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.DangKy_select_all @sv INT AS
  SELECT l.id AS lop_id, l.ma, h.ten, h.so_tin_chi, l.hoc_ky, l.si_so_toi_da,
    (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = l.id AND huy_time IS NULL) AS da_dang_ky,
    g.ho_ten AS giang_vien, CAST(CASE WHEN m.id IS NULL THEN 0 ELSE 1 END AS BIT) AS da_chon,
    CAST(CASE WHEN d.id IS NULL THEN 0 ELSE 1 END AS BIT) AS dang_mo, d.tin_chi_toi_da
  FROM dbo.LopHocPhan l
  JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  LEFT JOIN dbo.TaiKhoan g ON g.id = l.giang_vien_id
  LEFT JOIN dbo.DangKyHocPhan m ON m.lop_id = l.id AND m.sinh_vien_id = @sv AND m.huy_time IS NULL
  LEFT JOIN dbo.DotDangKy d ON d.hoc_ky = l.hoc_ky AND d.is_deleted = 0 AND GETDATE() BETWEEN d.tu_ngay AND d.den_ngay
  WHERE l.is_deleted = 0 AND (d.id IS NOT NULL OR m.id IS NOT NULL)
  ORDER BY l.hoc_ky DESC, h.ten, l.ma;
GO
-- 1 được; -1 ngoài đợt; -2 đầy; -3 đã đăng ký học phần này trong kỳ; -4 vượt tín chỉ; -5 không phải sinh viên
CREATE PROCEDURE dbo.DangKy_insert @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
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
  INSERT dbo.DangKyHocPhan (sinh_vien_id, lop_id) VALUES (@sv, @lop);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@sv, 'DANG_KY_LOP', @lop);
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.DangKy_delete @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  UPDATE k SET huy_time = GETDATE() FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
  WHERE k.sinh_vien_id = @sv AND k.lop_id = @lop AND k.huy_time IS NULL
    AND EXISTS (SELECT 1 FROM dbo.DotDangKy d WHERE d.hoc_ky = l.hoc_ky AND d.is_deleted = 0 AND GETDATE() BETWEEN d.tu_ngay AND d.den_ngay);
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -1; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@sv, 'HUY_LOP', @lop);
  COMMIT;
  RETURN 1;
