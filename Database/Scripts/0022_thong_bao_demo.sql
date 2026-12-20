-- Email có tên miền thử nghiệm (.test, .invalid, example.com...) không bao giờ gửi được: đánh dấu BO_QUA thay vì để "Chờ gửi" mãi.
UPDATE dbo.ThongBao SET trang_thai = 'BO_QUA', loi = N'Email thử nghiệm (tên miền không có thật), không gửi'
WHERE kenh = 'EMAIL' AND trang_thai = 'CHO'
  AND (dia_chi LIKE N'%.test' OR dia_chi LIKE N'%.invalid' OR dia_chi LIKE N'%.example' OR dia_chi LIKE N'%@example.com' OR dia_chi LIKE N'%@example.org');
GO
CREATE OR ALTER PROCEDURE dbo.ThongBao_tao_tu_dong AS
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
  INSERT dbo.ThongBao (khoa_trung, loai, kenh, nguoi_nhan_id, dia_chi, tieu_de, noi_dung, trang_thai, loi)
  SELECT CONCAT(s.khoa, N'|EMAIL'), s.loai, 'EMAIL', s.nguoi_id, u.email, s.tieu_de, LEFT(s.noi_dung, 1000),
    CASE WHEN (u.email LIKE N'%.test' OR u.email LIKE N'%.invalid' OR u.email LIKE N'%.example' OR u.email LIKE N'%@example.com' OR u.email LIKE N'%@example.org') THEN 'BO_QUA' ELSE 'CHO' END, CASE WHEN (u.email LIKE N'%.test' OR u.email LIKE N'%.invalid' OR u.email LIKE N'%.example' OR u.email LIKE N'%@example.com' OR u.email LIKE N'%@example.org') THEN N'Email thử nghiệm (tên miền không có thật), không gửi' END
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
CREATE OR ALTER PROCEDURE dbo.ThongBao_lay_cho_gui @so INT, @kenh VARCHAR(50) AS
  SET NOCOUNT ON;
  WITH x AS (SELECT TOP (@so) * FROM dbo.ThongBao WITH (UPDLOCK, READPAST)
             WHERE kenh IN (SELECT value FROM STRING_SPLIT(@kenh, ','))
               AND dia_chi NOT LIKE N'%.test' AND dia_chi NOT LIKE N'%.invalid' AND dia_chi NOT LIKE N'%.example'
               AND ((trang_thai = 'CHO' AND (lan_thu_tiep IS NULL OR lan_thu_tiep <= GETDATE())) OR (trang_thai = 'DANG_GUI' AND lan_thu_cuoi < DATEADD(MINUTE, -10, GETDATE())))
             ORDER BY id)
  UPDATE x SET trang_thai = 'DANG_GUI', lan_thu_cuoi = GETDATE()
  OUTPUT inserted.id, inserted.kenh, inserted.dia_chi, inserted.tieu_de, inserted.noi_dung, inserted.so_lan_thu;
GO
-- Đếm theo kênh để biết kênh nào đang tắc
CREATE OR ALTER PROCEDURE dbo.ThongBao_dem AS
  SELECT kenh, trang_thai, COUNT(*) AS so FROM dbo.ThongBao GROUP BY kenh, trang_thai;
