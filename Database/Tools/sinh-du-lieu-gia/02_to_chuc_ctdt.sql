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
