-- Bản tính cho cả nhóm sinh viên trong một học kỳ (một lần quét kết quả), dùng cho dashboard và danh sách cảnh báo.
-- Logic giống dbo.fn_hoc_vu (tính cho một sinh viên, dùng ở màn của sinh viên): sửa một nơi thì sửa cả hai.
CREATE FUNCTION dbo.fn_hoc_vu_nhom (@hk VARCHAR(20)) RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_hk, r.tc_dk, r.tc_truot, r.gpa_tl, r.tc_tl, r.tc_f_ton,
  CAST(CASE WHEN r.tc_dk > 0 AND (r.gpa_hk < r.nguong_hk OR r.gpa_tl < r.nguong_tl OR r.tc_f_ton > r.nguong_f) THEN 1 ELSE 0 END AS BIT) AS canh_bao,
  CONCAT(CASE WHEN r.gpa_hk < r.nguong_hk THEN CONCAT(N'Điểm TB học kỳ dưới ', r.nguong_hk, N'. ') END,
         CASE WHEN r.gpa_tl < r.nguong_tl THEN CONCAT(N'Điểm TB tích lũy dưới ', r.nguong_tl, N'. ') END,
         CASE WHEN r.tc_f_ton > r.nguong_f THEN CONCAT(N'Tín chỉ F tồn đọng ', r.tc_f_ton, N' (tối đa ', CAST(r.nguong_f AS INT), N').') END) AS ly_do
FROM (
  SELECT hk.sinh_vien_id, nk.so_hoc_ky, hk.gpa_hk, hk.tc_dk, hk.tc_truot, tl.gpa_tl, tl.tc_tl, tl.tc_f_ton,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = CASE WHEN nk.so_hoc_ky <= 1 THEN 'gpa_hk_ky_dau' ELSE 'gpa_hk_ky_sau' END) AS nguong_hk,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = CONCAT('gpa_tl_nam', CASE WHEN (nk.so_hoc_ky + 1) / 2 > 4 THEN 4 ELSE (nk.so_hoc_ky + 1) / 2 END)) AS nguong_tl,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tc_f_ton_dong_toi_da') AS nguong_f
  FROM (SELECT sinh_vien_id, CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_hk,
          SUM(so_tin_chi) AS tc_dk, SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END) AS tc_truot
        FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky = @hk GROUP BY sinh_vien_id) hk
  JOIN (SELECT sinh_vien_id, COUNT(DISTINCT hoc_ky) AS so_hoc_ky FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky <= @hk GROUP BY sinh_vien_id) nk ON nk.sinh_vien_id = hk.sinh_vien_id
  JOIN (SELECT x.sinh_vien_id, CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
          SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END) AS tc_tl, SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END) AS tc_f_ton
        FROM (SELECT sinh_vien_id, he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY sinh_vien_id, hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn
              FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky <= @hk) x WHERE x.rn = 1 GROUP BY x.sinh_vien_id) tl ON tl.sinh_vien_id = hk.sinh_vien_id
) r;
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
GO
CREATE OR ALTER PROCEDURE dbo.HocVu_canh_bao @hoc_ky VARCHAR(20), @tk INT AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan));
  SELECT TOP 500 sv.ma_sv, t.ho_ten, l.ma AS ma_lop, c.ho_ten AS ten_co_van, @hk AS hoc_ky,
    f.gpa_hk, f.tc_dk, f.tc_truot, f.gpa_tl, f.tc_tl, f.tc_f_ton, b.ten AS xep_loai_tl, f.canh_bao, f.ly_do
  FROM dbo.SinhVien sv
  JOIN dbo.TaiKhoan t ON t.id = sv.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = l.nganh_id
  LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id
  JOIN dbo.fn_hoc_vu_nhom(@hk) f ON f.sinh_vien_id = sv.tai_khoan_id
  OUTER APPLY (SELECT TOP 1 ten FROM dbo.sys_xep_loai_hoc_luc WHERE f.gpa_tl >= tu ORDER BY tu DESC) b
  WHERE @hk IS NOT NULL AND sv.trang_thai = 'DANG_HOC' AND f.tc_dk > 0 AND (g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk)
  ORDER BY f.canh_bao DESC, f.gpa_tl, sv.ma_sv;
