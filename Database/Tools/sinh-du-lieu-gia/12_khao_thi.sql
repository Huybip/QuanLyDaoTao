DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Lịch thi cuối kỳ cho các lớp học kỳ đang mở. Mỗi lớp một ô (ngày, ca) riêng nên không trùng phòng hay sinh viên.
-- Xếp phòng và công bố gọi chính các thủ tục của hệ thống (người thực hiện: demo_kt01, vai trò Khảo thí); khoảng 1/5 lịch để ở trạng thái nháp.
DECLARE @kt INT = (SELECT id FROM dbo.TaiKhoan WHERE ten_dang_nhap = N'demo_kt01' AND created_user_id = @dau);
DECLARE @phong NVARCHAR(500) = (SELECT STRING_AGG(CAST(id AS VARCHAR(10)), ',') FROM dbo.PhongHoc WHERE created_user_id = @dau);
DECLARE @id INT, @k INT, @kq INT;

SELECT l.id AS lop_id, CAST(ROW_NUMBER() OVER (ORDER BY l.ma) AS INT) AS k INTO #l
FROM dbo.LopHocPhan l WHERE l.created_user_id = @dau AND l.trang_thai_diem = 'NHAP';

INSERT dbo.LichThi (lop_id, ngay_thi, ca_thi, hinh_thuc, created_user_id)
SELECT lop_id, DATEADD(DAY, (k - 1) / 4, DATEADD(DAY, 35, CAST(GETDATE() AS DATE))), 1 + (k - 1) % 4, CASE WHEN k % 2 = 0 THEN N'Tự luận' ELSE N'Trắc nghiệm' END, @dau FROM #l;

DECLARE c CURSOR LOCAL FAST_FORWARD FOR
  SELECT t.id, l.k FROM dbo.LichThi t JOIN #l l ON l.lop_id = t.lop_id
  WHERE t.created_user_id = @dau AND EXISTS (SELECT 1 FROM dbo.DangKyHocPhan WHERE lop_id = t.lop_id AND huy_time IS NULL) ORDER BY l.k;
OPEN c; FETCH NEXT FROM c INTO @id, @k;
WHILE @@FETCH_STATUS = 0
BEGIN
  EXEC @kq = dbo.LichThi_xep_phong @id, @phong, @kt;
  IF @kq <> 1 THROW 50010, N'Không xếp được phòng thi cho dữ liệu giả.', 1;
  IF @k % 5 <> 0
  BEGIN
    EXEC @kq = dbo.LichThi_cong_bo @id, 1, @kt;
    IF @kq <> 1 THROW 50011, N'Không công bố được lịch thi cho dữ liệu giả.', 1;
  END
  FETCH NEXT FROM c INTO @id, @k;
END
CLOSE c; DEALLOCATE c;
DROP TABLE #l;
