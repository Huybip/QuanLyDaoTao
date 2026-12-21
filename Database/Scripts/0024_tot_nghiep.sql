-- Điều kiện tốt nghiệp (mặc định, sửa ở bảng cấu hình và bảng ngành): đủ tín chỉ tối thiểu của ngành, điểm TB tích lũy từ 2.00 (hệ 4),
-- không còn tín chỉ F tồn đọng, hết nợ học phí, đạt chuẩn đầu ra ngoại ngữ và tin học. Tín chỉ tối thiểu và thời gian chuẩn đặt theo từng ngành.
ALTER TABLE dbo.Nganh ADD tin_chi_toi_thieu INT NOT NULL CONSTRAINT DF_Nganh_tin_chi DEFAULT 120, so_nam_chuan DECIMAL(3,1) NOT NULL CONSTRAINT DF_Nganh_so_nam DEFAULT 4;
GO
ALTER TABLE dbo.Nganh ADD CONSTRAINT CK_Nganh_yeu_cau CHECK (tin_chi_toi_thieu BETWEEN 1 AND 400 AND so_nam_chuan BETWEEN 1 AND 8);
INSERT dbo.sys_cau_hinh_hoc_vu VALUES
('tot_nghiep_gpa_toi_thieu', 2.00, N'Điểm TB tích lũy (hệ 4) tối thiểu để tốt nghiệp'),
('tot_nghiep_f_ton_toi_da', 0, N'Số tín chỉ học phần còn điểm F tối đa được phép khi tốt nghiệp'),
('tot_nghiep_het_no', 1, N'1: phải hết nợ học phí (mọi học kỳ) mới được tốt nghiệp'),
('tot_nghiep_chuan_dau_ra', 1, N'1: phải đạt chuẩn đầu ra ngoại ngữ và tin học (Phòng đào tạo xác nhận)'),
('tot_nghiep_ha_bac_hoc_lai_phan_tram', 10, N'Học lại quá tỷ lệ phần trăm này của tín chỉ chương trình thì hạ một bậc loại Xuất sắc, Giỏi');
INSERT dbo.sys_chuc_nang VALUES ('TOT_NGHIEP', N'Xét tốt nghiệp', 37, 0, 0), ('TOT_NGHIEP_SUA', N'Tốt nghiệp: công nhận, xác nhận chuẩn đầu ra, yêu cầu ngành', 38, 0, 0);
INSERT dbo.sys_quyen VALUES ('PHONG_DAO_TAO', 'TOT_NGHIEP'), ('PHONG_DAO_TAO', 'TOT_NGHIEP_SUA'), ('KHOA', 'TOT_NGHIEP'), ('QUAN_TRI', 'TOT_NGHIEP'), ('QUAN_TRI', 'TOT_NGHIEP_SUA');
-- Chuẩn đầu ra: chưa có module chứng chỉ nên Phòng đào tạo tick xác nhận thủ công
CREATE TABLE dbo.ChuanDauRa (sinh_vien_id INT PRIMARY KEY REFERENCES dbo.TaiKhoan(id), ngoai_ngu BIT NOT NULL DEFAULT 0, tin_hoc BIT NOT NULL DEFAULT 0, ghi_chu NVARCHAR(200) NULL,
  last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
-- Hồ sơ công nhận tốt nghiệp; dung_han lưu lại kết quả tại thời điểm công nhận
CREATE TABLE dbo.TotNghiep (sinh_vien_id INT PRIMARY KEY REFERENCES dbo.TaiKhoan(id), ngay_cong_nhan DATE NOT NULL, so_quyet_dinh NVARCHAR(50) NOT NULL,
  gpa_tl DECIMAL(3,2) NULL, tin_chi_tich_luy INT NOT NULL, xep_loai NVARCHAR(30) NULL, dung_han BIT NOT NULL, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36));
GO
-- Xét cho mọi sinh viên đang học, một lần quét kết quả. Điểm TB tích lũy lấy lần học điểm cao nhất của mỗi học phần.
-- "Đúng hạn": số học kỳ đã có điểm không quá 2 lần số năm chuẩn của ngành (chỉ đếm học kỳ có điểm công bố).
-- Xếp loại theo điểm TB tích lũy, hạ một bậc (Xuất sắc xuống Giỏi, Giỏi xuống Khá) nếu tín chỉ học lại vượt tỷ lệ cấu hình.
CREATE FUNCTION dbo.fn_xet_tot_nghiep () RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_tl, r.tc_tl, r.tc_f_ton, r.tc_hoc_lai, r.tin_chi_toi_thieu, r.so_nam_chuan, r.tong_no, r.ngoai_ngu, r.tin_hoc,
  CASE WHEN r.tc_hoc_lai * 100.0 > r.tin_chi_toi_thieu * r.nguong_hoc_lai AND x.ten IN (N'Xuất sắc', N'Giỏi') THEN CASE WHEN x.ten = N'Xuất sắc' THEN N'Giỏi' ELSE N'Khá' END ELSE x.ten END AS xep_loai,
  f.du_dieu_kien, CAST(CASE WHEN r.so_hoc_ky <= r.so_nam_chuan * 2 THEN 1 ELSE 0 END AS BIT) AS dung_han,
  CONCAT(CASE WHEN r.tc_tl < r.tin_chi_toi_thieu THEN CONCAT(N'Thiếu tín chỉ (', r.tc_tl, N'/', r.tin_chi_toi_thieu, N'). ') END,
         CASE WHEN r.gpa_tl IS NULL OR r.gpa_tl < r.nguong_gpa THEN N'Điểm TB tích lũy chưa đạt. ' END,
         CASE WHEN r.tc_f_ton > r.nguong_f THEN N'Còn học phần điểm F. ' END,
         CASE WHEN r.nguong_het_no = 1 AND r.tong_no > 0 THEN CONCAT(N'Còn nợ học phí ', FORMAT(r.tong_no, 'N0', 'vi-VN'), N' đ. ') END,
         CASE WHEN r.nguong_chuan = 1 AND r.ngoai_ngu = 0 THEN N'Chưa đạt chuẩn ngoại ngữ. ' END,
         CASE WHEN r.nguong_chuan = 1 AND r.tin_hoc = 0 THEN N'Chưa đạt chuẩn tin học. ' END) AS ly_do
FROM (
  SELECT sv.tai_khoan_id AS sinh_vien_id, ISNULL(nk.so_hoc_ky, 0) AS so_hoc_ky, tl.gpa_tl, ISNULL(tl.tc_tl, 0) AS tc_tl, ISNULL(tl.tc_f_ton, 0) AS tc_f_ton, ISNULL(hl.tc_hoc_lai, 0) AS tc_hoc_lai,
    n.tin_chi_toi_thieu, n.so_nam_chuan, ISNULL(dn.tong_no, 0) AS tong_no, ISNULL(cd.ngoai_ngu, 0) AS ngoai_ngu, ISNULL(cd.tin_hoc, 0) AS tin_hoc,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_gpa_toi_thieu') AS nguong_gpa,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_f_ton_toi_da') AS nguong_f,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_het_no') AS nguong_het_no,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_chuan_dau_ra') AS nguong_chuan,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram') AS nguong_hoc_lai
  FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  LEFT JOIN (SELECT x.sinh_vien_id, CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
               SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END) AS tc_tl, SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END) AS tc_f_ton
             FROM (SELECT sinh_vien_id, he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY sinh_vien_id, hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn FROM dbo.v_ket_qua_hoc_phan) x
             WHERE x.rn = 1 GROUP BY x.sinh_vien_id) tl ON tl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, COUNT(DISTINCT hoc_ky) AS so_hoc_ky FROM dbo.v_ket_qua_hoc_phan GROUP BY sinh_vien_id) nk ON nk.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(so_tin_chi) AS tc_hoc_lai FROM (SELECT sinh_vien_id, hoc_phan_id, MAX(so_tin_chi) AS so_tin_chi FROM dbo.v_ket_qua_hoc_phan
             GROUP BY sinh_vien_id, hoc_phan_id HAVING COUNT(*) >= 2) y GROUP BY sinh_vien_id) hl ON hl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(con_no) AS tong_no FROM dbo.v_hoc_phi GROUP BY sinh_vien_id) dn ON dn.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN dbo.ChuanDauRa cd ON cd.sinh_vien_id = sv.tai_khoan_id
  WHERE sv.trang_thai = 'DANG_HOC'
) r
OUTER APPLY (SELECT TOP (1) ten FROM dbo.sys_xep_loai_hoc_luc WHERE r.gpa_tl >= tu ORDER BY tu DESC) x
CROSS APPLY (SELECT CAST(CASE WHEN r.tc_tl >= r.tin_chi_toi_thieu AND r.gpa_tl >= r.nguong_gpa AND r.tc_f_ton <= r.nguong_f
  AND (r.nguong_het_no = 0 OR r.tong_no <= 0) AND (r.nguong_chuan = 0 OR (r.ngoai_ngu = 1 AND r.tin_hoc = 1)) THEN 1 ELSE 0 END AS BIT) AS du_dieu_kien) f;
GO
CREATE PROCEDURE dbo.TotNghiep_xet @search_key NVARCHAR(100), @tk INT AS
  SELECT TOP (500) sv.tai_khoan_id AS sinh_vien_id, sv.ma_sv, u.ho_ten, l.ma AS ma_lop, n.ten AS ten_nganh, l.khoa_hoc, x.tc_tl, x.tin_chi_toi_thieu, x.gpa_tl, x.xep_loai,
    x.tong_no, x.ngoai_ngu, x.tin_hoc, x.du_dieu_kien, x.dung_han, x.ly_do
  FROM dbo.fn_xet_tot_nghiep() x JOIN dbo.SinhVien sv ON sv.tai_khoan_id = x.sinh_vien_id JOIN dbo.TaiKhoan u ON u.id = sv.tai_khoan_id
  JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) AND (@search_key = N'' OR CHARINDEX(@search_key, sv.ma_sv) > 0 OR CHARINDEX(@search_key, u.ho_ten) > 0)
  ORDER BY x.du_dieu_kien DESC, sv.ma_sv;
GO
CREATE PROCEDURE dbo.TotNghiep_select_all @tk INT AS
  SELECT TOP (500) sv.ma_sv, u.ho_ten, l.ma AS ma_lop, n.ten AS ten_nganh, t.ngay_cong_nhan, t.so_quyet_dinh, t.gpa_tl, t.tin_chi_tich_luy, t.xep_loai, t.dung_han
  FROM dbo.TotNghiep t JOIN dbo.SinhVien sv ON sv.tai_khoan_id = t.sinh_vien_id JOIN dbo.TaiKhoan u ON u.id = t.sinh_vien_id
  JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY t.ngay_cong_nhan DESC, sv.ma_sv;
GO
-- Công nhận lại điều kiện ngay trong thủ tục (không tin danh sách từ giao diện); sinh viên không đủ điều kiện bị bỏ qua
CREATE PROCEDURE dbo.TotNghiep_cong_nhan @ds NVARCHAR(MAX), @so_quyet_dinh NVARCHAR(50), @ngay DATE, @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @n INT, @tong INT;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'TotNghiep', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; SELECT -1 AS so_cong_nhan, 0 AS so_bo_qua; RETURN; END
  SELECT x.sinh_vien_id, x.gpa_tl, x.tc_tl, x.xep_loai, x.dung_han INTO #ok
  FROM dbo.fn_xet_tot_nghiep() x JOIN dbo.SinhVien sv ON sv.tai_khoan_id = x.sinh_vien_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE x.du_dieu_kien = 1 AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) AND x.sinh_vien_id IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ds, ','));
  INSERT dbo.TotNghiep (sinh_vien_id, ngay_cong_nhan, so_quyet_dinh, gpa_tl, tin_chi_tich_luy, xep_loai, dung_han, created_user_id)
  SELECT sinh_vien_id, @ngay, @so_quyet_dinh, gpa_tl, tc_tl, xep_loai, dung_han, @tk FROM #ok;
  SET @n = @@ROWCOUNT;
  UPDATE sv SET trang_thai = 'TOT_NGHIEP' FROM dbo.SinhVien sv JOIN #ok o ON o.sinh_vien_id = sv.tai_khoan_id;
  SELECT @tong = COUNT(*) FROM STRING_SPLIT(@ds, ',') WHERE value <> '';
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'CONG_NHAN_TOT_NGHIEP', 0, CONCAT(@so_quyet_dinh, N': ', @n, N' sinh viên'));
  COMMIT;
  SELECT @n AS so_cong_nhan, @tong - @n AS so_bo_qua;
GO
-- 1 được; -2 không có sinh viên trong phạm vi
CREATE PROCEDURE dbo.ChuanDauRa_luu @ma_sv NVARCHAR(20), @ngoai_ngu BIT, @tin_hoc BIT, @ghi_chu NVARCHAR(200), @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @sv INT = (SELECT sv.tai_khoan_id FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
                     WHERE sv.ma_sv = @ma_sv AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)));
  IF @sv IS NULL RETURN -2;
  BEGIN TRAN;
  UPDATE dbo.ChuanDauRa SET ngoai_ngu = @ngoai_ngu, tin_hoc = @tin_hoc, ghi_chu = @ghi_chu, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE sinh_vien_id = @sv;
  IF @@ROWCOUNT = 0 INSERT dbo.ChuanDauRa (sinh_vien_id, ngoai_ngu, tin_hoc, ghi_chu, last_modified_user_id) VALUES (@sv, @ngoai_ngu, @tin_hoc, @ghi_chu, @tk);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'CHUAN_DAU_RA', @sv, CONCAT(@ma_sv, N' nn=', @ngoai_ngu, N' th=', @tin_hoc));
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.Nganh_yeu_cau_select_all @tk INT AS
  SELECT n.id, n.ma, n.ten, k.ten AS ten_khoa, n.tin_chi_toi_thieu, n.so_nam_chuan FROM dbo.Nganh n JOIN dbo.Khoa k ON k.id = n.khoa_id
  WHERE n.is_deleted = 0 AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY k.ten, n.ma;
GO
CREATE PROCEDURE dbo.Nganh_yeu_cau_luu @id INT, @tin_chi INT, @so_nam DECIMAL(3,1), @tk INT AS
  SET XACT_ABORT ON;
  IF @tin_chi NOT BETWEEN 1 AND 400 OR @so_nam NOT BETWEEN 1 AND 8 RETURN -3;
  BEGIN TRAN;
  UPDATE dbo.Nganh SET tin_chi_toi_thieu = @tin_chi, so_nam_chuan = @so_nam, last_modified_times = GETDATE(), last_modified_user_id = @tk
  WHERE id = @id AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'YEU_CAU_NGANH', @id, CONCAT(@tin_chi, N' tín chỉ, ', @so_nam, N' năm'));
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.TongQuan_select @hoc_ky VARCHAR(20), @tk INT AS
  SET NOCOUNT ON;
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, ISNULL((SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan), (SELECT MAX(hoc_ky) FROM dbo.DotDangKy WHERE is_deleted = 0)));

  SELECT sv.tai_khoan_id AS sv_id, sv.trang_thai, l.khoa_hoc, g.khoa_id, k.ten AS ten_khoa
  INTO #sv FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = l.nganh_id JOIN dbo.Khoa k ON k.id = g.khoa_id
  WHERE g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));

  SELECT s.sv_id, s.khoa_id, f.canh_bao INTO #cb FROM #sv s JOIN dbo.fn_hoc_vu_nhom(@hk) f ON f.sinh_vien_id = s.sv_id WHERE s.trang_thai = 'DANG_HOC' AND f.tc_dk > 0;
  SELECT TOP (6) hoc_ky INTO #hk FROM (SELECT DISTINCT hoc_ky FROM dbo.v_ket_qua_hoc_phan) x ORDER BY hoc_ky DESC;
  -- Kết quả của sinh viên trong phạm vi: đọc một lần rồi dùng lại
  SELECT * INTO #kq FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id IN (SELECT sv_id FROM #sv);
  -- Tỷ lệ cảnh báo từng học kỳ: mỗi học kỳ tính một lần cho cả nhóm
  SELECT h.hoc_ky, w.ty_le_canh_bao INTO #xh FROM #hk h CROSS APPLY (
    SELECT CAST(100.0 * SUM(CASE WHEN f.canh_bao = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1)) AS ty_le_canh_bao
    FROM #sv s JOIN dbo.fn_hoc_vu_nhom(h.hoc_ky) f ON f.sinh_vien_id = s.sv_id WHERE s.trang_thai = 'DANG_HOC' AND f.tc_dk > 0) w;

  SELECT (SELECT
    @hk AS hoc_ky,
    (SELECT hoc_ky FROM (SELECT DISTINCT hoc_ky FROM dbo.DotDangKy WHERE is_deleted = 0) x ORDER BY hoc_ky DESC FOR JSON PATH) AS danh_sach_hoc_ky,
    (SELECT COUNT(*) FROM #sv) AS tong_sv,
    (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'DANG_HOC') AS dang_hoc,
    (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'TOT_NGHIEP') AS da_tot_nghiep,
    (SELECT CAST(100.0 * SUM(CASE WHEN g.dung_han = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1)) FROM dbo.TotNghiep g WHERE g.sinh_vien_id IN (SELECT sv_id FROM #sv)) AS ty_le_dung_han,
    (SELECT COUNT(*) FROM #cb) AS so_sv_xet,
    (SELECT COUNT(*) FROM #cb WHERE canh_bao = 1) AS canh_bao,
    (SELECT s.khoa_hoc,
       SUM(CASE WHEN dk.sv_id IS NOT NULL THEN 1 ELSE 0 END) AS da_dang_ky, SUM(CASE WHEN dk.sv_id IS NULL THEN 1 ELSE 0 END) AS chua_dang_ky
     FROM #sv s OUTER APPLY (SELECT TOP (1) k.sinh_vien_id AS sv_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
                             WHERE k.sinh_vien_id = s.sv_id AND k.huy_time IS NULL AND l.hoc_ky = @hk) dk
     WHERE s.trang_thai = 'DANG_HOC' GROUP BY s.khoa_hoc ORDER BY s.khoa_hoc FOR JSON PATH) AS dang_ky_theo_khoa_hoc,
    (SELECT SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END) AS dat, SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) AS khong_dat
     FROM #kq r WHERE r.hoc_ky = @hk FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS ket_qua,
    (SELECT s.ten_khoa AS ten, COUNT(*) AS tong_sv, SUM(CASE WHEN s.trang_thai = 'DANG_HOC' THEN 1 ELSE 0 END) AS dang_hoc,
       SUM(CASE WHEN s.trang_thai = 'TOT_NGHIEP' THEN 1 ELSE 0 END) AS da_tot_nghiep, SUM(CASE WHEN c.canh_bao = 1 THEN 1 ELSE 0 END) AS canh_bao
     FROM #sv s LEFT JOIN #cb c ON c.sv_id = s.sv_id GROUP BY s.khoa_id, s.ten_khoa ORDER BY s.ten_khoa FOR JSON PATH) AS theo_khoa,
    (SELECT h.hoc_ky,
       (SELECT CAST(100.0 * SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1)) FROM #kq r WHERE r.hoc_ky = h.hoc_ky) AS ty_le_dat,
       (SELECT x.ty_le_canh_bao FROM #xh x WHERE x.hoc_ky = h.hoc_ky) AS ty_le_canh_bao
     FROM #hk h ORDER BY h.hoc_ky FOR JSON PATH) AS xu_huong,
    (SELECT TOP (5) hp.ten, k.ten AS don_vi, COUNT(*) AS so_sv, SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) AS so_truot,
       CAST(100.0 * SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS ty_le_truot
     FROM #kq r JOIN dbo.HocPhan hp ON hp.id = r.hoc_phan_id JOIN dbo.BoMon b ON b.id = hp.bo_mon_id JOIN dbo.Khoa k ON k.id = b.khoa_id
     WHERE r.hoc_ky = @hk
     GROUP BY hp.id, hp.ten, k.ten HAVING COUNT(*) >= 5 ORDER BY ty_le_truot DESC, hp.ten FOR JSON PATH) AS hoc_phan_truot,
    (SELECT TOP (6) t.ten_dang_nhap, n.hanh_dong, n.created_time FROM dbo.sys_nhat_ky n LEFT JOIN dbo.TaiKhoan t ON t.id = n.nguoi_thuc_hien
     WHERE EXISTS (SELECT 1 FROM dbo.sys_quyen q JOIN dbo.TaiKhoan_VaiTro r ON r.vai_tro = q.vai_tro WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'NHAT_KY')
     ORDER BY n.id DESC FOR JSON PATH) AS hoat_dong
  FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS du_lieu;
