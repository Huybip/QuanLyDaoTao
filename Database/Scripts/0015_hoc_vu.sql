-- Ngưỡng cảnh báo học vụ: mặc định theo quy chế đào tạo tín chỉ đã dùng lâu năm (QĐ 43/2007 sửa bởi TT 57/2012).
-- Quy chế mới (TT 56/2026/TT-BGDĐT) giao trường tự quy định chi tiết: đối chiếu và sửa các giá trị này theo quy chế của trường.
CREATE TABLE dbo.sys_cau_hinh_hoc_vu (ma VARCHAR(40) PRIMARY KEY, gia_tri DECIMAL(5,2) NOT NULL, mo_ta NVARCHAR(200) NOT NULL);
INSERT dbo.sys_cau_hinh_hoc_vu VALUES
('gpa_hk_ky_dau', 0.80, N'Cảnh báo nếu điểm TB học kỳ (hệ 4) dưới mức này ở học kỳ đầu của khóa'),
('gpa_hk_ky_sau', 1.00, N'Cảnh báo nếu điểm TB học kỳ (hệ 4) dưới mức này ở các học kỳ tiếp theo'),
('gpa_tl_nam1', 1.20, N'Cảnh báo nếu điểm TB tích lũy dưới mức này ở năm thứ nhất'),
('gpa_tl_nam2', 1.40, N'Như trên, năm thứ hai'),
('gpa_tl_nam3', 1.60, N'Như trên, năm thứ ba'),
('gpa_tl_nam4', 1.80, N'Như trên, năm thứ tư trở đi'),
('tc_f_ton_dong_toi_da', 24, N'Cảnh báo nếu tổng tín chỉ học phần còn điểm F (chưa học lại đạt) vượt mức này');
-- Xếp loại học lực theo điểm TB hệ 4 (TT 56/2026/TT-BGDĐT, Điều 13)
CREATE TABLE dbo.sys_xep_loai_hoc_luc (tu DECIMAL(3,2) PRIMARY KEY, ten NVARCHAR(30) NOT NULL);
INSERT dbo.sys_xep_loai_hoc_luc VALUES (3.60, N'Xuất sắc'), (3.20, N'Giỏi'), (2.50, N'Khá'), (2.00, N'Trung bình'), (1.00, N'Yếu'), (0, N'Kém');
INSERT dbo.sys_chuc_nang VALUES ('CANH_BAO', N'Cảnh báo học vụ', 32, 0, 0);
INSERT dbo.sys_quyen VALUES ('PHONG_DAO_TAO', 'CANH_BAO'), ('KHOA', 'CANH_BAO'), ('CO_VAN_HOC_TAP', 'CANH_BAO'), ('QUAN_TRI', 'CANH_BAO');
GO
-- Mỗi dòng: một sinh viên, một lớp học phần đã được phê duyệt điểm và đủ ba điểm thành phần
CREATE VIEW dbo.v_ket_qua_hoc_phan AS
SELECT k.sinh_vien_id, l.hoc_ky, l.hoc_phan_id, h.so_tin_chi, x.tong_ket, q.he4
FROM dbo.DangKyHocPhan k
JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.trang_thai_diem = 'DA_DUYET'
JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id AND d.diem_cc IS NOT NULL AND d.diem_gk IS NOT NULL AND d.diem_ck IS NOT NULL
CROSS APPLY (SELECT CAST(ROUND((d.diem_cc * l.trong_so_cc + d.diem_gk * l.trong_so_gk + d.diem_ck * l.trong_so_ck) / 100.0, 1) AS DECIMAL(3,1)) AS tong_ket) x
CROSS APPLY (SELECT TOP 1 he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q
WHERE k.huy_time IS NULL;
GO
-- Điểm TB học kỳ tính trên mọi học phần của kỳ; điểm TB tích lũy lấy lần học điểm cao nhất của mỗi học phần.
-- Năm thứ = (số học kỳ đã có điểm + 1) / 2. Tín chỉ tích lũy là tín chỉ học phần đạt (hệ 4 từ 1.0).
CREATE FUNCTION dbo.fn_hoc_vu (@sv INT, @hk VARCHAR(20)) RETURNS TABLE AS RETURN
SELECT r.so_hoc_ky, r.gpa_hk, r.tc_dk, r.tc_truot, r.gpa_tl, r.tc_tl, r.tc_f_ton,
  CAST(CASE WHEN r.tc_dk > 0 AND (r.gpa_hk < r.nguong_hk OR r.gpa_tl < r.nguong_tl OR r.tc_f_ton > r.nguong_f) THEN 1 ELSE 0 END AS BIT) AS canh_bao,
  CONCAT(CASE WHEN r.gpa_hk < r.nguong_hk THEN CONCAT(N'Điểm TB học kỳ dưới ', r.nguong_hk, N'. ') END,
         CASE WHEN r.gpa_tl < r.nguong_tl THEN CONCAT(N'Điểm TB tích lũy dưới ', r.nguong_tl, N'. ') END,
         CASE WHEN r.tc_f_ton > r.nguong_f THEN CONCAT(N'Tín chỉ F tồn đọng ', r.tc_f_ton, N' (tối đa ', CAST(r.nguong_f AS INT), N').') END) AS ly_do
FROM (
  SELECT hk.so_hoc_ky, hk.gpa_hk, hk.tc_dk, hk.tc_truot, tl.gpa_tl, tl.tc_tl, tl.tc_f_ton,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = CASE WHEN hk.so_hoc_ky <= 1 THEN 'gpa_hk_ky_dau' ELSE 'gpa_hk_ky_sau' END) AS nguong_hk,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = CONCAT('gpa_tl_nam', CASE WHEN (hk.so_hoc_ky + 1) / 2 > 4 THEN 4 ELSE (hk.so_hoc_ky + 1) / 2 END)) AS nguong_tl,
    (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tc_f_ton_dong_toi_da') AS nguong_f
  FROM (SELECT (SELECT COUNT(DISTINCT hoc_ky) FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky <= @hk) AS so_hoc_ky,
          CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_hk,
          ISNULL(SUM(so_tin_chi), 0) AS tc_dk, ISNULL(SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END), 0) AS tc_truot
        FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky = @hk) hk
  CROSS JOIN (SELECT CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
          ISNULL(SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END), 0) AS tc_tl, ISNULL(SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END), 0) AS tc_f_ton
        FROM (SELECT he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn
              FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky <= @hk) x WHERE x.rn = 1) tl
) r;
GO
CREATE PROCEDURE dbo.HocVu_hoc_ky AS SELECT DISTINCT hoc_ky FROM dbo.v_ket_qua_hoc_phan ORDER BY hoc_ky DESC;
GO
CREATE PROCEDURE dbo.HocVu_cua_toi @tk INT AS
  SELECT h.hoc_ky, f.gpa_hk, f.tc_dk, f.tc_truot, f.gpa_tl, f.tc_tl, f.tc_f_ton, a.ten AS xep_loai_hk, b.ten AS xep_loai_tl, f.canh_bao, f.ly_do
  FROM (SELECT DISTINCT hoc_ky FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @tk) h
  CROSS APPLY dbo.fn_hoc_vu(@tk, h.hoc_ky) f
  OUTER APPLY (SELECT TOP 1 ten FROM dbo.sys_xep_loai_hoc_luc WHERE f.gpa_hk >= tu ORDER BY tu DESC) a
  OUTER APPLY (SELECT TOP 1 ten FROM dbo.sys_xep_loai_hoc_luc WHERE f.gpa_tl >= tu ORDER BY tu DESC) b
  ORDER BY h.hoc_ky DESC;
GO
-- Phạm vi như danh sách sinh viên: Khoa theo ngành của khoa, Cố vấn theo lớp phụ trách, Phòng đào tạo toàn trường
CREATE PROCEDURE dbo.HocVu_canh_bao @hoc_ky VARCHAR(20), @tk INT AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan));
  SELECT TOP 500 sv.ma_sv, t.ho_ten, l.ma AS ma_lop, c.ho_ten AS ten_co_van, @hk AS hoc_ky,
    f.gpa_hk, f.tc_dk, f.tc_truot, f.gpa_tl, f.tc_tl, f.tc_f_ton, b.ten AS xep_loai_tl, f.canh_bao, f.ly_do
  FROM dbo.SinhVien sv
  JOIN dbo.TaiKhoan t ON t.id = sv.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh g ON g.id = l.nganh_id
  LEFT JOIN dbo.TaiKhoan c ON c.id = l.co_van_id
  CROSS APPLY dbo.fn_hoc_vu(sv.tai_khoan_id, @hk) f
  OUTER APPLY (SELECT TOP 1 ten FROM dbo.sys_xep_loai_hoc_luc WHERE f.gpa_tl >= tu ORDER BY tu DESC) b
  WHERE @hk IS NOT NULL AND sv.trang_thai = 'DANG_HOC' AND f.tc_dk > 0 AND (g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk)
  ORDER BY f.canh_bao DESC, f.gpa_tl, sv.ma_sv;
