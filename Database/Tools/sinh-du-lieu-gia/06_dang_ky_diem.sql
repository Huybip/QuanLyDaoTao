DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Học phần đã duyệt; mỗi học phần một lớp mỗi học kỳ, mỗi lớp một buổi 3 tiết/tuần.
-- Mỗi lớp một ô lịch (thứ, tiết) riêng nên không thể trùng phòng, giảng viên hay sinh viên.
SELECT hp.id AS hp_id, hp.ma, hp.bo_mon_id, b.khoa_id, ROW_NUMBER() OVER (ORDER BY hp.ma) AS k
INTO #hp FROM dbo.HocPhan hp JOIN dbo.BoMon b ON b.id = hp.bo_mon_id WHERE hp.created_user_id = @dau AND hp.trang_thai = 'DA_DUYET';
SELECT * INTO #hk FROM (VALUES
  ('2023-2024.1', N'2324.1', 17, 1), ('2023-2024.2', N'2324.2', 17, 1),
  ('2024-2025.1', N'2425.1', 18, 1), ('2024-2025.2', N'2425.2', 18, 1),
  ('2025-2026.1', N'2526.1', 19, 1), ('2025-2026.2', N'2526.2', 19, 1),
  ('2026-2027.1', N'2627.1', 20, 0)
) v(hoc_ky, hau, khoa_hoc_toi_da, qua_khu);

INSERT dbo.LopHocPhan (ma, hoc_phan_id, hoc_ky, si_so_toi_da, giang_vien_id, trong_so_cc, trong_so_gk, trong_so_ck, trang_thai_diem, created_user_id)
SELECT CONCAT(h.ma, N'.', x.hau), h.hp_id, x.hoc_ky, 45, gv.id,
  10, 30 + 10 * ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|tl', h.ma, '|', x.hoc_ky))) & 2147483647) % 2), 60 - 10 * ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|tl', h.ma, '|', x.hoc_ky))) & 2147483647) % 2),
  CASE WHEN x.qua_khu = 1 THEN
    CASE WHEN x.hoc_ky = '2025-2026.2' AND h.k % 11 = 0 THEN 'CHO_DUYET' ELSE 'DA_DUYET' END
    ELSE 'NHAP' END, @dau
FROM #hp h CROSS JOIN #hk x
CROSS APPLY (SELECT TOP 1 t.id FROM dbo.TaiKhoan t JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'GIANG_VIEN'
             WHERE t.bo_mon_id = h.bo_mon_id AND t.created_user_id = @dau ORDER BY CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|gv|', h.ma, t.id)))) gv;

INSERT dbo.LichHoc (lop_id, thu, tiet_bat_dau, so_tiet, phong_id)
SELECT l.id, 2 + (h.k - 1) / 4, 1 + ((h.k - 1) % 4) * 3, 3, p.id
FROM dbo.LopHocPhan l JOIN #hp h ON h.hp_id = l.hoc_phan_id
CROSS APPLY (SELECT TOP 1 id FROM dbo.PhongHoc WHERE created_user_id = @dau ORDER BY CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|ph|', l.id, id)))) p
WHERE l.created_user_id = @dau;

-- Sinh viên chọn 5 lớp của khoa mình mỗi học kỳ. Học kỳ hiện tại: khoảng 2/3 sinh viên đã đăng ký, số còn lại để thử đăng ký.
SELECT sv.tai_khoan_id AS sv_id, g.khoa_id, lh.khoa_hoc INTO #svk FROM dbo.SinhVien sv
JOIN dbo.LopHanhChinh lh ON lh.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = lh.nganh_id WHERE sv.created_user_id = @dau;

INSERT dbo.DangKyHocPhan (sinh_vien_id, lop_id, created_time)
SELECT r.sv_id, r.lop_id, r.thoi_gian FROM (
  SELECT s.sv_id, l.id AS lop_id,
    ROW_NUMBER() OVER (PARTITION BY s.sv_id, l.hoc_ky ORDER BY CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|dk|', s.sv_id, N'|', l.id)))) AS rn,
    CASE WHEN l.trang_thai_diem = 'NHAP' THEN DATEADD(DAY, -1, GETDATE()) ELSE DATEADD(DAY, 1, d.tu_ngay) END AS thoi_gian
  FROM #svk s JOIN #hp h ON h.khoa_id = s.khoa_id JOIN dbo.LopHocPhan l ON l.hoc_phan_id = h.hp_id AND l.created_user_id = @dau
  JOIN #hk x ON x.hoc_ky = l.hoc_ky AND x.khoa_hoc_toi_da >= s.khoa_hoc
  JOIN dbo.DotDangKy d ON d.hoc_ky = l.hoc_ky AND d.created_user_id = @dau
  WHERE l.trang_thai_diem <> 'NHAP' OR (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|hk', s.sv_id))) & 2147483647) % 3 <> 0
) r WHERE r.rn <= 5;

-- Điểm giả cho các học kỳ đã kết thúc; K17 bắt đầu từ 2023-2024.1, K18 từ 2024-2025.1, K19 từ 2025-2026.1.
-- Kỳ 2026-2027.1 vẫn mở nên không sinh điểm; khoảng 1/8 sinh viên có điểm thành phần thấp để thử cảnh báo.
INSERT dbo.DiemSinhVien (dang_ky_id, diem_cc, diem_gk, diem_ck, last_modified_user_id)
SELECT k.id, d.cc, d.gk, d.ck, @dau
FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.created_user_id = @dau AND l.trang_thai_diem <> 'NHAP'
CROSS APPLY (SELECT CASE WHEN (CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|yeu', '|', k.sinh_vien_id))) & 2147483647) % 8 = 0 THEN 1 ELSE 0 END AS yeu) y
CROSS APPLY (SELECT CASE WHEN y.yeu = 1 THEN 1.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|cc', '|', k.id))) & 2147483647) % 51) / 10.0 ELSE 2.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|cc', '|', k.id))) & 2147483647) % 81) / 10.0 END AS cc,
  CASE WHEN y.yeu = 1 THEN 1.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|gk', '|', k.id))) & 2147483647) % 51) / 10.0 ELSE 2.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|gk', '|', k.id))) & 2147483647) % 81) / 10.0 END AS gk,
  CASE WHEN y.yeu = 1 THEN 1.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|ck', '|', k.id))) & 2147483647) % 51) / 10.0 ELSE 2.0 + ((CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|ck', '|', k.id))) & 2147483647) % 81) / 10.0 END AS ck) d;
DROP TABLE #svk, #hk, #hp;
