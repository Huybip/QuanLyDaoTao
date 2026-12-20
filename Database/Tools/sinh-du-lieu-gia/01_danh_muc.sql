DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

INSERT dbo.Khoa (ma, ten, created_user_id) VALUES
  (N'CNTT', N'Khoa Công nghệ thông tin', @dau), (N'KT', N'Khoa Kinh tế', @dau), (N'NN', N'Khoa Ngoại ngữ', @dau);

INSERT dbo.BoMon (khoa_id, ma, ten, created_user_id)
SELECT k.id, v.ma, v.ten, @dau FROM (VALUES
  (N'CNTT', N'CNPM', N'Bộ môn Công nghệ phần mềm'), (N'CNTT', N'HTTT', N'Bộ môn Hệ thống thông tin'), (N'CNTT', N'KHMT', N'Bộ môn Khoa học máy tính'),
  (N'KT', N'KETOAN', N'Bộ môn Kế toán'), (N'KT', N'QTKD', N'Bộ môn Quản trị kinh doanh'), (N'KT', N'TCNH', N'Bộ môn Tài chính ngân hàng'),
  (N'NN', N'TIENGANH', N'Bộ môn Tiếng Anh'), (N'NN', N'TIENGNHAT', N'Bộ môn Tiếng Nhật')) v(khoa, ma, ten)
JOIN dbo.Khoa k ON k.ma = v.khoa AND k.created_user_id = @dau;

-- Mã ngành theo danh mục giáo dục đào tạo cấp IV
INSERT dbo.Nganh (ma, ten, khoa_id, created_user_id)
SELECT v.ma, v.ten, k.id, @dau FROM (VALUES
  (N'7480201', N'Công nghệ thông tin', N'CNTT'), (N'7480103', N'Kỹ thuật phần mềm', N'CNTT'), (N'7480104', N'Hệ thống thông tin', N'CNTT'),
  (N'7340301', N'Kế toán', N'KT'), (N'7340101', N'Quản trị kinh doanh', N'KT'), (N'7340201', N'Tài chính - Ngân hàng', N'KT'),
  (N'7220201', N'Ngôn ngữ Anh', N'NN'), (N'7220209', N'Ngôn ngữ Nhật', N'NN')) v(ma, ten, khoa)
JOIN dbo.Khoa k ON k.ma = v.khoa AND k.created_user_id = @dau;

INSERT dbo.PhongHoc (ma, ten, suc_chua, created_user_id) VALUES
  (N'A101', N'Phòng A101', 80, @dau), (N'A102', N'Phòng A102', 80, @dau), (N'A201', N'Phòng A201', 60, @dau),
  (N'B101', N'Phòng B101', 60, @dau), (N'LAB1', N'Phòng máy 1', 50, @dau), (N'LAB2', N'Phòng máy 2', 50, @dau);
