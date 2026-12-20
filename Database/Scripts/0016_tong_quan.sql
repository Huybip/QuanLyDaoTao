-- Dashboard admin: một lời gọi trả toàn bộ số liệu dạng JSON, đã lọc theo phạm vi của người xem (khoa được xem).
-- Điểm chỉ tính trên lớp đã phê duyệt công bố. Không có dữ liệu lịch sử để tính chênh lệch so với kỳ trước, và chưa có ngày tốt nghiệp nên chưa tính "tốt nghiệp đúng hạn".
CREATE PROCEDURE dbo.TongQuan_select @hoc_ky VARCHAR(20), @tk INT AS
  SET NOCOUNT ON;
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, ISNULL((SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan), (SELECT MAX(hoc_ky) FROM dbo.DotDangKy WHERE is_deleted = 0)));

  SELECT sv.tai_khoan_id AS sv_id, sv.trang_thai, l.khoa_hoc, g.khoa_id, k.ten AS ten_khoa
  INTO #sv FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = l.nganh_id JOIN dbo.Khoa k ON k.id = g.khoa_id
  WHERE g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));

  SELECT s.sv_id, s.khoa_id, f.canh_bao INTO #cb FROM #sv s CROSS APPLY dbo.fn_hoc_vu(s.sv_id, @hk) f WHERE s.trang_thai = 'DANG_HOC' AND f.tc_dk > 0;
  SELECT TOP (6) hoc_ky INTO #hk FROM (SELECT DISTINCT hoc_ky FROM dbo.v_ket_qua_hoc_phan) x ORDER BY hoc_ky DESC;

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
     FROM dbo.v_ket_qua_hoc_phan r WHERE r.hoc_ky = @hk AND r.sinh_vien_id IN (SELECT sv_id FROM #sv) FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS ket_qua,
    (SELECT s.ten_khoa AS ten, COUNT(*) AS tong_sv, SUM(CASE WHEN s.trang_thai = 'DANG_HOC' THEN 1 ELSE 0 END) AS dang_hoc,
       SUM(CASE WHEN s.trang_thai = 'TOT_NGHIEP' THEN 1 ELSE 0 END) AS da_tot_nghiep, SUM(CASE WHEN c.canh_bao = 1 THEN 1 ELSE 0 END) AS canh_bao
     FROM #sv s LEFT JOIN #cb c ON c.sv_id = s.sv_id GROUP BY s.khoa_id, s.ten_khoa ORDER BY s.ten_khoa FOR JSON PATH) AS theo_khoa,
    (SELECT h.hoc_ky,
       (SELECT CAST(100.0 * SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1)) FROM dbo.v_ket_qua_hoc_phan r
        WHERE r.hoc_ky = h.hoc_ky AND r.sinh_vien_id IN (SELECT sv_id FROM #sv)) AS ty_le_dat,
       (SELECT CAST(100.0 * SUM(CASE WHEN f.canh_bao = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1))
        FROM #sv s CROSS APPLY dbo.fn_hoc_vu(s.sv_id, h.hoc_ky) f WHERE s.trang_thai = 'DANG_HOC' AND f.tc_dk > 0) AS ty_le_canh_bao
     FROM #hk h ORDER BY h.hoc_ky FOR JSON PATH) AS xu_huong,
    (SELECT TOP (5) hp.ten, k.ten AS don_vi, COUNT(*) AS so_sv, SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) AS so_truot,
       CAST(100.0 * SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS ty_le_truot
     FROM dbo.v_ket_qua_hoc_phan r JOIN dbo.HocPhan hp ON hp.id = r.hoc_phan_id JOIN dbo.BoMon b ON b.id = hp.bo_mon_id JOIN dbo.Khoa k ON k.id = b.khoa_id
     WHERE r.hoc_ky = @hk AND r.sinh_vien_id IN (SELECT sv_id FROM #sv)
     GROUP BY hp.id, hp.ten, k.ten HAVING COUNT(*) >= 5 ORDER BY ty_le_truot DESC, hp.ten FOR JSON PATH) AS hoc_phan_truot,
    (SELECT TOP (6) t.ten_dang_nhap, n.hanh_dong, n.created_time FROM dbo.sys_nhat_ky n LEFT JOIN dbo.TaiKhoan t ON t.id = n.nguoi_thuc_hien
     WHERE EXISTS (SELECT 1 FROM dbo.sys_quyen q JOIN dbo.TaiKhoan_VaiTro r ON r.vai_tro = q.vai_tro WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'NHAT_KY')
     ORDER BY n.id DESC FOR JSON PATH) AS hoat_dong
  FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS du_lieu;
