-- Chương trình theo khóa tuyển sinh (khoa_hoc = 0: áp dụng cho khóa chưa có chương trình riêng) và nhóm tự chọn
IF OBJECT_ID('dbo.NhomTuChon', 'U') IS NULL
BEGIN
  CREATE TABLE dbo.NhomTuChon (id INT IDENTITY(1,1) PRIMARY KEY, nganh_id INT NOT NULL REFERENCES dbo.Nganh(id), khoa_hoc INT NOT NULL, ten NVARCHAR(100) NOT NULL,
    so_mon_toi_thieu INT NOT NULL CHECK (so_mon_toi_thieu BETWEEN 0 AND 50), tin_chi_toi_thieu INT NOT NULL CHECK (tin_chi_toi_thieu BETWEEN 0 AND 200), UNIQUE (nganh_id, khoa_hoc, ten));
END;
GO
IF COL_LENGTH('dbo.ChuongTrinhHocPhan', 'khoa_hoc') IS NULL
BEGIN
  DECLARE @pk SYSNAME = (SELECT name FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.ChuongTrinhHocPhan') AND type = 'PK');
  IF @pk IS NOT NULL EXEC (N'ALTER TABLE dbo.ChuongTrinhHocPhan DROP CONSTRAINT ' + @pk);
  ALTER TABLE dbo.ChuongTrinhHocPhan ADD khoa_hoc INT NOT NULL CONSTRAINT DF_CTHP_khoa DEFAULT 0;
END;
GO
IF COL_LENGTH('dbo.ChuongTrinhHocPhan', 'nhom_id') IS NULL
  ALTER TABLE dbo.ChuongTrinhHocPhan ADD nhom_id INT NULL REFERENCES dbo.NhomTuChon(id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.ChuongTrinhHocPhan') AND type = 'PK' AND name = 'PK_CTHP')
BEGIN
  DECLARE @pk2 SYSNAME = (SELECT name FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.ChuongTrinhHocPhan') AND type = 'PK');
  IF @pk2 IS NOT NULL EXEC (N'ALTER TABLE dbo.ChuongTrinhHocPhan DROP CONSTRAINT ' + @pk2);
  ALTER TABLE dbo.ChuongTrinhHocPhan ADD CONSTRAINT PK_CTHP PRIMARY KEY (nganh_id, khoa_hoc, hoc_phan_id);
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_khoa_ctdt (@nganh INT, @khoa INT) RETURNS TABLE AS RETURN
SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = @nganh AND khoa_hoc = @khoa) THEN @khoa ELSE 0 END AS khoa;
GO
CREATE OR ALTER PROCEDURE dbo.CTDT_select @nganh INT, @khoa_hoc INT, @tk INT AS
  SELECT c.hoc_phan_id, hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, c.nhom_id, nh.ten AS nhom, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(p.ma, N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id LEFT JOIN dbo.NhomTuChon nh ON nh.id = c.nhom_id
  WHERE c.nganh_id = @nganh AND c.khoa_hoc = @khoa_hoc AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
-- 1 được; -2 ngoài phạm vi, học phần chưa duyệt, hoặc nhóm không thuộc chương trình này (chỉ học phần tự chọn mới có nhóm)
CREATE OR ALTER PROCEDURE dbo.CTDT_luu @nganh INT, @hoc_phan INT, @loai VARCHAR(8), @hoc_ky INT, @tk INT, @khoa_hoc INT = 0, @nhom INT = NULL AS
  SET XACT_ABORT ON;
  IF @loai NOT IN ('BAT_BUOC','TU_CHON') OR @khoa_hoc NOT BETWEEN 0 AND 99 OR (@hoc_ky IS NOT NULL AND @hoc_ky NOT BETWEEN 1 AND 16) RETURN -2;
  IF NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) OR NOT EXISTS (SELECT 1 FROM dbo.HocPhan WHERE id = @hoc_phan AND is_deleted = 0 AND trang_thai = 'DA_DUYET') RETURN -2;
  IF @nhom IS NOT NULL AND (@loai <> 'TU_CHON' OR NOT EXISTS (SELECT 1 FROM dbo.NhomTuChon WHERE id = @nhom AND nganh_id = @nganh AND khoa_hoc = @khoa_hoc)) RETURN -2;
  BEGIN TRAN;
  UPDATE dbo.ChuongTrinhHocPhan SET loai = @loai, hoc_ky_goi_y = @hoc_ky, nhom_id = @nhom WHERE nganh_id = @nganh AND khoa_hoc = @khoa_hoc AND hoc_phan_id = @hoc_phan;
  IF @@ROWCOUNT = 0 INSERT dbo.ChuongTrinhHocPhan (nganh_id, khoa_hoc, hoc_phan_id, loai, hoc_ky_goi_y, nhom_id) VALUES (@nganh, @khoa_hoc, @hoc_phan, @loai, @hoc_ky, @nhom);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_CTDT', @nganh, CONCAT(N'khoa=', @khoa_hoc, N' hoc_phan=', @hoc_phan, N' ', @loai));
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.CTDT_xoa @nganh INT, @hoc_phan INT, @tk INT, @khoa_hoc INT = 0 AS
  IF NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) RETURN -2;
  DELETE FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = @nganh AND khoa_hoc = @khoa_hoc AND hoc_phan_id = @hoc_phan;
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'XOA_CTDT', @nganh, CONCAT(N'khoa=', @khoa_hoc, N' hoc_phan=', @hoc_phan));
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.NhomTuChon_select @nganh INT, @khoa_hoc INT, @tk INT AS
  SELECT g.id, g.ten, g.so_mon_toi_thieu, g.tin_chi_toi_thieu FROM dbo.NhomTuChon g JOIN dbo.Nganh n ON n.id = g.nganh_id
  WHERE g.nganh_id = @nganh AND g.khoa_hoc = @khoa_hoc AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY g.ten;
GO
CREATE OR ALTER PROCEDURE dbo.NhomTuChon_luu @nganh INT, @khoa_hoc INT, @ten NVARCHAR(100), @so_mon INT, @tin_chi INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @khoa_hoc NOT BETWEEN 0 AND 99 OR @so_mon NOT BETWEEN 0 AND 50 OR @tin_chi NOT BETWEEN 0 AND 200 OR NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) RETURN -2;
  BEGIN TRAN;
  UPDATE dbo.NhomTuChon SET so_mon_toi_thieu = @so_mon, tin_chi_toi_thieu = @tin_chi WHERE nganh_id = @nganh AND khoa_hoc = @khoa_hoc AND ten = @ten;
  IF @@ROWCOUNT = 0 INSERT dbo.NhomTuChon (nganh_id, khoa_hoc, ten, so_mon_toi_thieu, tin_chi_toi_thieu) VALUES (@nganh, @khoa_hoc, @ten, @so_mon, @tin_chi);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_NHOM_TU_CHON', @nganh, @ten);
  COMMIT;
  RETURN 1;
GO
-- Xóa nhóm: học phần trong nhóm vẫn là tự chọn, chỉ không còn thuộc nhóm
CREATE OR ALTER PROCEDURE dbo.NhomTuChon_xoa @id INT, @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @nganh INT = (SELECT nganh_id FROM dbo.NhomTuChon WHERE id = @id);
  IF @nganh IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) RETURN -2;
  BEGIN TRAN;
  UPDATE dbo.ChuongTrinhHocPhan SET nhom_id = NULL WHERE nhom_id = @id;
  DELETE FROM dbo.NhomTuChon WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'XOA_NHOM_TU_CHON', @nganh);
  COMMIT;
  RETURN 1;
GO
-- Sao chép chương trình và nhóm sang khóa mới; -4 khóa đích đã có dữ liệu hoặc khóa nguồn trống
CREATE OR ALTER PROCEDURE dbo.CTDT_sao_chep @nganh INT, @tu_khoa INT, @den_khoa INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @den_khoa NOT BETWEEN 0 AND 99 OR NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))) RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WITH (UPDLOCK, HOLDLOCK) WHERE nganh_id = @nganh AND khoa_hoc = @den_khoa)
     OR EXISTS (SELECT 1 FROM dbo.NhomTuChon WHERE nganh_id = @nganh AND khoa_hoc = @den_khoa)
     OR NOT EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = @nganh AND khoa_hoc = @tu_khoa) BEGIN ROLLBACK; RETURN -4; END
  INSERT dbo.NhomTuChon (nganh_id, khoa_hoc, ten, so_mon_toi_thieu, tin_chi_toi_thieu)
  SELECT nganh_id, @den_khoa, ten, so_mon_toi_thieu, tin_chi_toi_thieu FROM dbo.NhomTuChon WHERE nganh_id = @nganh AND khoa_hoc = @tu_khoa;
  INSERT dbo.ChuongTrinhHocPhan (nganh_id, khoa_hoc, hoc_phan_id, loai, hoc_ky_goi_y, nhom_id)
  SELECT c.nganh_id, @den_khoa, c.hoc_phan_id, c.loai, c.hoc_ky_goi_y, moi.id FROM dbo.ChuongTrinhHocPhan c
  LEFT JOIN dbo.NhomTuChon cu ON cu.id = c.nhom_id LEFT JOIN dbo.NhomTuChon moi ON moi.nganh_id = @nganh AND moi.khoa_hoc = @den_khoa AND moi.ten = cu.ten
  WHERE c.nganh_id = @nganh AND c.khoa_hoc = @tu_khoa;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'SAO_CHEP_CTDT', @nganh, CONCAT(@tu_khoa, N' -> ', @den_khoa));
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.CTDT_tien_do @ma_sv NVARCHAR(20), @tk INT AS
  DECLARE @sv INT, @nganh INT, @khoa INT;
  SELECT @sv = sv.tai_khoan_id, @nganh = l.nganh_id, @khoa = l.khoa_hoc FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE (@ma_sv IS NULL AND sv.tai_khoan_id = @tk)
     OR (@ma_sv IS NOT NULL AND sv.ma_sv = @ma_sv AND (n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk));
  SELECT @khoa = khoa FROM dbo.fn_khoa_ctdt(@nganh, @khoa);
  SELECT nh.ten AS nhom, nh.so_mon_toi_thieu, nh.tin_chi_toi_thieu AS tin_chi_nhom, hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, n.ten AS ten_nganh, n.tin_chi_toi_thieu, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(p.ma, N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet,
    best.tong_ket, best.chu,
    CASE WHEN best.he4 >= 1 THEN 'DA_DAT' WHEN best.he4 IS NOT NULL THEN 'KHONG_DAT' WHEN dk.hoc_phan_id IS NOT NULL THEN 'DANG_HOC' ELSE 'CHUA_HOC' END AS trang_thai,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet t WHERE t.hoc_phan_id = c.hoc_phan_id
      AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = t.tien_quyet_id AND r.he4 >= 1)) THEN 0 ELSE 1 END AS BIT) AS du_tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id LEFT JOIN dbo.NhomTuChon nh ON nh.id = c.nhom_id
  OUTER APPLY (SELECT TOP (1) r.tong_ket, r.he4, q.chu FROM dbo.v_ket_qua_hoc_phan r
               OUTER APPLY (SELECT TOP (1) chu FROM dbo.sys_quy_doi_diem WHERE r.tong_ket >= tu ORDER BY tu DESC) q
               WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = c.hoc_phan_id ORDER BY r.he4 DESC, r.hoc_ky DESC) best
  OUTER APPLY (SELECT TOP (1) l.hoc_phan_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
               WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = c.hoc_phan_id AND l.trang_thai_diem <> 'DA_DUYET') dk
  WHERE c.nganh_id = @nganh AND c.khoa_hoc = @khoa ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
CREATE OR ALTER FUNCTION dbo.fn_xet_tot_nghiep () RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_tl, r.tc_tl, r.tc_f_ton, r.tc_hoc_lai, r.tin_chi_toi_thieu, r.so_nam_chuan, r.tong_no, r.ngoai_ngu, r.tin_hoc,
  CASE WHEN r.tc_hoc_lai * 100.0 > r.tin_chi_toi_thieu * r.nguong_hoc_lai AND x.ten IN (N'Xuất sắc', N'Giỏi') THEN CASE WHEN x.ten = N'Xuất sắc' THEN N'Giỏi' ELSE N'Khá' END ELSE x.ten END AS xep_loai,
  f.du_dieu_kien, CAST(CASE WHEN r.so_hoc_ky <= r.so_nam_chuan * 2 THEN 1 ELSE 0 END AS BIT) AS dung_han,
  CONCAT(CASE WHEN r.tc_tl < r.tin_chi_toi_thieu THEN CONCAT(N'Thiếu tín chỉ (', r.tc_tl, N'/', r.tin_chi_toi_thieu, N'). ') END,
         CASE WHEN r.gpa_tl IS NULL OR r.gpa_tl < r.nguong_gpa THEN N'Điểm TB tích lũy chưa đạt. ' END,
         CASE WHEN r.co_ctdt = 0 AND r.tc_f_ton > r.nguong_f THEN N'Còn học phần điểm F. ' END,
         CASE WHEN r.nguong_het_no = 1 AND r.tong_no > 0 THEN CONCAT(N'Còn nợ học phí ', FORMAT(r.tong_no, 'N0', 'vi-VN'), N' đ. ') END,
         CASE WHEN r.nguong_chuan = 1 AND r.ngoai_ngu = 0 THEN N'Chưa đạt chuẩn ngoại ngữ. ' END,
         CASE WHEN r.nguong_chuan = 1 AND r.tin_hoc = 0 THEN N'Chưa đạt chuẩn tin học. ' END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.bb_thieu > 0 THEN CONCAT(N'Thiếu ', r.bb_thieu, N' học phần bắt buộc. ') END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.tc_tu_chon < r.tin_chi_tu_chon_toi_thieu THEN CONCAT(N'Thiếu tín chỉ tự chọn (', r.tc_tu_chon, N'/', r.tin_chi_tu_chon_toi_thieu, N'). ') END,
         CASE WHEN r.nguong_ctdt = 1 AND r.nhom_thieu > 0 THEN CONCAT(N'Chưa đủ ', r.nhom_thieu, N' nhóm tự chọn. ') END) AS ly_do
FROM (
  SELECT sv.tai_khoan_id AS sinh_vien_id, ISNULL(nk.so_hoc_ky, 0) AS so_hoc_ky, tl.gpa_tl, ISNULL(tl.tc_tl, 0) AS tc_tl, ISNULL(tl.tc_f_ton, 0) AS tc_f_ton, ISNULL(hl.tc_hoc_lai, 0) AS tc_hoc_lai,
    n.tin_chi_toi_thieu, n.so_nam_chuan, ISNULL(dn.tong_no, 0) AS tong_no, ISNULL(cd.ngoai_ngu, 0) AS ngoai_ngu, ISNULL(cd.tin_hoc, 0) AS tin_hoc,
    ISNULL(ct.bb_thieu, 0) AS bb_thieu, ISNULL(nt.nhom_thieu, 0) AS nhom_thieu, ISNULL(ct.tc_tu_chon, 0) AS tc_tu_chon, n.tin_chi_tu_chon_toi_thieu,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = n.id AND khoa_hoc IN (0, l.khoa_hoc)) THEN 1 ELSE 0 END AS BIT) AS co_ctdt,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_gpa_toi_thieu') AS nguong_gpa,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_f_ton_toi_da') AS nguong_f,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_het_no') AS nguong_het_no,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_chuan_dau_ra') AS nguong_chuan,
    CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh q WHERE q.khoa_hoc = l.khoa_hoc AND q.quy_che = 'TT56') THEN 10 ELSE 5 END AS nguong_hoc_lai,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_yeu_cau_ctdt') AS nguong_ctdt
  FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  LEFT JOIN (SELECT x.sinh_vien_id, CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
               SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END) AS tc_tl, SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END) AS tc_f_ton
             FROM (SELECT sinh_vien_id, he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY sinh_vien_id, hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn FROM dbo.v_ket_qua_hoc_phan) x
             WHERE x.rn = 1 GROUP BY x.sinh_vien_id) tl ON tl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, COUNT(DISTINCT hoc_ky) AS so_hoc_ky FROM dbo.v_ket_qua_hoc_phan GROUP BY sinh_vien_id) nk ON nk.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(so_tin_chi) AS tc_hoc_lai FROM (SELECT sinh_vien_id, hoc_phan_id, MAX(so_tin_chi) AS so_tin_chi FROM dbo.v_ket_qua_hoc_phan
             GROUP BY sinh_vien_id, hoc_phan_id HAVING COUNT(*) >= 2 AND MIN(he4) < 1) y GROUP BY sinh_vien_id) hl ON hl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(con_no) AS tong_no FROM dbo.v_hoc_phi GROUP BY sinh_vien_id) dn ON dn.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN dbo.ChuanDauRa cd ON cd.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT s2.tai_khoan_id AS sv, SUM(CASE WHEN c.loai = 'BAT_BUOC' AND d.hoc_phan_id IS NULL THEN 1 ELSE 0 END) AS bb_thieu,
               SUM(CASE WHEN c.loai = 'TU_CHON' AND d.hoc_phan_id IS NOT NULL THEN hp.so_tin_chi ELSE 0 END) AS tc_tu_chon
             FROM dbo.SinhVien s2 JOIN dbo.LopHanhChinh l2 ON l2.id = s2.lop_hanh_chinh_id CROSS APPLY dbo.fn_khoa_ctdt(l2.nganh_id, l2.khoa_hoc) k2 JOIN dbo.ChuongTrinhHocPhan c ON c.nganh_id = l2.nganh_id AND c.khoa_hoc = k2.khoa JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
             LEFT JOIN (SELECT DISTINCT sinh_vien_id, hoc_phan_id FROM dbo.v_ket_qua_hoc_phan WHERE he4 >= 1) d ON d.sinh_vien_id = s2.tai_khoan_id AND d.hoc_phan_id = c.hoc_phan_id
             WHERE s2.trang_thai = 'DANG_HOC' GROUP BY s2.tai_khoan_id) ct ON ct.sv = sv.tai_khoan_id
  LEFT JOIN (SELECT s3.tai_khoan_id AS sv, COUNT(*) AS nhom_thieu
             FROM dbo.SinhVien s3 JOIN dbo.LopHanhChinh l3 ON l3.id = s3.lop_hanh_chinh_id CROSS APPLY dbo.fn_khoa_ctdt(l3.nganh_id, l3.khoa_hoc) k3
             JOIN dbo.NhomTuChon nh ON nh.nganh_id = l3.nganh_id AND nh.khoa_hoc = k3.khoa
             WHERE s3.trang_thai = 'DANG_HOC' AND EXISTS (SELECT 1 FROM (SELECT COUNT(*) AS so, ISNULL(SUM(hp.so_tin_chi), 0) AS tc
                 FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
                 WHERE c.nhom_id = nh.id AND EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = s3.tai_khoan_id AND r.hoc_phan_id = c.hoc_phan_id AND r.he4 >= 1)) d
               WHERE d.so < nh.so_mon_toi_thieu OR d.tc < nh.tin_chi_toi_thieu)
             GROUP BY s3.tai_khoan_id) nt ON nt.sv = sv.tai_khoan_id
  WHERE sv.trang_thai = 'DANG_HOC'
) r
OUTER APPLY (SELECT TOP (1) ten FROM dbo.sys_xep_loai_hoc_luc WHERE r.gpa_tl >= tu ORDER BY tu DESC) x
CROSS APPLY (SELECT CAST(CASE WHEN r.tc_tl >= r.tin_chi_toi_thieu AND r.gpa_tl >= r.nguong_gpa AND (r.co_ctdt = 1 OR r.tc_f_ton <= r.nguong_f)
  AND (r.nguong_het_no = 0 OR r.tong_no <= 0) AND (r.nguong_chuan = 0 OR (r.ngoai_ngu = 1 AND r.tin_hoc = 1))
  AND (r.nguong_ctdt = 0 OR r.co_ctdt = 0 OR (r.bb_thieu = 0 AND r.tc_tu_chon >= r.tin_chi_tu_chon_toi_thieu))
  AND (r.nguong_ctdt = 0 OR r.nhom_thieu = 0) THEN 1 ELSE 0 END AS BIT) AS du_dieu_kien) f;
