-- Điểm liệt (Q13/Q14) và xử lý nợ học phí (Q20), theo sổ tay sinh viên Phenikaa.
-- Điểm thành phần dưới 2,0: điểm học phần bằng 0. shortcut: đồ án, khóa luận (mức 5,0) chưa áp dụng vì học phần chưa có loại.
CREATE OR ALTER FUNCTION dbo.fn_tong_ket (@khoa_hoc INT, @cc DECIMAL(4,2), @gk DECIMAL(4,2), @ck DECIMAL(4,2), @w1 INT, @w2 INT, @w3 INT) RETURNS TABLE AS RETURN
SELECT x.tong_ket, q.chu, q.he4
FROM (SELECT CAST(CASE WHEN @cc IS NULL OR @gk IS NULL OR @ck IS NULL THEN NULL
        WHEN @cc < 2 OR @gk < 2 OR @ck < 2 THEN 0
        ELSE ROUND((@cc * @w1 + @gk * @w2 + @ck * @w3) / 100.0,
          CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh WHERE khoa_hoc = @khoa_hoc AND quy_che = 'TT56') THEN 2 ELSE 1 END) END AS DECIMAL(4,2)) AS tong_ket) x
OUTER APPLY (SELECT TOP (1) chu, he4 FROM dbo.sys_quy_doi_diem WHERE x.tong_ket >= tu ORDER BY tu DESC) q;
GO
-- Đánh dấu hủy thay vì xóa: điểm vẫn còn trong DiemSinhVien, khôi phục được
CREATE TABLE dbo.HuyDoNoHocPhi (id INT IDENTITY(1,1) PRIMARY KEY, dang_ky_id INT NOT NULL REFERENCES dbo.DangKyHocPhan(id), hoc_ky VARCHAR(20) NOT NULL,
  created_time DATETIME NOT NULL DEFAULT GETDATE(), created_user_id INT NOT NULL, khoi_phuc_time DATETIME NULL);
GO
-- Lớp sẽ bị hủy: phiếu của học kỳ còn nợ, đã quá hạn, không có miễn trừ còn hiệu lực
CREATE FUNCTION dbo.fn_se_huy_do_no (@hoc_ky VARCHAR(20)) RETURNS TABLE AS RETURN
SELECT k.id AS dang_ky_id, k.sinh_vien_id, v.con_no
FROM dbo.v_hoc_phi v
JOIN dbo.DangKyHocPhan k ON k.sinh_vien_id = v.sinh_vien_id AND k.huy_time IS NULL
JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.hoc_ky = v.hoc_ky AND l.is_deleted = 0
WHERE v.hoc_ky = @hoc_ky AND v.con_no > 0 AND v.han_dong < CAST(GETDATE() AS DATE)
  AND NOT EXISTS (SELECT 1 FROM dbo.MienTruCongNo m WHERE m.sinh_vien_id = v.sinh_vien_id AND m.is_deleted = 0 AND m.den_ngay >= CAST(GETDATE() AS DATE));
GO
CREATE PROCEDURE dbo.HocPhi_huy_no_xem @hoc_ky VARCHAR(20) AS
  SELECT COALESCE(sv.ma_sv, u.ten_dang_nhap) AS ma_sv, u.ho_ten, f.con_no AS so_tien_no, COUNT(*) AS so_lop
  FROM dbo.fn_se_huy_do_no(@hoc_ky) f JOIN dbo.TaiKhoan u ON u.id = f.sinh_vien_id LEFT JOIN dbo.SinhVien sv ON sv.tai_khoan_id = u.id
  GROUP BY sv.ma_sv, u.ten_dang_nhap, u.id, u.ho_ten, f.con_no ORDER BY ma_sv;
GO
-- số lớp đã hủy; -3 đợt đăng ký của học kỳ còn mở (sinh viên sẽ đăng ký lại được)
CREATE PROCEDURE dbo.HocPhi_huy_no @hoc_ky VARCHAR(20), @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @n INT;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'HocPhi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; RETURN -1; END
  IF EXISTS (SELECT 1 FROM dbo.DotDangKy WHERE hoc_ky = @hoc_ky AND is_deleted = 0 AND den_ngay >= GETDATE()) BEGIN ROLLBACK; RETURN -3; END
  SELECT dang_ky_id INTO #huy FROM dbo.fn_se_huy_do_no(@hoc_ky);
  SET @n = @@ROWCOUNT;
  INSERT dbo.HuyDoNoHocPhi (dang_ky_id, hoc_ky, created_user_id) SELECT dang_ky_id, @hoc_ky, @tk FROM #huy;
  DELETE FROM dbo.ThiSinh WHERE dang_ky_id IN (SELECT dang_ky_id FROM #huy);
  UPDATE dbo.DangKyHocPhan SET huy_time = GETDATE() WHERE id IN (SELECT dang_ky_id FROM #huy);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'HUY_LOP_DO_NO', 0, CONCAT(@hoc_ky, N': ', @n, N' lớp'));
  COMMIT;
  RETURN @n;
GO
-- số lớp đã khôi phục. shortcut: không kiểm tra lại sĩ số và trùng lịch; chỗ thi phải xếp lại.
CREATE PROCEDURE dbo.HocPhi_khoi_phuc @hoc_ky VARCHAR(20), @ma_sv NVARCHAR(20), @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @n INT;
  BEGIN TRAN;
  SELECT h.id, h.dang_ky_id INTO #kp
  FROM dbo.HuyDoNoHocPhi h JOIN dbo.DangKyHocPhan k ON k.id = h.dang_ky_id JOIN dbo.SinhVien s ON s.tai_khoan_id = k.sinh_vien_id
  WHERE h.hoc_ky = @hoc_ky AND h.khoi_phuc_time IS NULL AND s.ma_sv = @ma_sv
    AND NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan m WHERE m.sinh_vien_id = k.sinh_vien_id AND m.lop_id = k.lop_id AND m.huy_time IS NULL);
  SET @n = @@ROWCOUNT;
  UPDATE dbo.DangKyHocPhan SET huy_time = NULL WHERE id IN (SELECT dang_ky_id FROM #kp);
  UPDATE dbo.HuyDoNoHocPhi SET khoi_phuc_time = GETDATE() WHERE id IN (SELECT id FROM #kp);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'KHOI_PHUC_LOP_NO', 0, CONCAT(@ma_sv, N' ', @hoc_ky, N': ', @n, N' lớp'));
  COMMIT;
  RETURN @n;
GO
CREATE OR ALTER PROCEDURE dbo.HocPhi_lap @hoc_ky VARCHAR(20), @han_dong DATE, @tk INT AS
  SET XACT_ABORT ON; SET NOCOUNT ON;
  DECLARE @r INT, @moi INT, @cap INT, @bo INT, @thieu INT, @han DATE;
  BEGIN TRAN;
  EXEC @r = sp_getapplock @Resource = 'HocPhi', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF @r < 0 BEGIN ROLLBACK; SELECT -1 AS so_moi, 0 AS so_cap_nhat, 0 AS so_bo_qua, 0 AS so_thieu_don_gia; RETURN; END
  IF @han_dong IS NOT NULL
  BEGIN
    UPDATE dbo.HanDongHocPhi SET han_dong = @han_dong WHERE hoc_ky = @hoc_ky;
    IF @@ROWCOUNT = 0 INSERT dbo.HanDongHocPhi (hoc_ky, han_dong) VALUES (@hoc_ky, @han_dong);
  END
  SELECT @han = han_dong FROM dbo.HanDongHocPhi WHERE hoc_ky = @hoc_ky;
  SELECT k.sinh_vien_id AS sv, SUM(h.so_tin_chi) AS tc INTO #t
  FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id AND l.hoc_ky = @hoc_ky AND l.is_deleted = 0 JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
  -- lớp bị hủy do nợ vẫn tính tiền, để lập lại không xóa mất khoản nợ
  WHERE k.huy_time IS NULL OR EXISTS (SELECT 1 FROM dbo.HuyDoNoHocPhi x WHERE x.dang_ky_id = k.id AND x.khoi_phuc_time IS NULL) GROUP BY k.sinh_vien_id;
  SELECT t.sv, t.tc, p.don_gia, ISNULL(m.pt, 0) AS mg INTO #tinh
  FROM #t t LEFT JOIN dbo.SinhVien s ON s.tai_khoan_id = t.sv LEFT JOIN dbo.LopHanhChinh lh ON lh.id = s.lop_hanh_chinh_id
  OUTER APPLY (SELECT TOP (1) g.don_gia FROM dbo.DonGiaTinChi g
               WHERE g.is_deleted = 0 AND (g.nganh_id IS NULL OR g.nganh_id = lh.nganh_id) AND (g.khoa_hoc IS NULL OR g.khoa_hoc = lh.khoa_hoc)
               ORDER BY CASE WHEN g.nganh_id IS NOT NULL THEN 2 ELSE 0 END + CASE WHEN g.khoa_hoc IS NOT NULL THEN 1 ELSE 0 END DESC) p
  OUTER APPLY (SELECT CASE WHEN SUM(phan_tram) > 100 THEN 100 ELSE SUM(phan_tram) END AS pt FROM dbo.MienGiam
               WHERE sinh_vien_id = t.sv AND is_deleted = 0 AND loai = 'TRUONG' AND (hoc_ky IS NULL OR hoc_ky = @hoc_ky)) m;
  UPDATE f SET tong_tin_chi = x.tc, don_gia = x.don_gia, mien_giam = x.mg, phai_dong = ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), han_dong = @han
  FROM dbo.PhieuHocPhi f JOIN #tinh x ON x.sv = f.sinh_vien_id
  WHERE f.hoc_ky = @hoc_ky AND x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SET @cap = @@ROWCOUNT;
  INSERT dbo.PhieuHocPhi (sinh_vien_id, hoc_ky, tong_tin_chi, don_gia, mien_giam, phai_dong, han_dong)
  SELECT x.sv, @hoc_ky, x.tc, x.don_gia, x.mg, ROUND(x.tc * x.don_gia * (100 - x.mg) / 100, 0), @han FROM #tinh x
  WHERE x.don_gia IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.PhieuHocPhi WHERE sinh_vien_id = x.sv AND hoc_ky = @hoc_ky);
  SET @moi = @@ROWCOUNT;
  DELETE f FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND NOT EXISTS (SELECT 1 FROM #t WHERE sv = f.sinh_vien_id) AND NOT EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @bo = COUNT(*) FROM dbo.PhieuHocPhi f WHERE f.hoc_ky = @hoc_ky AND EXISTS (SELECT 1 FROM dbo.ThanhToan WHERE phieu_id = f.id);
  SELECT @thieu = COUNT(*) FROM #tinh WHERE don_gia IS NULL;
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LAP_HOC_PHI', 0, CONCAT(@hoc_ky, N': mới ', @moi, N', cập nhật ', @cap));
  COMMIT;
  SELECT @moi AS so_moi, @cap AS so_cap_nhat, @bo AS so_bo_qua, @thieu AS so_thieu_don_gia;
GO
