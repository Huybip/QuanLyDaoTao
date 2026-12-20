-- Thanh toán trực tuyến dùng chung cho mọi cổng. Mỗi lần thanh toán là một giao dịch có mã riêng của Essoft (ma_giao_dich).
-- Trạng thái: CHO -> THANH_CONG | THAT_BAI | HET_HAN (quá 15 phút chưa có kết quả);
-- CAN_XU_LY: cổng báo đã thu tiền nhưng không ghi được vào phiếu (ví dụ phiếu đã được đóng bằng cách khác): Phòng tài chính xử lý tay (hoàn tiền).
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'ALTER TABLE dbo.ThanhToan DROP CONSTRAINT ' + QUOTENAME(name) + N';' FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('dbo.ThanhToan') AND parent_column_id = COLUMNPROPERTY(OBJECT_ID('dbo.ThanhToan'), 'hinh_thuc', 'ColumnId');
EXEC sp_executesql @sql;
GO
ALTER TABLE dbo.ThanhToan ADD CONSTRAINT CK_ThanhToan_hinh_thuc CHECK (hinh_thuc IN ('TIEN_MAT','CHUYEN_KHOAN','ONLINE'));
CREATE TABLE dbo.GiaoDichOnline (id INT IDENTITY(1,1) PRIMARY KEY, ma_giao_dich NVARCHAR(40) NOT NULL UNIQUE, phieu_id INT NOT NULL REFERENCES dbo.PhieuHocPhi(id),
  sinh_vien_id INT NOT NULL REFERENCES dbo.TaiKhoan(id), so_tien DECIMAL(18,2) NOT NULL CHECK (so_tien > 0), nha_cung_cap VARCHAR(20) NOT NULL,
  trang_thai VARCHAR(10) NOT NULL DEFAULT 'CHO' CHECK (trang_thai IN ('CHO','THANH_CONG','THAT_BAI','HET_HAN','CAN_XU_LY')),
  ma_giao_dich_ncc NVARCHAR(60) NULL, created_time DATETIME NOT NULL DEFAULT GETDATE(), hoan_tat_time DATETIME NULL, thanh_toan_id INT NULL REFERENCES dbo.ThanhToan(id));
GO
-- Trả (ma_giao_dich, so_tien) của giao dịch mới, hoặc dùng lại giao dịch đang chờ của phiếu; không trả dòng nào nếu phiếu không phải của sinh viên hoặc đã hết nợ
CREATE PROCEDURE dbo.GiaoDich_tao @phieu INT, @sv INT, @nha_cung_cap VARCHAR(20) AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @chu INT, @phai DECIMAL(18,2), @da DECIMAL(18,2), @ma NVARCHAR(40);
  BEGIN TRAN;
  UPDATE dbo.GiaoDichOnline SET trang_thai = 'HET_HAN' WHERE trang_thai = 'CHO' AND created_time < DATEADD(MINUTE, -15, GETDATE());
  SELECT @chu = sinh_vien_id, @phai = phai_dong FROM dbo.PhieuHocPhi WITH (UPDLOCK, HOLDLOCK) WHERE id = @phieu;
  IF @chu IS NULL OR @chu <> @sv BEGIN ROLLBACK; RETURN; END
  SELECT @da = ISNULL(SUM(so_tien), 0) FROM dbo.ThanhToan WHERE phieu_id = @phieu;
  IF @phai - @da <= 0 BEGIN ROLLBACK; RETURN; END
  SELECT TOP (1) @ma = ma_giao_dich FROM dbo.GiaoDichOnline WHERE phieu_id = @phieu AND trang_thai = 'CHO' AND nha_cung_cap = @nha_cung_cap AND so_tien = @phai - @da;
  IF @ma IS NULL
  BEGIN
    SET @ma = CONCAT(N'ESS', FORMAT(GETDATE(), 'yyMMddHHmmss'), RIGHT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 8));
    INSERT dbo.GiaoDichOnline (ma_giao_dich, phieu_id, sinh_vien_id, so_tien, nha_cung_cap) VALUES (@ma, @phieu, @sv, @phai - @da, @nha_cung_cap);
  END
  COMMIT;
  SELECT ma_giao_dich, so_tien FROM dbo.GiaoDichOnline WHERE ma_giao_dich = @ma;
GO
CREATE PROCEDURE dbo.GiaoDich_select_by_ma @ma NVARCHAR(40) AS
  SELECT sinh_vien_id, so_tien, trang_thai FROM dbo.GiaoDichOnline WHERE ma_giao_dich = @ma;
GO
-- Nhận kết quả từ cổng (đã được lớp ngoài xác thực chữ ký). Chạy lại cùng kết quả không ghi hai lần.
-- 1 được; -2 không có giao dịch; -3 số tiền lệch với giao dịch; -4 kết quả mâu thuẫn với kết quả đã nhận
CREATE PROCEDURE dbo.GiaoDich_xac_nhan @ma NVARCHAR(40), @so_tien DECIMAL(18,2), @thanh_cong BIT, @ma_ncc NVARCHAR(60) AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @tt VARCHAR(10), @phieu INT, @st DECIMAL(18,2), @phai DECIMAL(18,2), @da DECIMAL(18,2), @tt_id INT;
  BEGIN TRAN;
  SELECT @tt = trang_thai, @phieu = phieu_id, @st = so_tien FROM dbo.GiaoDichOnline WITH (UPDLOCK, HOLDLOCK) WHERE ma_giao_dich = @ma;
  IF @tt IS NULL BEGIN ROLLBACK; RETURN -2; END
  IF @so_tien <> @st BEGIN
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (0, 'GD_ONLINE_LECH_TIEN', @phieu, CONCAT(@ma, N' ', @so_tien, N' <> ', @st));
    COMMIT; RETURN -3;
  END
  IF @tt IN ('THANH_CONG', 'CAN_XU_LY') BEGIN COMMIT; RETURN CASE WHEN @thanh_cong = 1 THEN 1 ELSE -4 END; END
  IF @thanh_cong = 0
  BEGIN
    UPDATE dbo.GiaoDichOnline SET trang_thai = 'THAT_BAI', ma_giao_dich_ncc = @ma_ncc, hoan_tat_time = GETDATE() WHERE ma_giao_dich = @ma AND trang_thai IN ('CHO', 'HET_HAN');
    COMMIT; RETURN 1;
  END
  SELECT @phai = phai_dong FROM dbo.PhieuHocPhi WITH (UPDLOCK, HOLDLOCK) WHERE id = @phieu;
  SELECT @da = ISNULL(SUM(so_tien), 0) FROM dbo.ThanhToan WHERE phieu_id = @phieu;
  IF @st <= @phai - @da
  BEGIN
    INSERT dbo.ThanhToan (phieu_id, so_tien, hinh_thuc, ma_giao_dich, nguoi_ghi) VALUES (@phieu, @st, 'ONLINE', @ma, NULL);
    SET @tt_id = SCOPE_IDENTITY();
    UPDATE dbo.GiaoDichOnline SET trang_thai = 'THANH_CONG', ma_giao_dich_ncc = @ma_ncc, hoan_tat_time = GETDATE(), thanh_toan_id = @tt_id WHERE ma_giao_dich = @ma;
  END
  ELSE
  BEGIN
    UPDATE dbo.GiaoDichOnline SET trang_thai = 'CAN_XU_LY', ma_giao_dich_ncc = @ma_ncc, hoan_tat_time = GETDATE() WHERE ma_giao_dich = @ma;
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (0, 'GD_ONLINE_CAN_XU_LY', @phieu, @ma);
  END
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.GiaoDich_select_all @trang_thai VARCHAR(10) AS
  UPDATE dbo.GiaoDichOnline SET trang_thai = 'HET_HAN' WHERE trang_thai = 'CHO' AND created_time < DATEADD(MINUTE, -15, GETDATE());
  SELECT TOP (200) g.id, g.ma_giao_dich, COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, f.hoc_ky, g.so_tien, g.nha_cung_cap, g.trang_thai, g.ma_giao_dich_ncc, g.created_time, g.hoan_tat_time
  FROM dbo.GiaoDichOnline g JOIN dbo.PhieuHocPhi f ON f.id = g.phieu_id JOIN dbo.TaiKhoan u ON u.id = g.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id
  WHERE @trang_thai IS NULL OR g.trang_thai = @trang_thai ORDER BY g.id DESC;
GO
-- Đóng các giao dịch chờ quá 15 phút; trả số giao dịch đã đóng
CREATE PROCEDURE dbo.GiaoDich_het_han AS
  UPDATE dbo.GiaoDichOnline SET trang_thai = 'HET_HAN' WHERE trang_thai = 'CHO' AND created_time < DATEADD(MINUTE, -15, GETDATE());
  RETURN @@ROWCOUNT;
