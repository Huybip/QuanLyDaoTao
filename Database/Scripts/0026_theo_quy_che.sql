-- Sửa theo docs/OPEN_QUESTIONS.md (đối chiếu 22/12/2026, Đại học Phenikaa). Phần trường chưa quyết định thì giữ nguyên.
-- Khóa tuyển sinh và quy chế áp dụng; khóa không có trong bảng được tính như TT08 (cách cũ).
CREATE TABLE dbo.sys_khoa_tuyen_sinh (khoa_hoc INT PRIMARY KEY, nam_nhap_hoc INT NOT NULL, quy_che VARCHAR(4) NOT NULL CHECK (quy_che IN ('TT08','TT56')));
INSERT dbo.sys_khoa_tuyen_sinh VALUES (17,2023,'TT08'), (18,2024,'TT08'), (19,2025,'TT08'), (20,2026,'TT56');
-- Thang điểm theo sổ tay sinh viên Phenikaa (Q13)
DELETE dbo.sys_quy_doi_diem;
INSERT dbo.sys_quy_doi_diem VALUES (9.0,'A+',4.0),(8.5,'A',3.7),(8.0,'B+',3.5),(7.0,'B',3.0),(6.5,'C+',2.5),(5.5,'C',2.0),(5.0,'D+',1.5),(4.0,'D',1.0),(0,'F',0);
-- Miễn giảm: chính sách Nhà nước chi trả thẳng cho sinh viên nên không trừ vào phiếu (Q15). Dòng cũ coi là của trường.
ALTER TABLE dbo.MienGiam ADD loai VARCHAR(8) NOT NULL CONSTRAINT DF_MienGiam_loai DEFAULT 'TRUONG' CONSTRAINT CK_MienGiam_loai CHECK (loai IN ('TRUONG','NHA_NUOC'));
DELETE dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram';
GO
-- Một nơi duy nhất tính điểm tổng kết: TT56 làm tròn 2 chữ số, TT08 1 chữ số (tính theo khóa của từng sinh viên)
CREATE FUNCTION dbo.fn_tong_ket (@khoa_hoc INT, @cc DECIMAL(4,2), @gk DECIMAL(4,2), @ck DECIMAL(4,2), @w1 INT, @w2 INT, @w3 INT) RETURNS TABLE AS RETURN
SELECT x.tong_ket, q.chu, q.he4
FROM (SELECT CASE WHEN @cc IS NULL OR @gk IS NULL OR @ck IS NULL THEN NULL ELSE CAST(ROUND((@cc * @w1 + @gk * @w2 + @ck * @w3) / 100.0,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh WHERE khoa_hoc = @khoa_hoc AND quy_che = 'TT56') THEN 2 ELSE 1 END) AS DECIMAL(4,2)) END AS tong_ket) x
OUTER APPLY (SELECT TOP (1) chu, he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q;
GO
CREATE OR ALTER VIEW dbo.v_ket_qua_hoc_phan AS
SELECT k.sinh_vien_id, l.hoc_ky, l.hoc_phan_id, h.so_tin_chi, x.tong_ket, x.he4
FROM dbo.DangKyHocPhan k
JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.trang_thai_diem = 'DA_DUYET'
JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id AND d.diem_cc IS NOT NULL AND d.diem_gk IS NOT NULL AND d.diem_ck IS NOT NULL
LEFT JOIN dbo.SinhVien s ON s.tai_khoan_id = k.sinh_vien_id LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s.lop_hanh_chinh_id
CROSS APPLY dbo.fn_tong_ket(lh.khoa_hoc, d.diem_cc, d.diem_gk, d.diem_ck, l.trong_so_cc, l.trong_so_gk, l.trong_so_ck) x
WHERE k.huy_time IS NULL;
GO
CREATE OR ALTER PROCEDURE dbo.Diem_lop_chi_tiet @lop INT, @tk INT AS
  SELECT k.id AS dang_ky_id, COALESCE(sv.ma_sv, t.ten_dang_nhap) AS ten_dang_nhap, t.ho_ten, d.diem_cc, d.diem_gk, d.diem_ck, x.tong_ket, x.chu, x.he4
  FROM dbo.DangKyHocPhan k
  JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.TaiKhoan t ON t.id = k.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = t.id
  LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
  LEFT JOIN dbo.SinhVien s0 ON s0.tai_khoan_id = k.sinh_vien_id LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s0.lop_hanh_chinh_id
  OUTER APPLY dbo.fn_tong_ket(lh.khoa_hoc, d.diem_cc, d.diem_gk, d.diem_ck, l.trong_so_cc, l.trong_so_gk, l.trong_so_ck) x
  WHERE k.lop_id = @lop AND k.huy_time IS NULL AND l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk)
  ORDER BY COALESCE(sv.ma_sv, t.ten_dang_nhap);

GO
CREATE OR ALTER PROCEDURE dbo.Diem_cua_toi @tk INT AS
  SELECT k.id AS dang_ky_id, l.ma AS ma_lop, h.ten, l.hoc_ky, h.so_tin_chi, d.diem_cc, d.diem_gk, d.diem_ck, x.tong_ket, x.chu, x.he4
  FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
  LEFT JOIN dbo.SinhVien s0 ON s0.tai_khoan_id = k.sinh_vien_id LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s0.lop_hanh_chinh_id
  OUTER APPLY dbo.fn_tong_ket(lh.khoa_hoc, d.diem_cc, d.diem_gk, d.diem_ck, l.trong_so_cc, l.trong_so_gk, l.trong_so_ck) x
  WHERE k.sinh_vien_id = @tk AND k.huy_time IS NULL AND l.trang_thai_diem = 'DA_DUYET' ORDER BY l.hoc_ky DESC, l.ma;
GO
-- Chuyên cần 10%, cuối kỳ từ 50% (sổ tay, TT56 Điều 12.1). Ngoại lệ cho đồ án, thực hành, khóa luận chưa làm vì học phần chưa có loại.
CREATE OR ALTER PROCEDURE dbo.Diem_cau_hinh @lop INT, @cc INT, @gk INT, @ck INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @cc < 0 OR @gk < 0 OR @ck < 0 OR @cc + @gk + @ck <> 100 OR @cc <> 10 OR @ck < 50 RETURN -4;
  BEGIN TRAN;
  UPDATE dbo.LopHocPhan SET trong_so_cc = @cc, trong_so_gk = @gk, trong_so_ck = @ck WHERE id = @lop AND giang_vien_id = @tk AND trang_thai_diem = 'NHAP';
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'CAU_HINH_DIEM', @lop, CONCAT(@cc, '-', @gk, '-', @ck));
  COMMIT;
  RETURN 1;
GO
-- -9: công bố sát ngày thi quá: tối thiểu 7 ngày, lớp có sinh viên khóa theo TT56 tối thiểu 28 ngày
CREATE OR ALTER PROCEDURE dbo.LichThi_cong_bo @id INT, @bo BIT, @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @all BIT = CASE WHEN EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI')) THEN 1 ELSE 0 END;
  DECLARE @lop INT;
  BEGIN TRAN;
  SELECT @lop = t.lop_id FROM dbo.LichThi t WITH (UPDLOCK) JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE t.id = @id AND t.is_deleted = 0 AND (@all = 1 OR h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)));
  IF @lop IS NULL BEGIN ROLLBACK; RETURN -2; END
  IF @bo = 1 AND (SELECT DATEDIFF(DAY, CAST(GETDATE() AS DATE), ngay_thi) FROM dbo.LichThi WHERE id = @id) <
     CASE WHEN EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.SinhVien s ON s.tai_khoan_id = k.sinh_vien_id JOIN dbo.LopHanhChinh lh ON lh.id = s.lop_hanh_chinh_id
       JOIN dbo.sys_khoa_tuyen_sinh q ON q.khoa_hoc = lh.khoa_hoc AND q.quy_che = 'TT56' WHERE k.lop_id = @lop AND k.huy_time IS NULL) THEN 28 ELSE 7 END
  BEGIN ROLLBACK; RETURN -9; END
  IF @bo = 1 AND ((SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL) = 0
     OR (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL)
        <> (SELECT COUNT(*) FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = @id)) BEGIN ROLLBACK; RETURN -3; END
  UPDATE dbo.LichThi SET trang_thai = CASE WHEN @bo = 1 THEN 'CONG_BO' ELSE 'NHAP' END, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, CASE WHEN @bo = 1 THEN 'CONG_BO_LICH_THI' ELSE 'HUY_CONG_BO_LICH_THI' END, @id);
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.HocPhi_lap @hoc_ky VARCHAR(20), @han_dong DATE, @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @moi INT, @cap INT, @bo INT, @thieu INT, @han DATE;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'HocPhi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; SELECT -1 AS so_moi, 0 AS so_cap_nhat, 0 AS so_bo_qua, 0 AS so_thieu_don_gia; RETURN; END
  IF @han_dong IS NOT NULL
  BEGIN
    UPDATE dbo.HanDongHocPhi SET han_dong = @han_dong WHERE hoc_ky = @hoc_ky;
    IF @@ROWCOUNT = 0 INSERT dbo.HanDongHocPhi (hoc_ky, han_dong) VALUES (@hoc_ky, @han_dong);
  END
  SELECT @han = han_dong FROM dbo.HanDongHocPhi WHERE hoc_ky = @hoc_ky;
  SELECT k.sinh_vien_id AS sv, SUM(h.so_tin_chi) AS tc INTO #t
  FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.hoc_ky = @hoc_ky AND l.is_deleted = 0 JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE k.huy_time IS NULL GROUP BY k.sinh_vien_id;
  SELECT t.sv, t.tc, p.don_gia, ISNULL(m.pt, 0) AS mg INTO #tinh
  FROM #t t LEFT JOIN dbo.SinhVien s ON s.tai_khoan_id = t.sv LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s.lop_hanh_chinh_id
  OUTER APPLY (SELECT TOP (1) g.don_gia FROM dbo.DonGiaTinChi g
               WHERE g.is_deleted = 0 AND (g.nganh_id IS NULL OR g.nganh_id = lh.nganh_id) AND (g.khoa_hoc IS NULL OR g.khoa_hoc = lh.khoa_hoc)
               ORDER BY CASE WHEN g.nganh_id IS NOT NULL THEN 2 ELSE 0 END + CASE WHEN g.khoa_hoc IS NOT NULL THEN 1 ELSE 0 END DESC) p
  OUTER APPLY (SELECT CASE WHEN SUM(phan_tram) > 100 THEN 100 ELSE SUM(phan_tram) END AS pt FROM dbo.MienGiam
               WHERE sinh_vien_id = t.sv AND is_deleted = 0 AND loai = 'TRUONG' AND (hoc_ky IS NULL OR hoc_ky = @hoc_ky)) m;
  UPDATE f SET tong_tin_chi = x.tc, don_gia = x.don_gia, mien_giam = x.mg, phai_dong = ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), han_dong = @han
  FROM dbo.PhieuHocPhi f JOIN #tinh x ON x.sv = f.sinh_vien_id
  WHERE f.hoc_ky = @hoc_ky AND x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SET @cap = @@ROWCOUNT;
  INSERT dbo.PhieuHocPhi (sinh_vien_id, hoc_ky, tong_tin_chi, don_gia, mien_giam, phai_dong, han_dong)
  SELECT x.sv, @hoc_ky, x.tc, x.don_gia, x.mg, ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), @han FROM #tinh x
  WHERE x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.PhieuHocPhi WHERE sinh_vien_id = x.sv AND hoc_ky = @hoc_ky);
  SET @moi = @@ROWCOUNT;
  DELETE f FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND NOT EXISTS (SELECT 1 FROM #t WHERE sv = f.sinh_vien_id) AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @bo = COUNT(*) FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @thieu = COUNT(*) FROM #tinh WHERE don_gia IS NULL;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LAP_HOC_PHI', 0, CONCAT(@hoc_ky, N': mới ', @moi, N', cập nhật ', @cap));
  COMMIT;
  SELECT @moi AS so_moi, @cap AS so_cap_nhat, @bo AS so_bo_qua, @thieu AS so_thieu_don_gia;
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
  -- nợ học phí học kỳ trước thì không đăng ký được kỳ sau (sổ tay, Q20); miễn trừ còn hạn thì bỏ qua
  IF (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_dang_ky') = 1
     AND EXISTS (SELECT 1 FROM dbo.v_hoc_phi WHERE sinh_vien_id = @sv AND con_no > 0 AND hoc_ky < @hk)
     AND NOT EXISTS (SELECT 1 FROM dbo.MienTruCongNo WHERE sinh_vien_id = @sv AND is_deleted = 0 AND den_ngay >= CAST(GETDATE() AS DATE)) BEGIN ROLLBACK; RETURN -7; END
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
CREATE OR ALTER PROCEDURE dbo.HocVu_canh_bao @hoc_ky VARCHAR(20), @tk INT AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan));
  SELECT TOP 500 sv.ma_sv, t.ho_ten, l.ma AS ma_lop, c.ho_ten AS ten_co_van, @hk AS hoc_ky,
    f.gpa_hk, f.tc_dk, f.tc_truot, f.gpa_tl, f.tc_tl, f.tc_f_ton, b.ten AS xep_loai_tl, f.canh_bao, f.ly_do, ll.so_lan AS so_lan_lien_tiep
  FROM dbo.SinhVien sv
  JOIN dbo.TaiKhoan t ON t.id = sv.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = l.nganh_id
  LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id
  JOIN dbo.fn_hoc_vu_nhom(@hk) f ON f.sinh_vien_id = sv.tai_khoan_id
  OUTER APPLY (SELECT TOP 1 ten FROM dbo.sys_xep_loai_hoc_luc WHERE f.gpa_tl >= tu ORDER BY tu DESC) b
  -- số học kỳ bị cảnh báo liên tiếp tính đến học kỳ đang xem (chỉ tính cho người đang bị cảnh báo, tối đa 3)
  OUTER APPLY (SELECT COUNT(*) AS so_lan FROM (
      SELECT SUM(CASE WHEN g.canh_bao = 1 THEN 0 ELSE 1 END) OVER (ORDER BY h.hoc_ky DESC) AS ngat
      FROM (SELECT DISTINCT TOP (3) hoc_ky FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = sv.tai_khoan_id AND hoc_ky <= @hk AND f.canh_bao = 1 ORDER BY hoc_ky DESC) h
      CROSS APPLY dbo.fn_hoc_vu(sv.tai_khoan_id, h.hoc_ky) g) y WHERE y.ngat = 0) ll
  WHERE @hk IS NOT NULL AND sv.trang_thai = 'DANG_HOC' AND f.tc_dk > 0 AND (g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk)
  ORDER BY f.canh_bao DESC, f.gpa_tl, sv.ma_sv;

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
             FROM dbo.SinhVien s2 JOIN dbo.LopHanhChinh l2 ON l2.id = s2.lop_hanh_chinh_id JOIN dbo.ChuongTrinhHocPhan c ON c.nganh_id = l2.nganh_id JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
             LEFT JOIN (SELECT DISTINCT sinh_vien_id, hoc_phan_id FROM dbo.v_ket_qua_hoc_phan WHERE he4 >= 1) d ON d.sinh_vien_id = s2.tai_khoan_id AND d.hoc_phan_id = c.hoc_phan_id
             WHERE s2.trang_thai = 'DANG_HOC' GROUP BY s2.tai_khoan_id) ct ON ct.sv = sv.tai_khoan_id
  WHERE sv.trang_thai = 'DANG_HOC'
) r
OUTER APPLY (SELECT TOP (1) ten FROM dbo.sys_xep_loai_hoc_luc WHERE r.gpa_tl >= tu ORDER BY tu DESC) x
CROSS APPLY (SELECT CAST(CASE WHEN r.tc_tl >= r.tin_chi_toi_thieu AND r.gpa_tl >= r.nguong_gpa AND (r.co_ctdt = 1 OR r.tc_f_ton <= r.nguong_f)
  AND (r.nguong_het_no = 0 OR r.tong_no <= 0) AND (r.nguong_chuan = 0 OR (r.ngoai_ngu = 1 AND r.tin_hoc = 1))
  AND (r.nguong_ctdt = 0 OR r.co_ctdt = 0 OR (r.bb_thieu = 0 AND r.tc_tu_chon >= r.tin_chi_tu_chon_toi_thieu)) THEN 1 ELSE 0 END AS BIT) AS du_dieu_kien) f;
GO
CREATE OR ALTER PROCEDURE dbo.MienGiam_select_all AS
  SELECT TOP (200) m.id, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, m.hoc_ky, m.phan_tram, m.ly_do, m.loai
  FROM dbo.MienGiam m JOIN dbo.TaiKhoan u ON u.id = m.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id WHERE m.is_deleted = 0 ORDER BY m.id DESC;
GO
CREATE OR ALTER PROCEDURE dbo.MienGiam_luu @ma_sv NVARCHAR(20), @hoc_ky VARCHAR(20), @phan_tram DECIMAL(5,2), @ly_do NVARCHAR(200), @tk INT, @loai VARCHAR(8) = 'TRUONG' AS
  SET XACT_ABORT ON;
  DECLARE @sv INT = (SELECT tai_khoan_id FROM dbo.SinhVien WHERE ma_sv = @ma_sv), @id INT;
  IF @sv IS NULL OR @phan_tram <= 0 OR @phan_tram > 100 RETURN -2;
  BEGIN TRAN;
  INSERT dbo.MienGiam (sinh_vien_id, hoc_ky, phan_tram, ly_do, created_user_id, loai) VALUES (@sv, @hoc_ky, @phan_tram, @ly_do, @tk, @loai);
  SET @id = SCOPE_IDENTITY();
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'THEM_MIEN_GIAM', @id, CONCAT(@ma_sv, N' ', @phan_tram, N'%'));
  COMMIT;
  RETURN @id;
