DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Trạng thái học tập: vài sinh viên bảo lưu, thôi học (tốt nghiệp được công nhận qua thủ tục ở 13_tot_nghiep.sql) (chọn tất định theo hạt giống).
-- Chứng chỉ (ngoại ngữ, tin học...) chưa có bảng trong Essoft.
;WITH x AS (
  SELECT id, ROW_NUMBER() OVER (ORDER BY CHECKSUM(HASHBYTES('SHA2_256', CONCAT(N'$hat_giong$|tt|', id)))) AS r
  FROM dbo.SinhVien WHERE created_user_id = @dau)
UPDATE s SET trang_thai = CASE WHEN x.r <= 3 THEN 'BAO_LUU' ELSE 'THOI_HOC' END
FROM dbo.SinhVien s JOIN x ON x.id = s.id WHERE x.r <= 4;
