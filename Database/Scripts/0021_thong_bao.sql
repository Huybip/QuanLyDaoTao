-- Thông tin liên hệ để gửi thông báo
ALTER TABLE dbo.TaiKhoan ADD email NVARCHAR(200) NULL, so_dien_thoai VARCHAR(20) NULL;
-- Mỗi sự kiện gửi tới mỗi người trên mỗi kênh đúng một lần (khoa_trung duy nhất). Gửi email/SMS cho loại nào cấu hình ở bảng dưới.
CREATE TABLE dbo.sys_cau_hinh_thong_bao (loai VARCHAR(30) PRIMARY KEY, gui_email BIT NOT NULL, gui_sms BIT NOT NULL, mo_ta NVARCHAR(200) NOT NULL);
INSERT dbo.sys_cau_hinh_thong_bao VALUES
('HOC_PHI_SAP_HAN', 1, 0, N'Nhắc đóng học phí khi còn 3 ngày đến hạn'), ('HOC_PHI_QUA_HAN', 1, 1, N'Báo học phí quá hạn'),
('LICH_THI', 1, 1, N'Báo lịch thi (phòng, số báo danh) khi lịch được công bố'), ('CANH_BAO_HOC_VU', 1, 0, N'Báo sinh viên và cố vấn khi bị cảnh báo học vụ');
CREATE TABLE dbo.ThongBao (id BIGINT IDENTITY(1,1) PRIMARY KEY, khoa_trung NVARCHAR(120) NOT NULL UNIQUE, loai VARCHAR(30) NOT NULL,
  kenh VARCHAR(5) NOT NULL CHECK (kenh IN ('EMAIL','SMS')), nguoi_nhan_id INT NOT NULL REFERENCES dbo.TaiKhoan(id), dia_chi NVARCHAR(200) NOT NULL,
  tieu_de NVARCHAR(200) NOT NULL, noi_dung NVARCHAR(1000) NOT NULL,
  trang_thai VARCHAR(8) NOT NULL DEFAULT 'CHO' CHECK (trang_thai IN ('CHO','DANG_GUI','DA_GUI','LOI','BO_QUA')),
  so_lan_thu INT NOT NULL DEFAULT 0, lan_thu_tiep DATETIME NULL, lan_thu_cuoi DATETIME NULL, loi NVARCHAR(300) NULL,
  created_time DATETIME NOT NULL DEFAULT GETDATE(), gui_luc DATETIME NULL);
CREATE INDEX IX_ThongBao_trang_thai ON dbo.ThongBao (trang_thai, kenh, lan_thu_tiep);
INSERT dbo.sys_chuc_nang VALUES ('THONG_BAO', N'Thông báo: xem hàng đợi email/SMS', 35, 0, 0), ('THONG_BAO_SUA', N'Thông báo: quét tạo thông báo, gửi lại', 36, 0, 0);
INSERT dbo.sys_quyen VALUES ('QUAN_TRI', 'THONG_BAO'), ('QUAN_TRI', 'THONG_BAO_SUA'), ('PHONG_DAO_TAO', 'THONG_BAO');
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_luu
  @id INT, @ten_dang_nhap NVARCHAR(100), @ho_ten NVARCHAR(200), @mat_khau_hash NVARCHAR(200) = NULL,
  @vai_tro VARCHAR(500), @bi_khoa BIT, @nguoi_thuc_hien INT, @email NVARCHAR(200) = NULL, @so_dien_thoai VARCHAR(20) = NULL AS
  SET NOCOUNT ON; SET XACT_ABORT ON;
  DECLARE @r TABLE (ma VARCHAR(30) PRIMARY KEY);
  INSERT @r SELECT DISTINCT value FROM STRING_SPLIT(@vai_tro, ',') WHERE value <> '';
  IF NOT EXISTS (SELECT 1 FROM @r)
     OR EXISTS (SELECT 1 FROM @r r WHERE NOT EXISTS (SELECT 1 FROM dbo.sys_vai_tro v WHERE v.ma = r.ma AND v.la_he_thong_ngoai = 0))
     RETURN -2;
  IF @id = @nguoi_thuc_hien AND (@bi_khoa = 1 OR NOT EXISTS (SELECT 1 FROM @r WHERE ma = 'QUAN_TRI')) RETURN -3;
  BEGIN TRAN;
  IF @id = 0
  BEGIN
    IF EXISTS (SELECT 1 FROM dbo.TaiKhoan WITH (UPDLOCK, HOLDLOCK) WHERE ten_dang_nhap = @ten_dang_nhap)
    BEGIN ROLLBACK; RETURN -1; END
    INSERT dbo.TaiKhoan (ten_dang_nhap, mat_khau_hash, ho_ten, bi_khoa, created_user_id, email, so_dien_thoai)
    VALUES (@ten_dang_nhap, @mat_khau_hash, @ho_ten, @bi_khoa, @nguoi_thuc_hien, NULLIF(@email, N''), NULLIF(@so_dien_thoai, ''));
    SET @id = SCOPE_IDENTITY();
  END
  ELSE
  BEGIN
    UPDATE dbo.TaiKhoan SET ho_ten = @ho_ten, bi_khoa = @bi_khoa, email = NULLIF(@email, N''), so_dien_thoai = NULLIF(@so_dien_thoai, ''),
      mat_khau_hash = ISNULL(@mat_khau_hash, mat_khau_hash), phien_ban = phien_ban + 1,
      so_lan_sai = 0, khoa_den = NULL, last_modified_times = GETDATE(), last_modified_user_id = @nguoi_thuc_hien
    WHERE id = @id AND ISNULL(is_deleted, 0) = 0;
    IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -4; END
  END
  DELETE dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @id;
  INSERT dbo.TaiKhoan_VaiTro SELECT @id, ma FROM @r;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung)
  VALUES (@nguoi_thuc_hien, 'LUU_TAI_KHOAN', @id, CONCAT(N'vai_tro=', @vai_tro, N'; bi_khoa=', @bi_khoa,
    CASE WHEN @mat_khau_hash IS NULL THEN N'' ELSE N'; dat_mat_khau' END));
  COMMIT;
  RETURN @id;
GO
CREATE OR ALTER PROCEDURE dbo.TaiKhoan_select_all @search_key NVARCHAR(100), @page_index INT, @page_size INT AS
  SELECT t.id, t.ten_dang_nhap, t.ho_ten, t.bi_khoa, t.khoa_id, t.bo_mon_id, t.email, t.so_dien_thoai, COUNT(*) OVER () AS total_count,
    (SELECT STRING_AGG(vai_tro, ',') FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = t.id) AS vai_tro
  FROM dbo.TaiKhoan t
  WHERE ISNULL(t.is_deleted, 0) = 0
    AND (@search_key = N'' OR CHARINDEX(@search_key, t.ten_dang_nhap) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY t.id
  OFFSET @page_index * @page_size ROWS FETCH NEXT @page_size ROWS ONLY;
GO
-- Quét các sự kiện cần báo và đưa vào hàng đợi (chưa gửi). Chạy lại nhiều lần không tạo trùng. Trả số thông báo mới.
CREATE PROCEDURE dbo.ThongBao_tao_tu_dong AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @n INT = 0, @hom_nay DATE = CAST(GETDATE() AS DATE), @hk VARCHAR(20) = (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan);
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'ThongBaoQuet', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 0;
  IF @r < 0 BEGIN ROLLBACK; RETURN 0; END
  CREATE TABLE #sk (loai VARCHAR(30), khoa NVARCHAR(100), nguoi_id INT, tieu_de NVARCHAR(200), noi_dung NVARCHAR(1000));
  INSERT #sk SELECT 'HOC_PHI_SAP_HAN', CONCAT(N'HP-SAPHAN-', v.id, N'-', CONVERT(CHAR(8), v.han_dong, 112)), v.sinh_vien_id, CONCAT(N'Nhắc đóng học phí học kỳ ', v.hoc_ky),
    CONCAT(N'Học phí học kỳ ', v.hoc_ky, N': còn nợ ', FORMAT(v.con_no, 'N0', 'vi-VN'), N' đ, hạn đóng ', FORMAT(v.han_dong, 'dd/MM/yyyy'), N'.')
  FROM dbo.v_hoc_phi v WHERE v.con_no > 0 AND v.han_dong BETWEEN @hom_nay AND DATEADD(DAY, 3, @hom_nay);
  INSERT #sk SELECT 'HOC_PHI_QUA_HAN', CONCAT(N'HP-QUAHAN-', v.id, N'-', CONVERT(CHAR(8), v.han_dong, 112)), v.sinh_vien_id, CONCAT(N'Học phí học kỳ ', v.hoc_ky, N' đã quá hạn'),
    CONCAT(N'Học phí học kỳ ', v.hoc_ky, N' còn nợ ', FORMAT(v.con_no, 'N0', 'vi-VN'), N' đ, đã quá hạn từ ', FORMAT(v.han_dong, 'dd/MM/yyyy'), N'. Vui lòng đóng sớm.')
  FROM dbo.v_hoc_phi v WHERE v.trang_thai = 'QUA_HAN' AND v.han_dong >= DATEADD(DAY, -30, @hom_nay);
  -- Khóa gồm ngày, ca, phòng: lịch thi đổi và công bố lại thì sinh viên được báo lại
  INSERT #sk SELECT 'LICH_THI', CONCAT(N'THI-', t.id, N'-', k.sinh_vien_id, N'-', CONVERT(CHAR(8), t.ngay_thi, 112), N'-', t.ca_thi, N'-', p.phong_id), k.sinh_vien_id, CONCAT(N'Lịch thi ', h.ten),
    CONCAT(N'Môn ', h.ten, N' (', l.ma, N'): thi ngày ', FORMAT(t.ngay_thi, 'dd/MM/yyyy'), N', bắt đầu ', c.gio_bat_dau, N', phòng ', ph.ma, N', số báo danh ', ts.so_bao_danh, N'.')
  FROM dbo.LichThi t JOIN dbo.LopHocPhan l ON l.id = t.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.sys_ca_thi c ON c.ca = t.ca_thi
  JOIN dbo.PhongThi p ON p.lich_thi_id = t.id JOIN dbo.PhongHoc ph ON ph.id = p.phong_id JOIN dbo.ThiSinh ts ON ts.phong_thi_id = p.id JOIN dbo.DangKyHocPhan k ON k.id = ts.dang_ky_id
  WHERE t.trang_thai = 'CONG_BO' AND t.is_deleted = 0 AND t.ngay_thi >= @hom_nay;
  IF @hk IS NOT NULL
  BEGIN
    INSERT #sk SELECT 'CANH_BAO_HOC_VU', CONCAT(N'CB-', sv.tai_khoan_id, N'-', @hk), sv.tai_khoan_id, CONCAT(N'Cảnh báo học vụ học kỳ ', @hk),
      CONCAT(N'Bạn bị cảnh báo học vụ học kỳ ', @hk, N'. ', f.ly_do, N'Hãy liên hệ cố vấn học tập.')
    FROM dbo.SinhVien sv JOIN dbo.fn_hoc_vu_nhom(@hk) f ON f.sinh_vien_id = sv.tai_khoan_id WHERE sv.trang_thai = 'DANG_HOC' AND f.canh_bao = 1;
    INSERT #sk SELECT 'CANH_BAO_HOC_VU', CONCAT(N'CBCV-', sv.tai_khoan_id, N'-', @hk), l.co_van_id, CONCAT(N'Sinh viên bị cảnh báo học vụ: ', sv.ma_sv),
      CONCAT(N'Sinh viên ', u.ho_ten, N' (', sv.ma_sv, N', lớp ', l.ma, N') bị cảnh báo học vụ học kỳ ', @hk, N'. ', f.ly_do)
    FROM dbo.SinhVien sv JOIN dbo.TaiKhoan u ON u.id = sv.tai_khoan_id JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
    JOIN dbo.fn_hoc_vu_nhom(@hk) f ON f.sinh_vien_id = sv.tai_khoan_id WHERE sv.trang_thai = 'DANG_HOC' AND f.canh_bao = 1 AND l.co_van_id IS NOT NULL;
  END
  INSERT dbo.ThongBao (khoa_trung, loai, kenh, nguoi_nhan_id, dia_chi, tieu_de, noi_dung)
  SELECT CONCAT(s.khoa, N'|EMAIL'), s.loai, 'EMAIL', s.nguoi_id, u.email, s.tieu_de, LEFT(s.noi_dung, 1000)
  FROM #sk s JOIN dbo.TaiKhoan u ON u.id = s.nguoi_id AND u.bi_khoa = 0 AND u.email IS NOT NULL JOIN dbo.sys_cau_hinh_thong_bao c ON c.loai = s.loai AND c.gui_email = 1
  WHERE NOT EXISTS (SELECT 1 FROM dbo.ThongBao t WHERE t.khoa_trung = CONCAT(s.khoa, N'|EMAIL'));
  SET @n += @@ROWCOUNT;
  INSERT dbo.ThongBao (khoa_trung, loai, kenh, nguoi_nhan_id, dia_chi, tieu_de, noi_dung)
  SELECT CONCAT(s.khoa, N'|SMS'), s.loai, 'SMS', s.nguoi_id, u.so_dien_thoai, s.tieu_de, LEFT(s.noi_dung, 1000)
  FROM #sk s JOIN dbo.TaiKhoan u ON u.id = s.nguoi_id AND u.bi_khoa = 0 AND u.so_dien_thoai IS NOT NULL JOIN dbo.sys_cau_hinh_thong_bao c ON c.loai = s.loai AND c.gui_sms = 1
  WHERE NOT EXISTS (SELECT 1 FROM dbo.ThongBao t WHERE t.khoa_trung = CONCAT(s.khoa, N'|SMS'));
  SET @n += @@ROWCOUNT;
  COMMIT;
  RETURN @n;
GO
-- Nhận một lô thông báo để gửi (chỉ các kênh đã cấu hình): đánh dấu DANG_GUI ngay trong một câu lệnh nên hai tiến trình không nhận trùng;
-- thông báo kẹt ở DANG_GUI quá 10 phút (tiến trình chết giữa chừng) được nhận lại
CREATE PROCEDURE dbo.ThongBao_lay_cho_gui @so INT, @kenh VARCHAR(50) AS
  SET NOCOUNT ON;
  WITH x AS (SELECT TOP (@so) * FROM dbo.ThongBao WITH (UPDLOCK, READPAST)
             WHERE kenh IN (SELECT value FROM STRING_SPLIT(@kenh, ','))
               AND ((trang_thai = 'CHO' AND (lan_thu_tiep IS NULL OR lan_thu_tiep <= GETDATE())) OR (trang_thai = 'DANG_GUI' AND lan_thu_cuoi < DATEADD(MINUTE, -10, GETDATE())))
             ORDER BY id)
  UPDATE x SET trang_thai = 'DANG_GUI', lan_thu_cuoi = GETDATE()
  OUTPUT inserted.id, inserted.kenh, inserted.dia_chi, inserted.tieu_de, inserted.noi_dung, inserted.so_lan_thu;
GO
-- Thất bại: thử lại sau 5, 10 phút; quá 3 lần thì LOI. bo_qua: địa chỉ không hợp lệ, không thử lại.
CREATE PROCEDURE dbo.ThongBao_ket_qua @id BIGINT, @thanh_cong BIT, @bo_qua BIT, @loi NVARCHAR(300) AS
  SET NOCOUNT ON;
  UPDATE dbo.ThongBao SET
    trang_thai = CASE WHEN @thanh_cong = 1 THEN 'DA_GUI' WHEN @bo_qua = 1 THEN 'BO_QUA' WHEN so_lan_thu + 1 >= 3 THEN 'LOI' ELSE 'CHO' END,
    so_lan_thu = so_lan_thu + CASE WHEN @thanh_cong = 1 THEN 0 ELSE 1 END,
    lan_thu_tiep = CASE WHEN @thanh_cong = 0 AND @bo_qua = 0 AND so_lan_thu + 1 < 3 THEN DATEADD(MINUTE, 5 * (so_lan_thu + 1), GETDATE()) ELSE NULL END,
    gui_luc = CASE WHEN @thanh_cong = 1 THEN GETDATE() ELSE gui_luc END, loi = CASE WHEN @thanh_cong = 1 THEN NULL ELSE LEFT(@loi, 300) END
  WHERE id = @id AND trang_thai = 'DANG_GUI';
GO
CREATE PROCEDURE dbo.ThongBao_select_all @trang_thai VARCHAR(8), @kenh VARCHAR(5) AS
  SELECT TOP (200) b.id, b.loai, b.kenh, u.ho_ten AS nguoi_nhan, b.dia_chi, b.tieu_de, b.noi_dung, b.trang_thai, b.so_lan_thu, b.loi, b.created_time, b.gui_luc
  FROM dbo.ThongBao b JOIN dbo.TaiKhoan u ON u.id = b.nguoi_nhan_id
  WHERE (@trang_thai IS NULL OR b.trang_thai = @trang_thai) AND (@kenh IS NULL OR b.kenh = @kenh) ORDER BY b.id DESC;
GO
CREATE PROCEDURE dbo.ThongBao_dem AS
  SELECT trang_thai, COUNT(*) AS so FROM dbo.ThongBao GROUP BY trang_thai;
GO
-- Cho gửi lại thông báo LOI hoặc BO_QUA (ví dụ sau khi sửa email)
CREATE PROCEDURE dbo.ThongBao_gui_lai @id BIGINT, @tk INT AS
  UPDATE dbo.ThongBao SET trang_thai = 'CHO', so_lan_thu = 0, lan_thu_tiep = NULL, loi = NULL WHERE id = @id AND trang_thai IN ('LOI', 'BO_QUA');
  IF @@ROWCOUNT = 0 RETURN -2;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'GUI_LAI_THONG_BAO', CAST(@id AS INT));
  RETURN 1;
GO
