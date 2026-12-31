-- Chỉ đọc. Chạy: dotnet run --project Database -- --kiem-tra-du-lieu-gia (trong transaction rồi ROLLBACK).
DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- 1. Số dòng dữ liệu giả theo bảng
SELECT bang, so_dong FROM (
  SELECT 1 AS thu_tu, N'Khoa' AS bang, COUNT(*) AS so_dong FROM dbo.Khoa WHERE created_user_id = @dau
  UNION ALL SELECT 2, N'BoMon', COUNT(*) FROM dbo.BoMon WHERE created_user_id = @dau
  UNION ALL SELECT 3, N'Nganh', COUNT(*) FROM dbo.Nganh WHERE created_user_id = @dau
  UNION ALL SELECT 4, N'PhongHoc', COUNT(*) FROM dbo.PhongHoc WHERE created_user_id = @dau
  UNION ALL SELECT 5, N'HocPhan', COUNT(*) FROM dbo.HocPhan WHERE created_user_id = @dau
  UNION ALL SELECT 6, N'DotDangKy', COUNT(*) FROM dbo.DotDangKy WHERE created_user_id = @dau
  UNION ALL SELECT 7, N'TaiKhoan', COUNT(*) FROM dbo.TaiKhoan WHERE created_user_id = @dau
  UNION ALL SELECT 8, N'LopHanhChinh', COUNT(*) FROM dbo.LopHanhChinh WHERE created_user_id = @dau
  UNION ALL SELECT 9, N'SinhVien', COUNT(*) FROM dbo.SinhVien WHERE created_user_id = @dau
  UNION ALL SELECT 10, N'LopHocPhan', COUNT(*) FROM dbo.LopHocPhan WHERE created_user_id = @dau
  UNION ALL SELECT 11, N'LichHoc', COUNT(*) FROM dbo.LichHoc WHERE lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau)
  UNION ALL SELECT 12, N'DangKyHocPhan', COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id IN (SELECT id FROM dbo.LopHocPhan WHERE created_user_id = @dau)
  UNION ALL SELECT 13, N'DiemSinhVien', COUNT(*) FROM dbo.DiemSinhVien WHERE last_modified_user_id = @dau
  UNION ALL SELECT 14, N'LichThi', COUNT(*) FROM dbo.LichThi WHERE created_user_id = @dau
  UNION ALL SELECT 15, N'PhongThi', COUNT(*) FROM dbo.PhongThi WHERE lich_thi_id IN (SELECT id FROM dbo.LichThi WHERE created_user_id = @dau)
  UNION ALL SELECT 16, N'ThiSinh', COUNT(*) FROM dbo.ThiSinh WHERE phong_thi_id IN (SELECT p.id FROM dbo.PhongThi p JOIN dbo.LichThi t ON t.id = p.lich_thi_id WHERE t.created_user_id = @dau)
  UNION ALL SELECT 17, N'DonGiaTinChi (có đánh dấu)', COUNT(*) FROM dbo.DonGiaTinChi WHERE created_user_id = @dau
  UNION ALL SELECT 18, N'MienGiam', COUNT(*) FROM dbo.MienGiam WHERE created_user_id = @dau
  UNION ALL SELECT 19, N'PhieuHocPhi', COUNT(*) FROM dbo.PhieuHocPhi WHERE sinh_vien_id IN (SELECT id FROM dbo.TaiKhoan WHERE created_user_id = @dau)
  UNION ALL SELECT 20, N'ThanhToan', COUNT(*) FROM dbo.ThanhToan WHERE phieu_id IN (SELECT id FROM dbo.PhieuHocPhi WHERE sinh_vien_id IN (SELECT id FROM dbo.TaiKhoan WHERE created_user_id = @dau))) x ORDER BY thu_tu;

-- 2. Số đối tượng database theo loại (phải giống nhau trước và sau khi sinh)
SELECT type_desc, COUNT(*) AS so_doi_tuong FROM sys.objects GROUP BY type_desc ORDER BY type_desc;

-- 3. Các kiểm tra toàn vẹn: so_vi_pham phải bằng 0
SELECT N'Trùng phòng cùng giờ trong học kỳ' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT a.id FROM dbo.LichHoc a JOIN dbo.LopHocPhan la ON la.id = a.lop_id JOIN dbo.LichHoc b ON b.id > a.id AND b.phong_id = a.phong_id JOIN dbo.LopHocPhan lb ON lb.id = b.lop_id AND lb.hoc_ky = la.hoc_ky WHERE a.thu = b.thu AND a.tiet_bat_dau <= b.tiet_bat_dau + b.so_tiet - 1 AND b.tiet_bat_dau <= a.tiet_bat_dau + a.so_tiet - 1) x
UNION ALL
SELECT N'Trùng giảng viên cùng giờ trong học kỳ' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT a.id FROM dbo.LichHoc a JOIN dbo.LopHocPhan la ON la.id = a.lop_id JOIN dbo.LichHoc b ON b.id > a.id JOIN dbo.LopHocPhan lb ON lb.id = b.lop_id AND lb.hoc_ky = la.hoc_ky AND lb.giang_vien_id = la.giang_vien_id WHERE a.thu = b.thu AND a.tiet_bat_dau <= b.tiet_bat_dau + b.so_tiet - 1 AND b.tiet_bat_dau <= a.tiet_bat_dau + a.so_tiet - 1) x
UNION ALL
SELECT N'Sinh viên trùng lịch học' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT ka.sinh_vien_id FROM dbo.DangKyHocPhan ka JOIN dbo.DangKyHocPhan kb ON kb.sinh_vien_id = ka.sinh_vien_id AND kb.lop_id > ka.lop_id AND kb.huy_time IS NULL JOIN dbo.LopHocPhan la ON la.id = ka.lop_id JOIN dbo.LopHocPhan lb ON lb.id = kb.lop_id AND lb.hoc_ky = la.hoc_ky JOIN dbo.LichHoc a ON a.lop_id = ka.lop_id JOIN dbo.LichHoc b ON b.lop_id = kb.lop_id WHERE ka.huy_time IS NULL AND a.thu = b.thu AND a.tiet_bat_dau <= b.tiet_bat_dau + b.so_tiet - 1 AND b.tiet_bat_dau <= a.tiet_bat_dau + a.so_tiet - 1) x
UNION ALL
SELECT N'Lớp vượt sĩ số tối đa' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT l.id FROM dbo.LopHocPhan l WHERE (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = l.id AND huy_time IS NULL) > l.si_so_toi_da) x
UNION ALL
SELECT N'Phòng nhỏ hơn sĩ số tối đa của lớp' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT s.id FROM dbo.LichHoc s JOIN dbo.LopHocPhan l ON l.id = s.lop_id JOIN dbo.PhongHoc p ON p.id = s.phong_id WHERE p.suc_chua < l.si_so_toi_da) x
UNION ALL
SELECT N'Sinh viên vượt tín chỉ tối đa của đợt' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT k.sinh_vien_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.DotDangKy d ON d.hoc_ky = l.hoc_ky WHERE k.huy_time IS NULL GROUP BY k.sinh_vien_id, l.hoc_ky, d.tin_chi_toi_da HAVING SUM(h.so_tin_chi) > d.tin_chi_toi_da) x
UNION ALL
SELECT N'Đăng ký trùng học phần trong một học kỳ' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT k.sinh_vien_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id WHERE k.huy_time IS NULL GROUP BY k.sinh_vien_id, l.hoc_ky, l.hoc_phan_id HAVING COUNT(*) > 1) x
UNION ALL
SELECT N'Lớp ở học phần chưa duyệt' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT l.id FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE h.trang_thai <> 'DA_DUYET') x
UNION ALL
SELECT N'Lớp chờ duyệt hoặc đã duyệt còn thiếu điểm' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT k.id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id WHERE k.huy_time IS NULL AND l.trang_thai_diem <> 'NHAP' AND (d.diem_cc IS NULL OR d.diem_gk IS NULL OR d.diem_ck IS NULL)) x
UNION ALL
SELECT N'Hồ sơ sinh viên của tài khoản không có vai trò Sinh viên' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT s.id FROM dbo.SinhVien s WHERE NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro r WHERE r.tai_khoan_id = s.tai_khoan_id AND r.vai_tro = 'SINH_VIEN')) x
UNION ALL
SELECT N'Cố vấn của lớp không có vai trò Cố vấn học tập' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT l.id FROM dbo.LopHanhChinh l WHERE l.co_van_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro r WHERE r.tai_khoan_id = l.co_van_id AND r.vai_tro = 'CO_VAN_HOC_TAP')) x
UNION ALL
SELECT N'Giảng viên của lớp không có vai trò Giảng viên' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT l.id FROM dbo.LopHocPhan l WHERE l.giang_vien_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro r WHERE r.tai_khoan_id = l.giang_vien_id AND r.vai_tro = 'GIANG_VIEN')) x
UNION ALL
SELECT N'Phòng thi trùng ngày, ca' AS kiem_tra, COUNT(*) AS so_vi_pham FROM (SELECT a.id FROM dbo.PhongThi a JOIN dbo.LichThi ta ON ta.id = a.lich_thi_id JOIN dbo.PhongThi b ON b.id > a.id AND b.phong_id = a.phong_id JOIN dbo.LichThi tb ON tb.id = b.lich_thi_id AND tb.ngay_thi = ta.ngay_thi AND tb.ca_thi = ta.ca_thi) x
UNION ALL
SELECT N'Sinh viên thi trùng ngày, ca', COUNT(*) FROM (SELECT k.sinh_vien_id FROM dbo.ThiSinh ts JOIN dbo.DangKyHocPhan k ON k.id = ts.dang_ky_id JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id JOIN dbo.LichThi t ON t.id = p.lich_thi_id GROUP BY k.sinh_vien_id, t.ngay_thi, t.ca_thi HAVING COUNT(*) > 1) x
UNION ALL
SELECT N'Phòng thi vượt số thí sinh tối đa', COUNT(*) FROM (SELECT p.id FROM dbo.PhongThi p WHERE (SELECT COUNT(*) FROM dbo.ThiSinh WHERE phong_thi_id = p.id) > p.so_thi_sinh_toi_da) x
UNION ALL
SELECT N'Lịch thi đã công bố nhưng chưa xếp đủ chỗ', COUNT(*) FROM (SELECT t.id FROM dbo.LichThi t WHERE t.trang_thai = 'CONG_BO' AND (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = t.lop_id AND huy_time IS NULL) <> (SELECT COUNT(*) FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id WHERE p.lich_thi_id = t.id)) x
UNION ALL
SELECT N'Phiếu học phí có tổng thanh toán vượt số phải đóng', COUNT(*) FROM (SELECT f.id FROM dbo.PhieuHocPhi f JOIN dbo.ThanhToan p ON p.phieu_id = f.id GROUP BY f.id, f.phai_dong HAVING SUM(p.so_tien) > f.phai_dong) x
UNION ALL
SELECT N'Phiếu học phí sai số tiền phải đóng', COUNT(*) FROM (SELECT f.id FROM dbo.PhieuHocPhi f WHERE f.phai_dong <> ROUND(f.tong_tin_chi * f.don_gia * (100 - f.mien_giam) / 100, 0)) x
UNION ALL
SELECT N'Phiếu học phí chưa thanh toán lệch tín chỉ đã đăng ký', COUNT(*) FROM (SELECT f.id FROM dbo.PhieuHocPhi f WHERE NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id)
  AND f.tong_tin_chi <> (SELECT ISNULL(SUM(h.so_tin_chi), 0) FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.hoc_ky = f.hoc_ky JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE k.sinh_vien_id = f.sinh_vien_id AND k.huy_time IS NULL)) x
UNION ALL
SELECT N'Giao dịch online thành công không khớp thanh toán', COUNT(*) FROM (SELECT g.id FROM dbo.GiaoDichOnline g LEFT JOIN dbo.ThanhToan p ON p.id = g.thanh_toan_id
  WHERE g.trang_thai = 'THANH_CONG' AND (p.id IS NULL OR p.so_tien <> g.so_tien OR p.phieu_id <> g.phieu_id)) x
UNION ALL
SELECT N'Trạng thái tốt nghiệp không khớp hồ sơ công nhận', COUNT(*) FROM (
  SELECT s.id FROM dbo.SinhVien s WHERE s.created_user_id = @dau AND s.trang_thai = 'TOT_NGHIEP' AND NOT EXISTS (SELECT 1 FROM dbo.TotNghiep t WHERE t.sinh_vien_id = s.tai_khoan_id)
  UNION ALL SELECT s.id FROM dbo.SinhVien s JOIN dbo.TotNghiep t ON t.sinh_vien_id = s.tai_khoan_id WHERE s.created_user_id = @dau AND s.trang_thai <> 'TOT_NGHIEP') x
UNION ALL
SELECT N'Chương trình đào tạo chứa học phần chưa duyệt', COUNT(*) FROM (SELECT c.hoc_phan_id FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan h ON h.id = c.hoc_phan_id WHERE h.trang_thai <> 'DA_DUYET') x
UNION ALL
SELECT N'Tiên quyết tạo vòng lặp trực tiếp', COUNT(*) FROM (SELECT a.hoc_phan_id FROM dbo.HocPhanTienQuyet a JOIN dbo.HocPhanTienQuyet b ON b.hoc_phan_id = a.tien_quyet_id AND b.tien_quyet_id = a.hoc_phan_id) x
UNION ALL
SELECT N'Số lớp hành chính không đúng 24', CASE WHEN COUNT(*) = 24 THEN 0 ELSE 1 END FROM dbo.LopHanhChinh WHERE created_user_id = @dau
UNION ALL
SELECT N'Số sinh viên không đúng 480', CASE WHEN COUNT(*) = 480 THEN 0 ELSE 1 END FROM dbo.SinhVien WHERE created_user_id = @dau
UNION ALL
SELECT N'Mã sinh viên không khớp khóa K17-K20', COUNT(*)
FROM dbo.SinhVien s JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id
WHERE s.created_user_id = @dau AND (
  l.khoa_hoc NOT BETWEEN 17 AND 20 OR LEN(s.ma_sv) <> 7
  OR LEFT(s.ma_sv, 2) <> RIGHT(CONCAT(N'0', l.khoa_hoc + 6), 2)
  OR TRY_CONVERT(INT, SUBSTRING(s.ma_sv, 3, 5)) IS NULL
  OR TRY_CONVERT(INT, SUBSTRING(s.ma_sv, 3, 5)) NOT BETWEEN 1001 AND 1120)
UNION ALL
SELECT N'Mã sinh viên giả bị trùng', COUNT(*) FROM (
  SELECT s.ma_sv FROM dbo.SinhVien s WHERE s.created_user_id = @dau GROUP BY s.ma_sv HAVING COUNT(*) > 1
) x
UNION ALL
SELECT N'Sinh viên K17-K19 thiếu điểm tại học kỳ bắt đầu', COUNT(*)
FROM dbo.SinhVien s JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id
WHERE s.created_user_id = @dau AND l.khoa_hoc BETWEEN 17 AND 19
  AND NOT EXISTS (
    SELECT 1 FROM dbo.v_ket_qua_hoc_phan r
    WHERE r.sinh_vien_id = s.tai_khoan_id
      AND r.hoc_ky = CASE l.khoa_hoc
        WHEN 17 THEN '2023-2024.1'
        WHEN 18 THEN '2024-2025.1'
        ELSE '2025-2026.1'
      END
  )
UNION ALL
SELECT N'Học kỳ đang mở có điểm giả', COUNT(*)
FROM dbo.DiemSinhVien d
JOIN dbo.DangKyHocPhan k ON k.id = d.dang_ky_id
JOIN dbo.LopHocPhan l ON l.id = k.lop_id
WHERE l.created_user_id = @dau AND l.hoc_ky = '2026-2027.1';
