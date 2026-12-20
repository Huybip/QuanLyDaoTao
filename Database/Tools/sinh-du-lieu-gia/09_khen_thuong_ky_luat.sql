DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;
-- Khen thưởng, kỷ luật chưa có bảng trong Essoft.
-- Giữ chỗ trong thứ tự chạy; bổ sung dữ liệu giả khi làm module tương ứng.
