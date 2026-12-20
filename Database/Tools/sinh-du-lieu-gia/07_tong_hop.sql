DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Chưa có bảng cho phần này trong Essoft: điểm trung bình học kỳ, điểm tích lũy, xếp loại học lực, cảnh báo học vụ.
-- Giữ chỗ trong thứ tự chạy; bổ sung dữ liệu giả khi làm module tương ứng (dữ liệu điểm đã có ở 06).
