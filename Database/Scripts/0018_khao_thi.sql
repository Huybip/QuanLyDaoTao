-- Ca thi mặc định (sửa theo quy định của trường) và tỷ lệ chỗ ngồi dùng khi thi
CREATE TABLE dbo.sys_ca_thi (ca INT PRIMARY KEY, gio_bat_dau VARCHAR(5) NOT NULL, thoi_luong_phut INT NOT NULL);
INSERT dbo.sys_ca_thi VALUES (1, '07:00', 90), (2, '09:30', 90), (3, '13:00', 90), (4, '15:30', 90);
INSERT dbo.sys_cau_hinh_hoc_vu VALUES ('suc_chua_thi_phan_tram', 50, N'Số thí sinh tối đa mỗi phòng thi bằng tỷ lệ phần trăm này của sức chứa phòng (xếp cách chỗ ngồi)');
-- Mỗi lớp học phần có một lịch thi cuối kỳ; lịch thi chia ra các phòng thi; mỗi sinh viên đã đăng ký có một chỗ ở một phòng thi
CREATE TABLE dbo.LichThi (id INT IDENTITY(1,1) PRIMARY KEY, lop_id INT NOT NULL UNIQUE REFERENCES dbo.LopHocPhan(id), ngay_thi DATE NOT NULL,
  ca_thi INT NOT NULL REFERENCES dbo.sys_ca_thi(ca), hinh_thuc NVARCHAR(50) NOT NULL, trang_thai VARCHAR(8) NOT NULL DEFAULT 'NHAP' CHECK (trang_thai IN ('NHAP','CONG_BO')),
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
CREATE TABLE dbo.PhongThi (id INT IDENTITY(1,1) PRIMARY KEY, lich_thi_id INT NOT NULL REFERENCES dbo.LichThi(id), phong_id INT NOT NULL REFERENCES dbo.PhongHoc(id),
  so_thi_sinh_toi_da INT NOT NULL, UNIQUE (lich_thi_id, phong_id));
CREATE TABLE dbo.ThiSinh (id INT IDENTITY(1,1) PRIMARY KEY, phong_thi_id INT NOT NULL REFERENCES dbo.PhongThi(id), dang_ky_id INT NOT NULL UNIQUE REFERENCES dbo.DangKyHocPhan(id), so_bao_danh INT NOT NULL);
-- KHAO_THI (xem) cấp thêm cho người cần xem lịch thi; KHAO_THI_SUA: xếp lịch, xếp phòng, công bố
INSERT dbo.sys_chuc_nang VALUES ('KHAO_THI_SUA', N'Khảo thí: xếp lịch thi, phòng thi, công bố', 33, 0, 0);
INSERT dbo.sys_quyen VALUES ('KHAO_THI','KHAO_THI_SUA'), ('QUAN_TRI','KHAO_THI_SUA'), ('SINH_VIEN','KHAO_THI'), ('GIANG_VIEN','KHAO_THI'),
  ('PHONG_DAO_TAO','KHAO_THI'), ('KHOA','KHAO_THI'), ('BO_MON','KHAO_THI');
GO
-- Phạm vi: Quản trị, Phòng đào tạo, Khảo thí thấy toàn trường; Khoa và Bộ môn theo đơn vị.
-- Người không có quyền xếp lịch chỉ thấy lịch đã công bố: sinh viên lớp mình đã đăng ký, giảng viên lớp mình dạy.
CREATE PROCEDURE dbo.LichThi_select_all @tk INT, @quan_ly BIT AS
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  SELECT t.id, t.lop_id, l.ma AS ma_lop, h.ten, l.hoc_ky, t.ngay_thi, t.ca_thi, c.gio_bat_dau, c.thoi_luong_phut, t.hinh_thuc, t.trang_thai,
    (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = l.id AND huy_time IS NULL) AS si_so,
    (SELECT COUNT(*) FROM dbo.PhongThi WHERE lich_thi_id = t.id) AS so_phong,
    (SELECT COUNT(*) FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = t.id) AS so_xep,
    (SELECT STRING_AGG(ph.ma, N', ') FROM dbo.PhongThi p JOIN dbo.PhongHoc ph ON ph.id = p.phong_id WHERE p.lich_thi_id = t.id) AS phong,
    mine.ma_phong AS phong_cua_toi, mine.so_bao_danh
  FROM dbo.LichThi t JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.sys_ca_thi c ON c.ca = t.ca_thi
  OUTER APPLY (SELECT TOP (1) ph.ma AS ma_phong, ts.so_bao_danh FROM dbo.DangKyHocPhan k JOIN dbo.ThiSinh ts ON ts.dang_ky_id = k.id
               JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id JOIN dbo.PhongHoc ph ON ph.id = p.phong_id
               WHERE k.lop_id = l.id AND k.sinh_vien_id = @tk AND k.huy_time IS NULL AND t.trang_thai = 'CONG_BO') mine
  WHERE t.is_deleted = 0 AND l.is_deleted = 0 AND (@quan_ly = 1 OR t.trang_thai = 'CONG_BO')
    AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
         OR (@quan_ly = 0 AND (l.giang_vien_id = @tk OR EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k WHERE k.lop_id = l.id AND k.sinh_vien_id = @tk AND k.huy_time IS NULL))))
  ORDER BY t.ngay_thi, t.ca_thi, l.ma;
GO
-- Danh sách thí sinh: chỉ người quản lý, giảng viên của lớp và người trong phạm vi đơn vị (không phải sinh viên)
CREATE PROCEDURE dbo.LichThi_thi_sinh @id INT, @tk INT, @quan_ly BIT AS
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  SELECT ts.so_bao_danh, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, ph.ma AS phong
  FROM dbo.LichThi t JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  JOIN dbo.PhongThi p ON p.lich_thi_id = t.id JOIN dbo.PhongHoc ph ON ph.id = p.phong_id JOIN dbo.ThiSinh ts ON ts.phong_thi_id = p.id
  JOIN dbo.DangKyHocPhan k ON k.id = ts.dang_ky_id JOIN dbo.TaiKhoan u ON u.id = k.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id
  WHERE t.id = @id AND t.is_deleted = 0 AND (@quan_ly = 1 OR t.trang_thai = 'CONG_BO')
    AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk)
  ORDER BY ts.so_bao_danh;
GO
CREATE PROCEDURE dbo.LichThi_lua_chon @tk INT AS
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  DECLARE @pct DECIMAL(5,2) = (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'suc_chua_thi_phan_tram');
  SELECT 'LOP' AS nhom, l.id, CONCAT(l.ma, N' - ', h.ten, N' (', l.hoc_ky, N')') AS ten
  FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE l.is_deleted = 0 AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))) AND NOT EXISTS (SELECT 1 FROM dbo.LichThi t WHERE t.lop_id = l.id AND t.is_deleted = 0)
  UNION ALL SELECT 'PHONG', id, CONCAT(ma, N' (', suc_chua, N' chỗ, thi tối đa ', CAST(FLOOR(suc_chua * @pct / 100) AS INT), N')') FROM dbo.PhongHoc WHERE is_deleted = 0
  UNION ALL SELECT 'CA', ca, CONCAT(N'Ca ', ca, N' - ', gio_bat_dau, N' (', thoi_luong_phut, N' phút)') FROM dbo.sys_ca_thi;
GO
-- id; -1 có sinh viên trùng giờ thi, -2 không hợp lệ hoặc ngoài phạm vi, -4 đã công bố, -6 lớp đã có lịch thi, -7 hệ thống bận
CREATE PROCEDURE dbo.LichThi_luu @id INT, @lop INT, @ngay DATE, @ca INT, @hinh_thuc NVARCHAR(50), @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  DECLARE @r INT, @tt VARCHAR(8), @ngay_cu DATE, @ca_cu INT;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'LichThi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; RETURN -7; END
  IF NOT EXISTS (SELECT 1 FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @lop AND l.is_deleted = 0 AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))))
     OR NOT EXISTS (SELECT 1 FROM dbo.sys_ca_thi WHERE ca = @ca) BEGIN ROLLBACK; RETURN -2; END
  IF @id > 0
  BEGIN
    SELECT @tt = trang_thai, @ngay_cu = ngay_thi, @ca_cu = ca_thi FROM dbo.LichThi WHERE id = @id AND lop_id = @lop AND is_deleted = 0;
    IF @tt IS NULL BEGIN ROLLBACK; RETURN -2; END
    IF @tt = 'CONG_BO' BEGIN ROLLBACK; RETURN -4; END
  END
  IF EXISTS (SELECT 1 FROM dbo.LichThi WHERE lop_id = @lop AND id <> @id AND is_deleted = 0) BEGIN ROLLBACK; RETURN -6; END
  IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan a JOIN dbo.DangKyHocPhan b ON b.sinh_vien_id = a.sinh_vien_id AND b.huy_time IS NULL AND b.lop_id <> @lop
             JOIN dbo.LichThi t2 ON t2.lop_id = b.lop_id AND t2.is_deleted = 0 AND t2.ngay_thi = @ngay AND t2.ca_thi = @ca WHERE a.lop_id = @lop AND a.huy_time IS NULL)
  BEGIN ROLLBACK; RETURN -1; END
  IF @id = 0 BEGIN INSERT dbo.LichThi (lop_id, ngay_thi, ca_thi, hinh_thuc, created_user_id) VALUES (@lop, @ngay, @ca, @hinh_thuc, @tk); SET @id = SCOPE_IDENTITY(); END
  ELSE
  BEGIN
    UPDATE dbo.LichThi SET ngay_thi = @ngay, ca_thi = @ca, hinh_thuc = @hinh_thuc, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
    IF @ngay <> @ngay_cu OR @ca <> @ca_cu -- đổi giờ thi thì phải xếp phòng lại
    BEGIN
      DELETE ts FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = @id;
      DELETE FROM dbo.PhongThi WHERE lich_thi_id = @id;
    END
  END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_LICH_THI', @id, CONCAT(N'lop=', @lop, N' ', CONVERT(VARCHAR(10), @ngay, 23), N' ca ', @ca));
  COMMIT;
  RETURN @id;
GO
-- 1 được; -2 không hợp lệ/ngoài phạm vi; -3 không đủ chỗ; -4 đã công bố; -7 bận; -8 có phòng đã dùng cho lịch thi khác cùng ngày, ca
-- Điền phòng theo thứ tự sức chứa giảm dần; sinh viên xếp theo mã sinh viên, số báo danh đánh liên tục từ 1
CREATE PROCEDURE dbo.LichThi_xep_phong @id INT, @phong NVARCHAR(500), @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  DECLARE @r INT, @lop INT, @ngay DATE, @ca INT, @tt VARCHAR(8), @n INT, @pct DECIMAL(5,2) = (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'suc_chua_thi_phan_tram');
  DECLARE @ph TABLE (stt INT PRIMARY KEY, phong_id INT, cap INT, dau INT, cuoi INT);
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'LichThi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; RETURN -7; END
  SELECT @lop = t.lop_id, @ngay = t.ngay_thi, @ca = t.ca_thi, @tt = t.trang_thai
  FROM dbo.LichThi t JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE t.id = @id AND t.is_deleted = 0 AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)));
  IF @lop IS NULL BEGIN ROLLBACK; RETURN -2; END
  IF @tt = 'CONG_BO' BEGIN ROLLBACK; RETURN -4; END
  INSERT @ph (stt, phong_id, cap)
  SELECT ROW_NUMBER() OVER (ORDER BY p.suc_chua DESC, p.ma), p.id, CAST(FLOOR(p.suc_chua * @pct / 100) AS INT)
  FROM dbo.PhongHoc p WHERE p.is_deleted = 0 AND p.id IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@phong, ','));
  IF EXISTS (SELECT 1 FROM @ph x JOIN dbo.PhongThi pt ON pt.phong_id = x.phong_id JOIN dbo.LichThi t2 ON t2.id = pt.lich_thi_id AND t2.id <> @id AND t2.is_deleted = 0 AND t2.ngay_thi = @ngay AND t2.ca_thi = @ca)
  BEGIN ROLLBACK; RETURN -8; END
  UPDATE p SET dau = x.c - p.cap + 1, cuoi = x.c FROM @ph p JOIN (SELECT stt, SUM(cap) OVER (ORDER BY stt ROWS UNBOUNDED PRECEDING) AS c FROM @ph) x ON x.stt = p.stt;
  SELECT @n = COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL;
  IF @n = 0 OR @n > (SELECT ISNULL(SUM(cap), 0) FROM @ph) BEGIN ROLLBACK; RETURN -3; END
  DELETE ts FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = @id;
  DELETE FROM dbo.PhongThi WHERE lich_thi_id = @id;
  INSERT dbo.PhongThi (lich_thi_id, phong_id, so_thi_sinh_toi_da) SELECT @id, phong_id, cap FROM @ph WHERE dau <= @n AND cap > 0;
  INSERT dbo.ThiSinh (phong_thi_id, dang_ky_id, so_bao_danh)
  SELECT pt.id, s.dang_ky_id, s.n
  FROM (SELECT k.id AS dang_ky_id, ROW_NUMBER() OVER (ORDER BY COALESCE(sv.ma_sv, u.ten_dang_nhap)) AS n
        FROM dbo.DangKyHocPhan k JOIN dbo.TaiKhoan u ON u.id = k.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id
        WHERE k.lop_id = @lop AND k.huy_time IS NULL) s
  JOIN @ph x ON s.n BETWEEN x.dau AND x.cuoi JOIN dbo.PhongThi pt ON pt.lich_thi_id = @id AND pt.phong_id = x.phong_id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'XEP_PHONG_THI', @id, CONCAT(@n, N' thí sinh'));
  COMMIT;
  RETURN 1;
GO
-- Công bố chỉ khi mọi sinh viên đã đăng ký đều có chỗ thi; -2 không hợp lệ, -3 chưa xếp đủ
CREATE PROCEDURE dbo.LichThi_cong_bo @id INT, @bo BIT, @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  DECLARE @lop INT;
  BEGIN TRAN;
  SELECT @lop = t.lop_id FROM dbo.LichThi t WITH (UPDLOCK) JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE t.id = @id AND t.is_deleted = 0 AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)));
  IF @lop IS NULL BEGIN ROLLBACK; RETURN -2; END
  IF @bo = 1 AND ((SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL) = 0
     OR (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL)
        <> (SELECT COUNT(*) FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = @id)) BEGIN ROLLBACK; RETURN -3; END
  UPDATE dbo.LichThi SET trang_thai = CASE WHEN @bo = 1 THEN 'CONG_BO' ELSE 'NHAP' END, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, CASE WHEN @bo = 1 THEN 'CONG_BO_LICH_THI' ELSE 'HUY_CONG_BO_LICH_THI' END, @id);
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.LichThi_delete @id INT, @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  BEGIN TRAN;
  IF NOT EXISTS (SELECT 1 FROM dbo.LichThi t WITH (UPDLOCK) JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
                 WHERE t.id = @id AND t.is_deleted = 0 AND t.trang_thai = 'NHAP' AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)))) BEGIN ROLLBACK; RETURN -2; END
  DELETE ts FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = @id;
  DELETE FROM dbo.PhongThi WHERE lich_thi_id = @id;
  DELETE FROM dbo.LichThi WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'XOA_LICH_THI', @id);
  COMMIT;
  RETURN 1;
