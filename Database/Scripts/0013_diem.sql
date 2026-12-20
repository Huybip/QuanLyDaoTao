ALTER TABLE dbo.LopHocPhan ADD trong_so_cc INT NOT NULL DEFAULT 10, trong_so_gk INT NOT NULL DEFAULT 30, trong_so_ck INT NOT NULL DEFAULT 60,
  trang_thai_diem VARCHAR(10) NOT NULL DEFAULT 'NHAP';
GO
-- Trọng số (chuyên cần, giữa kỳ, cuối kỳ) cộng đủ 100; trạng thái điểm: NHAP -> CHO_DUYET -> DA_DUYET (công bố)
ALTER TABLE dbo.LopHocPhan ADD CONSTRAINT CK_LopHocPhan_trong_so
  CHECK (trong_so_cc >= 0 AND trong_so_gk >= 0 AND trong_so_ck >= 0 AND trong_so_cc + trong_so_gk + trong_so_ck = 100);
CREATE TABLE dbo.DiemSinhVien (id INT IDENTITY(1,1) PRIMARY KEY, dang_ky_id INT NOT NULL UNIQUE REFERENCES dbo.DangKyHocPhan(id),
  diem_cc DECIMAL(4,2) NULL CHECK (diem_cc BETWEEN 0 AND 10), diem_gk DECIMAL(4,2) NULL CHECK (diem_gk BETWEEN 0 AND 10), diem_ck DECIMAL(4,2) NULL CHECK (diem_ck BETWEEN 0 AND 10),
  last_modified_times DATETIME DEFAULT GETDATE(), last_modified_user_id NVARCHAR(36));
-- Bảng quy đổi theo Điều 9 Thông tư 08/2021/TT-BGDĐT; nếu trường dùng bảng chi tiết hơn thì sửa dữ liệu bảng này
CREATE TABLE dbo.sys_quy_doi_diem (tu DECIMAL(3,1) PRIMARY KEY, chu VARCHAR(2) NOT NULL, he4 DECIMAL(2,1) NOT NULL);
INSERT dbo.sys_quy_doi_diem VALUES (8.5,'A',4.0),(7.0,'B',3.0),(5.5,'C',2.0),(4.0,'D',1.0),(0,'F',0);
INSERT dbo.sys_chuc_nang VALUES ('DIEM_NHAP',N'Điểm: nhập, gửi duyệt',28,0,0), ('DIEM_DUYET',N'Điểm: phê duyệt, công bố',29,0,0);
INSERT dbo.sys_quyen VALUES ('GIANG_VIEN','DIEM_NHAP'), ('PHONG_DAO_TAO','DIEM_DUYET'), ('QUAN_TRI','DIEM_DUYET');
GO
CREATE PROCEDURE dbo.Diem_lop_select_all @tk INT AS
  SELECT l.id, l.ma, h.ten, l.hoc_ky, h.so_tin_chi, l.trong_so_cc, l.trong_so_gk, l.trong_so_ck, l.trang_thai_diem,
    (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = l.id AND huy_time IS NULL) AS si_so,
    CAST(CASE WHEN l.giang_vien_id = @tk THEN 1 ELSE 0 END AS BIT) AS la_giang_vien
  FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk)
  ORDER BY l.hoc_ky DESC, l.ma;
GO
-- Điểm tổng kết = trung bình có trọng số, làm tròn 1 chữ số; chỉ có khi đủ 3 điểm thành phần
CREATE PROCEDURE dbo.Diem_lop_chi_tiet @lop INT, @tk INT AS
  SELECT k.id AS dang_ky_id, t.ten_dang_nhap, t.ho_ten, d.diem_cc, d.diem_gk, d.diem_ck, x.tong_ket, q.chu, q.he4
  FROM dbo.DangKyHocPhan k
  JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id JOIN dbo.TaiKhoan t ON t.id = k.sinh_vien_id
  LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
  OUTER APPLY (SELECT CASE WHEN d.diem_cc IS NULL OR d.diem_gk IS NULL OR d.diem_ck IS NULL THEN NULL
    ELSE CAST(ROUND((d.diem_cc * l.trong_so_cc + d.diem_gk * l.trong_so_gk + d.diem_ck * l.trong_so_ck) / 100.0, 1) AS DECIMAL(3,1)) END AS tong_ket) x
  OUTER APPLY (SELECT TOP 1 chu, he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q
  WHERE k.lop_id = @lop AND k.huy_time IS NULL AND l.is_deleted = 0 AND (h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk)) OR l.giang_vien_id = @tk)
  ORDER BY t.ten_dang_nhap;
GO
-- Sinh viên chỉ thấy điểm của lớp đã được phê duyệt
CREATE PROCEDURE dbo.Diem_cua_toi @tk INT AS
  SELECT k.id AS dang_ky_id, l.ma AS ma_lop, h.ten, l.hoc_ky, h.so_tin_chi, d.diem_cc, d.diem_gk, d.diem_ck, x.tong_ket, q.chu, q.he4
  FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
  OUTER APPLY (SELECT CASE WHEN d.diem_cc IS NULL OR d.diem_gk IS NULL OR d.diem_ck IS NULL THEN NULL
    ELSE CAST(ROUND((d.diem_cc * l.trong_so_cc + d.diem_gk * l.trong_so_gk + d.diem_ck * l.trong_so_ck) / 100.0, 1) AS DECIMAL(3,1)) END AS tong_ket) x
  OUTER APPLY (SELECT TOP 1 chu, he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q
  WHERE k.sinh_vien_id = @tk AND k.huy_time IS NULL AND l.trang_thai_diem = 'DA_DUYET' ORDER BY l.hoc_ky DESC, l.ma;
GO
-- 1 được; -2 không phải giảng viên của lớp hoặc lớp đã gửi duyệt; -3 còn sinh viên thiếu điểm; -4 dữ liệu không hợp lệ
CREATE PROCEDURE dbo.Diem_luu @lop INT, @ds NVARCHAR(MAX), @tk INT AS
  SET XACT_ABORT ON;
  IF ISJSON(@ds) = 0 RETURN -4;
  BEGIN TRY
    BEGIN TRAN;
    IF NOT EXISTS (SELECT 1 FROM dbo.LopHocPhan WITH (UPDLOCK) WHERE id = @lop AND giang_vien_id = @tk AND trang_thai_diem = 'NHAP') BEGIN ROLLBACK; RETURN -2; END
    MERGE dbo.DiemSinhVien t USING (
      SELECT j.id, j.cc, j.gk, j.ck FROM OPENJSON(@ds) WITH (id INT '$.id', cc DECIMAL(4,2) '$.cc', gk DECIMAL(4,2) '$.gk', ck DECIMAL(4,2) '$.ck') j
      JOIN dbo.DangKyHocPhan k ON k.id = j.id AND k.lop_id = @lop AND k.huy_time IS NULL) s ON t.dang_ky_id = s.id
    WHEN MATCHED THEN UPDATE SET diem_cc = s.cc, diem_gk = s.gk, diem_ck = s.ck, last_modified_times = GETDATE(), last_modified_user_id = @tk
    WHEN NOT MATCHED THEN INSERT (dang_ky_id, diem_cc, diem_gk, diem_ck, last_modified_user_id) VALUES (s.id, s.cc, s.gk, s.ck, @tk);
    INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'NHAP_DIEM', @lop);
    COMMIT;
    RETURN 1;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF ERROR_NUMBER() IN (547, 8114, 245) RETURN -4;
    THROW;
  END CATCH
GO
CREATE PROCEDURE dbo.Diem_cau_hinh @lop INT, @cc INT, @gk INT, @ck INT, @tk INT AS
  SET XACT_ABORT ON;
  IF @cc < 0 OR @gk < 0 OR @ck < 0 OR @cc + @gk + @ck <> 100 RETURN -4;
  BEGIN TRAN;
  UPDATE dbo.LopHocPhan SET trong_so_cc = @cc, trong_so_gk = @gk, trong_so_ck = @ck WHERE id = @lop AND giang_vien_id = @tk AND trang_thai_diem = 'NHAP';
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'CAU_HINH_DIEM', @lop, CONCAT(@cc, '-', @gk, '-', @ck));
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.Diem_gui_duyet @lop INT, @tk INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  IF NOT EXISTS (SELECT 1 FROM dbo.LopHocPhan WITH (UPDLOCK) WHERE id = @lop AND giang_vien_id = @tk AND trang_thai_diem = 'NHAP') BEGIN ROLLBACK; RETURN -2; END
  IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k LEFT JOIN dbo.DiemSinhVien d ON d.dang_ky_id = k.id
             WHERE k.lop_id = @lop AND k.huy_time IS NULL AND (d.diem_cc IS NULL OR d.diem_gk IS NULL OR d.diem_ck IS NULL)) BEGIN ROLLBACK; RETURN -3; END
  UPDATE dbo.LopHocPhan SET trang_thai_diem = 'CHO_DUYET' WHERE id = @lop;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, 'GUI_DUYET_DIEM', @lop);
  COMMIT;
  RETURN 1;
GO
CREATE PROCEDURE dbo.Diem_duyet @lop INT, @dong_y BIT, @tk INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  UPDATE l SET trang_thai_diem = CASE WHEN @dong_y = 1 THEN 'DA_DUYET' ELSE 'NHAP' END
  FROM dbo.LopHocPhan l JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  WHERE l.id = @lop AND l.trang_thai_diem = 'CHO_DUYET' AND h.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk));
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@tk, CASE WHEN @dong_y = 1 THEN 'DUYET_DIEM' ELSE 'TRA_LAI_DIEM' END, @lop);
  COMMIT;
  RETURN 1;
