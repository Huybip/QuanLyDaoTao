DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- 24 học phần, 3 học phần mỗi bộ môn; 2 học phần còn ở trạng thái NHAP để thử luồng phê duyệt
INSERT dbo.HocPhan (ma, ten, bo_mon_id, so_tin_chi, trang_thai, created_user_id)
SELECT v.ma, v.ten, b.id, v.tc, v.tt, @dau FROM (VALUES
  (N'CNPM', N'INT101', N'Nhập môn công nghệ phần mềm', 3, 'DA_DUYET'), (N'CNPM', N'INT102', N'Kiểm thử phần mềm', 3, 'DA_DUYET'), (N'CNPM', N'INT103', N'Thiết kế giao diện người dùng', 2, 'NHAP'),
  (N'HTTT', N'INT201', N'Cơ sở dữ liệu', 3, 'DA_DUYET'), (N'HTTT', N'INT202', N'Phân tích thiết kế hệ thống', 3, 'DA_DUYET'), (N'HTTT', N'INT203', N'Quản trị cơ sở dữ liệu', 3, 'DA_DUYET'),
  (N'KHMT', N'INT301', N'Cấu trúc dữ liệu và giải thuật', 4, 'DA_DUYET'), (N'KHMT', N'INT302', N'Trí tuệ nhân tạo', 3, 'DA_DUYET'), (N'KHMT', N'INT303', N'Học máy', 3, 'NHAP'),
  (N'KETOAN', N'ACC101', N'Nguyên lý kế toán', 3, 'DA_DUYET'), (N'KETOAN', N'ACC102', N'Kế toán tài chính', 3, 'DA_DUYET'), (N'KETOAN', N'ACC103', N'Kiểm toán căn bản', 2, 'DA_DUYET'),
  (N'QTKD', N'BUS101', N'Quản trị học', 3, 'DA_DUYET'), (N'QTKD', N'BUS102', N'Marketing căn bản', 3, 'DA_DUYET'), (N'QTKD', N'BUS103', N'Hành vi tổ chức', 2, 'DA_DUYET'),
  (N'TCNH', N'FIN101', N'Tiền tệ ngân hàng', 3, 'DA_DUYET'), (N'TCNH', N'FIN102', N'Tài chính doanh nghiệp', 3, 'DA_DUYET'), (N'TCNH', N'FIN103', N'Thị trường chứng khoán', 2, 'DA_DUYET'),
  (N'TIENGANH', N'ENG101', N'Nghe nói 1', 3, 'DA_DUYET'), (N'TIENGANH', N'ENG102', N'Đọc viết 1', 3, 'DA_DUYET'), (N'TIENGANH', N'ENG103', N'Ngữ pháp thực hành', 2, 'DA_DUYET'),
  (N'TIENGNHAT', N'JPN101', N'Tiếng Nhật sơ cấp 1', 4, 'DA_DUYET'), (N'TIENGNHAT', N'JPN102', N'Tiếng Nhật sơ cấp 2', 4, 'DA_DUYET'), (N'TIENGNHAT', N'JPN103', N'Hán tự cơ bản', 2, 'DA_DUYET')
) v(bm, ma, ten, tc, tt)
JOIN dbo.BoMon b ON b.ma = v.bm AND b.created_user_id = @dau;

-- Chương trình đào tạo mẫu: mỗi ngành lấy các học phần đã duyệt của khoa mình; hai học phần đầu theo mã là bắt buộc (học kỳ 1),
-- còn lại tự chọn (học kỳ 2); tự chọn tối thiểu 3 tín chỉ. Tiên quyết mẫu nối các học phần cùng bộ môn.
INSERT dbo.ChuongTrinhHocPhan (nganh_id, hoc_phan_id, loai, hoc_ky_goi_y)
SELECT g.id, h.id, CASE WHEN h.rn <= 2 THEN 'BAT_BUOC' ELSE 'TU_CHON' END, CASE WHEN h.rn <= 2 THEN 1 ELSE 2 END
FROM dbo.Nganh g
JOIN (SELECT hp.id, b.khoa_id, ROW_NUMBER() OVER (PARTITION BY b.khoa_id ORDER BY hp.ma) AS rn
      FROM dbo.HocPhan hp JOIN dbo.BoMon b ON b.id = hp.bo_mon_id WHERE hp.created_user_id = @dau AND hp.trang_thai = 'DA_DUYET') h ON h.khoa_id = g.khoa_id
WHERE g.created_user_id = @dau;
UPDATE dbo.Nganh SET tin_chi_tu_chon_toi_thieu = 3 WHERE created_user_id = @dau;

INSERT dbo.HocPhanTienQuyet (hoc_phan_id, tien_quyet_id)
SELECT a.id, b.id FROM (VALUES (N'INT102', N'INT101'), (N'INT202', N'INT201'), (N'INT203', N'INT201'), (N'INT302', N'INT301'),
  (N'ACC102', N'ACC101'), (N'FIN102', N'FIN101'), (N'JPN102', N'JPN101'), (N'ENG102', N'ENG101')) v(hp, tq)
JOIN dbo.HocPhan a ON a.ma = v.hp AND a.created_user_id = @dau JOIN dbo.HocPhan b ON b.ma = v.tq AND b.created_user_id = @dau;
