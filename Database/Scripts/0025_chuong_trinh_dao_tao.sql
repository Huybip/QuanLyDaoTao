-- Chương trình đào tạo theo ngành: danh sách học phần bắt buộc và tự chọn (kèm học kỳ gợi ý), số tín chỉ tự chọn tối thiểu;
-- học phần tiên quyết dùng chung cho mọi ngành. Chưa chia phiên bản theo khóa: một ngành có một chương trình đang áp dụng.
ALTER TABLE dbo.Nganh ADD tin_chi_tu_chon_toi_thieu INT NOT NULL CONSTRAINT DF_Nganh_tu_chon DEFAULT 0;
CREATE TABLE dbo.ChuongTrinhHocPhan (nganh_id INT NOT NULL REFERENCES dbo.Nganh(id), hoc_phan_id INT NOT NULL REFERENCES dbo.HocPhan(id),
  loai VARCHAR(8) NOT NULL CHECK (loai IN ('BAT_BUOC','TU_CHON')), hoc_ky_goi_y INT NULL CHECK (hoc_ky_goi_y BETWEEN 1 AND 16), PRIMARY KEY (nganh_id, hoc_phan_id));
CREATE TABLE dbo.HocPhanTienQuyet (hoc_phan_id INT NOT NULL REFERENCES dbo.HocPhan(id), tien_quyet_id INT NOT NULL REFERENCES dbo.HocPhan(id),
  PRIMARY KEY (hoc_phan_id, tien_quyet_id), CHECK (hoc_phan_id <> tien_quyet_id));
INSERT dbo.sys_cau_hinh_hoc_vu VALUES
('ctdt_chan_tien_quyet', 1, N'1: chặn đăng ký học phần khi chưa đạt học phần tiên quyết, 0: không chặn'),
('tot_nghiep_yeu_cau_ctdt', 1, N'1: ngành đã có chương trình đào tạo thì phải đạt mọi học phần bắt buộc và đủ tín chỉ tự chọn mới tốt nghiệp');
INSERT dbo.sys_chuc_nang VALUES ('CTDT', N'Chương trình đào tạo', 39, 0, 0), ('CTDT_SUA', N'Chương trình đào tạo: sửa, tiên quyết', 40, 0, 0), ('TIEN_DO', N'Tiến độ học tập', 41, 0, 0);
INSERT dbo.sys_quyen VALUES ('PHONG_DAO_TAO', 'CTDT'), ('PHONG_DAO_TAO', 'CTDT_SUA'), ('KHOA', 'CTDT'), ('CO_VAN_HOC_TAP', 'CTDT'), ('QUAN_TRI', 'CTDT'), ('QUAN_TRI', 'CTDT_SUA'), ('SINH_VIEN', 'TIEN_DO');
GO
CREATE PROCEDURE dbo.CTDT_lua_chon @tk INT AS
  SELECT 'NGANH' AS nhom, id, CONCAT(ma, N' - ', ten) AS ten FROM dbo.Nganh WHERE is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
  UNION ALL SELECT 'HOC_PHAN', id, CONCAT(ma, N' - ', ten, N' (', so_tin_chi, N' tc)') FROM dbo.HocPhan WHERE is_deleted = 0 AND trang_thai = 'DA_DUYET';
GO
CREATE PROCEDURE dbo.CTDT_select @nganh INT, @tk INT AS
  SELECT c.hoc_phan_id, hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(p.ma, N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id
  WHERE c.nganh_id = @nganh AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
-- 1 được; -2 ngành ngoài phạm vi hoặc học phần chưa được duyệt
CREATE PROCEDURE dbo.CTDT_luu @nganh INT, @hoc_phan INT, @loai VARCHAR(8), @hoc_ky INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @loai NOT IN ('BAT_BUOC','TU_CHON') OR (@hoc_ky IS NOT NULL AND @hoc_ky NOT BETWEEN 1 AND 16) RETURN -2;
  IF NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)))
     OR NOT EXISTS (SELECT 1 FROM dbo.HocPhan WHERE id = @hoc_phan AND is_deleted = 0 AND trang_thai = 'DA_DUYET') RETURN -2;
  BEGIN TRAN;
  UPDATE dbo.ChuongTrinhHocPhan SET loai = @loai, hoc_ky_goi_y = @hoc_ky WHERE nganh_id = @nganh AND hoc_phan_id = @hoc_phan;
  IF @@ROWCOUNT = 0 INSERT dbo.ChuongTrinhHocPhan (nganh_id, hoc_phan_id, loai, hoc_ky_goi_y) VALUES (@nganh, @hoc_phan, @loai, @hoc_ky);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_CTDT', @nganh, CONCAT(N'hoc_phan=', @hoc_phan, N' ', @loai));
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.CTDT_xoa @nganh INT, @hoc_phan INT, @tk INT AS
  DELETE c FROM dbo.ChuongTrinhHocPhan c JOIN dbo.Nganh n ON n.id = c.nganh_id WHERE c.nganh_id = @nganh AND c.hoc_phan_id = @hoc_phan AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'XOA_CTDT', @nganh, CONCAT(N'hoc_phan=', @hoc_phan));
  RETURN 1;
GO
CREATE PROCEDURE dbo.CTDT_tu_chon_luu @nganh INT, @tin_chi INT, @tk INT AS
  IF @tin_chi NOT BETWEEN 0 AND 200 RETURN -3;
  UPDATE dbo.Nganh SET tin_chi_tu_chon_toi_thieu = @tin_chi, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @nganh AND is_deleted = 0 AND khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'TU_CHON_CTDT', @nganh, CAST(@tin_chi AS NVARCHAR(10)));
  RETURN 1;
GO
CREATE PROCEDURE dbo.TienQuyet_select_all AS
  SELECT t.hoc_phan_id, a.ma AS ma, a.ten AS ten, t.tien_quyet_id, b.ma AS ma_tien_quyet, b.ten AS ten_tien_quyet
  FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan a ON a.id = t.hoc_phan_id JOIN dbo.HocPhan b ON b.id = t.tien_quyet_id ORDER BY a.ma, b.ma;
GO
-- Tiên quyết dùng chung mọi ngành nên chỉ Quản trị và Phòng đào tạo sửa. 1 được; -2 không được phép hoặc học phần không hợp lệ; -3 tạo vòng lặp
CREATE PROCEDURE dbo.TienQuyet_luu @hoc_phan INT, @tien_quyet INT, @tk INT AS
  SET XACT_ABORT ON;
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO')) OR @hoc_phan = @tien_quyet
     OR (SELECT COUNT(*) FROM dbo.HocPhan WHERE id IN (@hoc_phan, @tien_quyet) AND is_deleted = 0) <> 2 RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id = @hoc_phan AND tien_quyet_id = @tien_quyet) BEGIN COMMIT; RETURN 1; END
  ;WITH c AS (SELECT tien_quyet_id AS id FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id = @tien_quyet
              UNION ALL SELECT t.tien_quyet_id FROM dbo.HocPhanTienQuyet t JOIN c ON t.hoc_phan_id = c.id)
  SELECT id INTO #vong FROM c WHERE id = @hoc_phan OPTION (MAXRECURSION 50);
  IF EXISTS (SELECT 1 FROM #vong) BEGIN ROLLBACK; RETURN -3; END
  INSERT dbo.HocPhanTienQuyet (hoc_phan_id, tien_quyet_id) VALUES (@hoc_phan, @tien_quyet);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_TIEN_QUYET', @hoc_phan, CAST(@tien_quyet AS NVARCHAR(10)));
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.TienQuyet_xoa @hoc_phan INT, @tien_quyet INT, @tk INT AS
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO')) RETURN -2;
  DELETE FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id = @hoc_phan AND tien_quyet_id = @tien_quyet;
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'XOA_TIEN_QUYET', @hoc_phan, CAST(@tien_quyet AS NVARCHAR(10)));
  RETURN 1;
GO
-- Tiến độ theo chương trình của ngành. @ma_sv rỗng: của chính người gọi. Người khác: Khoa theo ngành của khoa, Cố vấn theo lớp phụ trách, Phòng đào tạo toàn trường.
CREATE PROCEDURE dbo.CTDT_tien_do @ma_sv NVARCHAR(20), @tk INT AS
  DECLARE @sv INT, @nganh INT;
  SELECT @sv = sv.tai_khoan_id, @nganh = l.nganh_id FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE (@ma_sv IS NULL AND sv.tai_khoan_id = @tk)
     OR (@ma_sv IS NOT NULL AND sv.ma_sv = @ma_sv AND (n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk));
  SELECT hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, n.ten AS ten_nganh, n.tin_chi_toi_thieu, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(p.ma, N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet,
    best.tong_ket, best.chu,
    CASE WHEN best.he4 >= 1 THEN 'DA_DAT' WHEN best.he4 IS NOT NULL THEN 'KHONG_DAT' WHEN dk.hoc_phan_id IS NOT NULL THEN 'DANG_HOC' ELSE 'CHUA_HOC' END AS trang_thai,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet t WHERE t.hoc_phan_id = c.hoc_phan_id
      AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = t.tien_quyet_id AND r.he4 >= 1)) THEN 0 ELSE 1 END AS BIT) AS du_tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id
  OUTER APPLY (SELECT TOP (1) r.tong_ket, r.he4, q.chu FROM dbo.v_ket_qua_hoc_phan r
               OUTER APPLY (SELECT TOP (1) chu FROM dbo.sys_quy_doi_diem WHERE r.tong_ket >= tu ORDER BY tu DESC) q
               WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = c.hoc_phan_id ORDER BY r.he4 DESC, r.hoc_ky DESC) best
  OUTER APPLY (SELECT TOP (1) l.hoc_phan_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
               WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = c.hoc_phan_id AND l.trang_thai_diem <> 'DA_DUYET') dk
  WHERE c.nganh_id = @nganh ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
CREATE OR ALTER PROCEDURE dbo.DangKy_insert @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  EXEC sp_getapplock @Resource = 'LichHoc', @LockMode = 'Shared', @LockOwner = 'Transaction', @LockTimeout = 10000;
  -- khóa dòng sinh viên rồi dòng lớp: hai yêu cầu cùng lúc không vượt được tín chỉ hay sĩ số
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WITH (UPDLOCK) JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'SINH_VIEN' WHERE t.id = @sv)
  BEGIN ROLLBACK; RETURN -5; END
  -- còn nợ học phí quá hạn thì chưa cho đăng ký mới (hủy lớp vẫn được)
  IF (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_dang_ky') = 1 AND EXISTS (SELECT 1 FROM dbo.fn_bi_chan_cong_no(@sv)) BEGIN ROLLBACK; RETURN -7; END
  DECLARE @hk VARCHAR(20), @hp INT, @si_so INT, @tc INT, @max INT;
  SELECT @hk = l.hoc_ky, @hp = l.hoc_phan_id, @si_so = l.si_so_toi_da, @tc = h.so_tin_chi
  FROM dbo.LopHocPhan l WITH (UPDLOCK) JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @lop AND l.is_deleted = 0;
  SELECT @max = tin_chi_toi_da FROM dbo.DotDangKy WHERE hoc_ky = @hk AND is_deleted = 0 AND GETDATE() BETWEEN tu_ngay AND den_ngay;
  IF @max IS NULL BEGIN ROLLBACK; RETURN -1; END
  -- chưa đạt học phần tiên quyết (điểm đã công bố, từ D trở lên) thì chưa cho đăng ký
  IF (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'ctdt_chan_tien_quyet') = 1 AND EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet tq WHERE tq.hoc_phan_id = @hp
      AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = tq.tien_quyet_id AND r.he4 >= 1)) BEGIN ROLLBACK; RETURN -8; END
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
CREATE OR ALTER FUNCTION dbo.fn_xet_tot_nghiep () RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_tl, r.tc_tl, r.tc_f_ton, r.tc_hoc_lai, r.tin_chi_toi_thieu, r.so_nam_chuan, r.tong_no, r.ngoai_ngu, r.tin_hoc,
  CASE WHEN r.tc_hoc_lai * 100.0 > r.tin_chi_toi_thieu * r.nguong_hoc_lai AND x.ten IN (N'Xuất sắc', N'Giỏi') THEN CASE WHEN x.ten = N'Xuất sắc' THEN N'Giỏi' ELSE N'Khá' END ELSE x.ten END AS xep_loai,
  f.du_dieu_kien, CAST(CASE WHEN r.so_hoc_ky <= r.so_nam_chuan * 2 THEN 1 ELSE 0 END AS BIT) AS dung_han,
  CONCAT(CASE WHEN r.tc_tl < r.tin_chi_toi_thieu THEN CONCAT(N'Thiếu tín chỉ (', r.tc_tl, N'/', r.tin_chi_toi_thieu, N'). ') END,
         CASE WHEN r.gpa_tl IS NULL OR r.gpa_tl < r.nguong_gpa THEN N'Điểm TB tích lũy chưa đạt. ' END,
         CASE WHEN r.tc_f_ton > r.nguong_f THEN N'Còn học phần điểm F. ' END,
         CASE WHEN r.nguong_het_no = 1 AND r.tong_no > 0 THEN CONCAT(N'Còn nợ học phí ', FORMAT(r.tong_no, 'N0', 'vi-VN'), N' đ. ') END,
         CASE WHEN r.nguong_chuan = 1 AND r.ngoai_ngu = 0 THEN N'Chưa đạt chuẩn ngoại ngữ. ' END,
         CASE WHEN r.nguong_chuan = 1 AND r.tin_hoc = 0 THEN N'Chưa đạt chuẩn tin học. ' END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.bb_thieu > 0 THEN CONCAT(N'Thiếu ', r.bb_thieu, N' học phần bắt buộc. ') END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.tc_tu_chon < r.tin_chi_tu_chon_toi_thieu THEN CONCAT(N'Thiếu tín chỉ tự chọn (', r.tc_tu_chon, N'/', r.tin_chi_tu_chon_toi_thieu, N'). ') END) AS ly_do
FROM (
  SELECT sv.tai_khoan_id AS sinh_vien_id, ISNULL(nk.so_hoc_ky, 0) AS so_hoc_ky, tl.gpa_tl, ISNULL(tl.tc_tl, 0) AS tc_tl, ISNULL(tl.tc_f_ton, 0) AS tc_f_ton, ISNULL(hl.tc_hoc_lai, 0) AS tc_hoc_lai,
    n.tin_chi_toi_thieu, n.so_nam_chuan, ISNULL(dn.tong_no, 0) AS tong_no, ISNULL(cd.ngoai_ngu, 0) AS ngoai_ngu, ISNULL(cd.tin_hoc, 0) AS tin_hoc,
    ISNULL(ct.bb_thieu, 0) AS bb_thieu, ISNULL(ct.tc_tu_chon, 0) AS tc_tu_chon, n.tin_chi_tu_chon_toi_thieu,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = n.id) THEN 1 ELSE 0 END AS BIT) AS co_ctdt,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_gpa_toi_thieu') AS nguong_gpa,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_f_ton_toi_da') AS nguong_f,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_het_no') AS nguong_het_no,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_chuan_dau_ra') AS nguong_chuan,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram') AS nguong_hoc_lai,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_yeu_cau_ctdt') AS nguong_ctdt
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
  LEFT JOIN (SELECT s2.tai_khoan_id AS sv, SUM(CASE WHEN c.loai = 'BAT_BUOC' AND d.hoc_phan_id IS NULL THEN 1 ELSE 0 END) AS bb_thieu,
               SUM(CASE WHEN c.loai = 'TU_CHON' AND d.hoc_phan_id IS NOT NULL THEN hp.so_tin_chi ELSE 0 END) AS tc_tu_chon
             FROM dbo.SinhVien s2 JOIN dbo.LopHanhChinh l2 ON l2.id = s2.lop_hanh_chinh_id JOIN dbo.ChuongTrinhHocPhan c ON c.nganh_id = l2.nganh_id JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
             LEFT JOIN (SELECT DISTINCT sinh_vien_id, hoc_phan_id FROM dbo.v_ket_qua_hoc_phan WHERE he4 >= 1) d ON d.sinh_vien_id = s2.tai_khoan_id AND d.hoc_phan_id = c.hoc_phan_id
             WHERE s2.trang_thai = 'DANG_HOC' GROUP BY s2.tai_khoan_id) ct ON ct.sv = sv.tai_khoan_id
  WHERE sv.trang_thai = 'DANG_HOC'
) r
OUTER APPLY (SELECT TOP (1) ten FROM dbo.sys_xep_loai_hoc_luc WHERE r.gpa_tl >= tu ORDER BY tu DESC) x
CROSS APPLY (SELECT CAST(CASE WHEN r.tc_tl >= r.tin_chi_toi_thieu AND r.gpa_tl >= r.nguong_gpa AND r.tc_f_ton <= r.nguong_f
  AND (r.nguong_het_no = 0 OR r.tong_no <= 0) AND (r.nguong_chuan = 0 OR (r.ngoai_ngu = 1 AND r.tin_hoc = 1))
  AND (r.nguong_ctdt = 0 OR r.co_ctdt = 0 OR (r.bb_thieu = 0 AND r.tc_tu_chon >= r.tin_chi_tu_chon_toi_thieu)) THEN 1 ELSE 0 END AS BIT) AS du_dieu_kien) f;
GO
CREATE OR ALTER PROCEDURE dbo.Nganh_yeu_cau_select_all @tk INT AS
  SELECT n.id, n.ma, n.ten, k.ten AS ten_khoa, n.tin_chi_toi_thieu, n.tin_chi_tu_chon_toi_thieu, n.so_nam_chuan FROM dbo.Nganh n JOIN dbo.Khoa k ON k.id = n.khoa_id
  WHERE n.is_deleted = 0 AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY k.ten, n.ma;
