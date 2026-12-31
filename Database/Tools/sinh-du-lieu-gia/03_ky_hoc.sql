DECLARE @dau NVARCHAR(36) = N'00000000-0000-0000-0000-00000000DA7A';
IF DB_NAME() <> N'Essoft' THROW 50000, N'Chỉ được chạy trên database Essoft.', 1;

-- Lịch sử học kỳ đã đóng từ K17; 2026-2027.1 đang mở quanh thời điểm chạy script
INSERT dbo.DotDangKy (hoc_ky, tu_ngay, den_ngay, tin_chi_toi_da, created_user_id) VALUES
  ('2023-2024.1', '2023-08-01T08:00:00', '2023-08-16T17:00:00', 25, @dau),
  ('2023-2024.2', '2024-01-15T08:00:00', '2024-01-30T17:00:00', 25, @dau),
  ('2024-2025.1', '2024-08-01T08:00:00', '2024-08-16T17:00:00', 25, @dau),
  ('2024-2025.2', '2025-01-15T08:00:00', '2025-01-30T17:00:00', 25, @dau),
  ('2025-2026.1', '2025-08-01T08:00:00', '2025-08-16T17:00:00', 25, @dau),
  ('2025-2026.2', '2026-02-02T08:00:00', '2026-02-16T17:00:00', 25, @dau),
  ('2026-2027.1', DATEADD(DAY, -3, GETDATE()), DATEADD(DAY, 21, GETDATE()), 25, @dau);
