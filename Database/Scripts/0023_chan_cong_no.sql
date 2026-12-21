-- Quy tắc chặn khi còn nợ học phí (mặc định, sửa ở bảng cấu hình): có phiếu còn nợ từ 100.000 đ trở lên và quá hạn từ 7 ngày;
-- chặn đăng ký tín chỉ mới và tải bảng điểm. Phòng tài chính có thể cho miễn trừ tạm thời đến một ngày.
ALTER TABLE dbo.sys_cau_hinh_hoc_vu ALTER COLUMN gia_tri DECIMAL(18,2) NOT NULL;
GO
INSERT dbo.sys_cau_hinh_hoc_vu VALUES
('cong_no_chan_so_ngay', 7, N'Chặn khi có phiếu học phí còn nợ quá hạn từ số ngày này'),
('cong_no_chan_so_tien', 100000, N'Chỉ chặn khi số còn nợ của phiếu từ mức này trở lên (đồng)'),
('cong_no_chan_dang_ky', 1, N'1: chặn đăng ký tín chỉ khi còn nợ quá hạn, 0: không chặn'),
('cong_no_chan_bang_diem', 1, N'1: chặn tải bảng điểm khi còn nợ quá hạn, 0: không chặn');
CREATE TABLE dbo.MienTruCongNo (id INT IDENTITY(1,1) PRIMARY KEY, sinh_vien_id INT NOT NULL REFERENCES dbo.TaiKhoan(id), den_ngay DATE NOT NULL, ly_do NVARCHAR(200) NOT NULL,
  is_deleted BIT DEFAULT 0, created_time DATETIME DEFAULT GETDATE(), created_user_id NVARCHAR(36), last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
GO
-- Có một dòng nếu sinh viên đang bị chặn (không có miễn trừ còn hiệu lực), không có dòng nếu không bị chặn
CREATE FUNCTION dbo.fn_bi_chan_cong_no (@sv INT) RETURNS TABLE AS RETURN
SELECT TOP (1) v.hoc_ky, v.con_no AS so_tien_no, DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) AS so_ngay_qua_han
FROM dbo.v_hoc_phi v
WHERE v.sinh_vien_id = @sv AND v.han_dong IS NOT NULL
  AND v.con_no >= (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_so_tien')
  AND DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) >= (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_so_ngay')
  AND NOT EXISTS (SELECT 1 FROM dbo.MienTruCongNo m WHERE m.sinh_vien_id = @sv AND m.is_deleted = 0 AND m.den_ngay >= CAST(GETDATE() AS DATE))
ORDER BY DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) DESC;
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
CREATE PROCEDURE dbo.CongNo_cua_toi @tk INT AS
  SELECT c.hoc_ky, c.so_tien_no, c.so_ngay_qua_han,
    CAST(CASE WHEN (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_dang_ky') = 1 THEN 1 ELSE 0 END AS BIT) AS chan_dang_ky,
    CAST(CASE WHEN (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_bang_diem') = 1 THEN 1 ELSE 0 END AS BIT) AS chan_bang_diem
  FROM dbo.fn_bi_chan_cong_no(@tk) c;
GO
CREATE PROCEDURE dbo.CongNo_bi_chan_select_all AS
  SELECT TOP (500) COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, l.ma AS ma_lop, c.hoc_ky, c.so_tien_no, c.so_ngay_qua_han
  FROM dbo.TaiKhoan u CROSS APPLY dbo.fn_bi_chan_cong_no(u.id) c LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id LEFT JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
  ORDER BY c.so_ngay_qua_han DESC, ma_sv;
GO
CREATE PROCEDURE dbo.MienTru_select_all AS
  SELECT TOP (200) m.id, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, m.den_ngay, m.ly_do
  FROM dbo.MienTruCongNo m JOIN dbo.TaiKhoan u ON u.id = m.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id WHERE m.is_deleted = 0 ORDER BY m.id DESC;
GO
-- id; -2 không có sinh viên với mã này; -3 ngày không hợp lệ (phải từ hôm nay, tối đa 180 ngày)
CREATE PROCEDURE dbo.MienTru_luu @ma_sv NVARCHAR(20), @den_ngay DATE, @ly_do NVARCHAR(200), @tk INT AS
  SET XACT_ABORT ON;
  DECLARE @sv INT = (SELECT tai_khoan_id FROM dbo.SinhVien WHERE ma_sv = @ma_sv), @id INT;
  IF @sv IS NULL RETURN -2;
  IF @den_ngay < CAST(GETDATE() AS DATE) OR @den_ngay > DATEADD(DAY, 180, CAST(GETDATE() AS DATE)) RETURN -3;
  BEGIN TRAN;
  INSERT dbo.MienTruCongNo (sinh_vien_id, den_ngay, ly_do, created_user_id) VALUES (@sv, @den_ngay, @ly_do, @tk);
  SET @id = SCOPE_IDENTITY();
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'MIEN_TRU_CONG_NO', @id, CONCAT(@ma_sv, N' đến ', CONVERT(VARCHAR(10), @den_ngay, 23)));
  COMMIT;
  RETURN @id;
GO
CREATE PROCEDURE dbo.MienTru_delete @id INT, @tk INT AS
  UPDATE dbo.MienTruCongNo SET is_deleted = 1, last_modified_times = GETDATE(), last_modified_user_id = @tk WHERE id = @id AND is_deleted = 0;
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'XOA_MIEN_TRU_CONG_NO', @id);
  RETURN 1;
GO
-- Mỗi lần tải bảng điểm đều ghi nhật ký
CREATE PROCEDURE dbo.HocVu_bang_diem @tk INT AS
  SET NOCOUNT ON;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'CAP_BANG_DIEM', @tk);
  SELECT r.hoc_ky, hp.ma, hp.ten, r.so_tin_chi, r.tong_ket, q.chu, r.he4
  FROM dbo.v_ket_qua_hoc_phan r JOIN dbo.HocPhan hp ON hp.id = r.hoc_phan_id
  OUTER APPLY (SELECT TOP (1) chu FROM dbo.sys_quy_doi_diem WHERE r.tong_ket >= tu ORDER BY tu DESC) q
  WHERE r.sinh_vien_id = @tk ORDER BY r.hoc_ky, hp.ma;
