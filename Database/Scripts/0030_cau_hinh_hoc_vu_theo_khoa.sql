CREATE TABLE dbo.sys_cau_hinh_hoc_vu_theo_khoa (
  khoa_hoc INT NOT NULL CHECK (khoa_hoc BETWEEN 1 AND 99),
  ma VARCHAR(40) NOT NULL REFERENCES dbo.sys_cau_hinh_hoc_vu(ma),
  gia_tri DECIMAL(18,2) NOT NULL,
  created_time DATETIME NOT NULL DEFAULT GETDATE(),
  created_user_id NVARCHAR(36) NULL,
  last_modified_times DATETIME NOT NULL DEFAULT GETDATE(),
  last_modified_user_id NVARCHAR(36) NULL,
  CONSTRAINT PK_sys_cau_hinh_hoc_vu_theo_khoa PRIMARY KEY (khoa_hoc, ma)
);
GO
IF NOT EXISTS (SELECT 1 FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram')
  INSERT dbo.sys_cau_hinh_hoc_vu (ma, gia_tri, mo_ta)
  VALUES ('tot_nghiep_ha_bac_hoc_lai_phan_tram', 10, N'Hạ một bậc xếp loại khi tín chỉ học lại vượt tỷ lệ cấu hình của khóa');
GO
CREATE OR ALTER FUNCTION dbo.fn_cau_hinh_hoc_vu (@sv INT, @ma VARCHAR(40)) RETURNS TABLE AS RETURN
  SELECT COALESCE(k.gia_tri, CASE WHEN g.ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram'
    THEN CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh q WHERE q.khoa_hoc = l.khoa_hoc AND q.quy_che = 'TT56') THEN 10 ELSE 5 END
    ELSE g.gia_tri END) AS gia_tri
  FROM dbo.sys_cau_hinh_hoc_vu g
  LEFT JOIN dbo.SinhVien s ON s.tai_khoan_id = @sv
  LEFT JOIN dbo.LopHanhChinh l ON l.id = s.lop_hanh_chinh_id
  OUTER APPLY (
    SELECT c.gia_tri FROM dbo.sys_cau_hinh_hoc_vu_theo_khoa c
    WHERE c.khoa_hoc = l.khoa_hoc AND c.ma = @ma
  ) k
  WHERE g.ma = @ma;
GO
CREATE OR ALTER FUNCTION dbo.fn_cau_hinh_hoc_vu_theo_khoa (@khoa_hoc INT) RETURNS TABLE AS RETURN
  SELECT
    MAX(CASE WHEN g.ma = 'gpa_hk_ky_dau' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_hk_ky_dau,
    MAX(CASE WHEN g.ma = 'gpa_hk_ky_sau' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_hk_ky_sau,
    MAX(CASE WHEN g.ma = 'gpa_tl_nam1' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_tl_nam1,
    MAX(CASE WHEN g.ma = 'gpa_tl_nam2' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_tl_nam2,
    MAX(CASE WHEN g.ma = 'gpa_tl_nam3' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_tl_nam3,
    MAX(CASE WHEN g.ma = 'gpa_tl_nam4' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_tl_nam4,
    MAX(CASE WHEN g.ma = 'tc_f_ton_dong_toi_da' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS nguong_f,
    MAX(CASE WHEN g.ma = 'cong_no_chan_so_ngay' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS cong_no_chan_so_ngay,
    MAX(CASE WHEN g.ma = 'cong_no_chan_so_tien' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS cong_no_chan_so_tien,
    MAX(CASE WHEN g.ma = 'cong_no_chan_dang_ky' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS cong_no_chan_dang_ky,
    MAX(CASE WHEN g.ma = 'cong_no_chan_bang_diem' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS cong_no_chan_bang_diem,
    MAX(CASE WHEN g.ma = 'ctdt_chan_tien_quyet' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS ctdt_chan_tien_quyet,
    MAX(CASE WHEN g.ma = 'tot_nghiep_gpa_toi_thieu' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS tot_nghiep_gpa_toi_thieu,
    MAX(CASE WHEN g.ma = 'tot_nghiep_f_ton_toi_da' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS tot_nghiep_f_ton_toi_da,
    MAX(CASE WHEN g.ma = 'tot_nghiep_het_no' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS tot_nghiep_het_no,
    MAX(CASE WHEN g.ma = 'tot_nghiep_chuan_dau_ra' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS tot_nghiep_chuan_dau_ra,
    MAX(CASE WHEN g.ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram' THEN COALESCE(k.gia_tri, d.nguong_hoc_lai) END) AS tot_nghiep_ha_bac_hoc_lai_phan_tram,
    MAX(CASE WHEN g.ma = 'tot_nghiep_yeu_cau_ctdt' THEN COALESCE(k.gia_tri, g.gia_tri) END) AS tot_nghiep_yeu_cau_ctdt
  FROM dbo.sys_cau_hinh_hoc_vu g
  LEFT JOIN dbo.sys_cau_hinh_hoc_vu_theo_khoa k ON k.khoa_hoc = @khoa_hoc AND k.ma = g.ma
  CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh q WHERE q.khoa_hoc = @khoa_hoc AND q.quy_che = 'TT56') THEN 10 ELSE 5 END AS nguong_hoc_lai) d
  WHERE g.ma IN (
    'gpa_hk_ky_dau','gpa_hk_ky_sau','gpa_tl_nam1','gpa_tl_nam2','gpa_tl_nam3','gpa_tl_nam4','tc_f_ton_dong_toi_da',
    'cong_no_chan_so_ngay','cong_no_chan_so_tien','cong_no_chan_dang_ky','cong_no_chan_bang_diem','ctdt_chan_tien_quyet',
    'tot_nghiep_gpa_toi_thieu','tot_nghiep_f_ton_toi_da','tot_nghiep_het_no','tot_nghiep_chuan_dau_ra',
    'tot_nghiep_ha_bac_hoc_lai_phan_tram','tot_nghiep_yeu_cau_ctdt'
  );
GO
CREATE OR ALTER PROCEDURE dbo.CauHinh_khoa_hoc AS
  SELECT khoa_hoc FROM dbo.LopHanhChinh
  UNION
  SELECT khoa_hoc FROM dbo.sys_cau_hinh_hoc_vu_theo_khoa
  ORDER BY khoa_hoc DESC;
GO
CREATE OR ALTER PROCEDURE dbo.CauHinh_hoc_vu_select @khoa_hoc INT AS
  SELECT @khoa_hoc AS khoa_hoc, g.ma, g.mo_ta,
    CASE
      WHEN g.ma LIKE 'gpa[_]%' OR g.ma = 'tc_f_ton_dong_toi_da' THEN 'CANH_BAO'
      WHEN g.ma LIKE 'cong_no[_]%' OR g.ma = 'ctdt_chan_tien_quyet' THEN 'CHAN_DANG_KY'
      ELSE 'TOT_NGHIEP'
    END AS nhom,
    CASE WHEN g.ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram'
      THEN CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh q WHERE q.khoa_hoc = @khoa_hoc AND q.quy_che = 'TT56') THEN 10 ELSE 5 END
      ELSE g.gia_tri END AS gia_tri_mac_dinh,
    COALESCE(k.gia_tri, CASE WHEN g.ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram'
      THEN CASE WHEN EXISTS (SELECT 1 FROM dbo.sys_khoa_tuyen_sinh q WHERE q.khoa_hoc = @khoa_hoc AND q.quy_che = 'TT56') THEN 10 ELSE 5 END
      ELSE g.gia_tri END) AS gia_tri,
    CAST(CASE WHEN k.ma IS NULL THEN 0 ELSE 1 END AS BIT) AS ghi_de
  FROM dbo.sys_cau_hinh_hoc_vu g
  LEFT JOIN dbo.sys_cau_hinh_hoc_vu_theo_khoa k ON k.khoa_hoc = @khoa_hoc AND k.ma = g.ma
  WHERE g.ma IN (
    'gpa_hk_ky_dau','gpa_hk_ky_sau','gpa_tl_nam1','gpa_tl_nam2','gpa_tl_nam3','gpa_tl_nam4','tc_f_ton_dong_toi_da',
    'cong_no_chan_so_ngay','cong_no_chan_so_tien','cong_no_chan_dang_ky','cong_no_chan_bang_diem','ctdt_chan_tien_quyet',
    'tot_nghiep_gpa_toi_thieu','tot_nghiep_f_ton_toi_da','tot_nghiep_het_no','tot_nghiep_chuan_dau_ra',
    'tot_nghiep_ha_bac_hoc_lai_phan_tram','tot_nghiep_yeu_cau_ctdt'
  )
  ORDER BY CASE
    WHEN g.ma LIKE 'gpa[_]%' OR g.ma = 'tc_f_ton_dong_toi_da' THEN 1
    WHEN g.ma LIKE 'cong_no[_]%' OR g.ma = 'ctdt_chan_tien_quyet' THEN 2
    ELSE 3
  END, g.ma;
GO
CREATE OR ALTER PROCEDURE dbo.CauHinh_hoc_vu_luu
  @khoa_hoc INT, @ma VARCHAR(40), @gia_tri DECIMAL(18,2), @tk INT AS
  SET XACT_ABORT ON;
  IF @khoa_hoc NOT BETWEEN 1 AND 99 OR @ma NOT IN (
    'gpa_hk_ky_dau','gpa_hk_ky_sau','gpa_tl_nam1','gpa_tl_nam2','gpa_tl_nam3','gpa_tl_nam4','tc_f_ton_dong_toi_da',
    'cong_no_chan_so_ngay','cong_no_chan_so_tien','cong_no_chan_dang_ky','cong_no_chan_bang_diem','ctdt_chan_tien_quyet',
    'tot_nghiep_gpa_toi_thieu','tot_nghiep_f_ton_toi_da','tot_nghiep_het_no','tot_nghiep_chuan_dau_ra',
    'tot_nghiep_ha_bac_hoc_lai_phan_tram','tot_nghiep_yeu_cau_ctdt'
  ) OR NOT EXISTS (SELECT 1 FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = @ma) RETURN -2;
  IF (@ma LIKE 'gpa[_]%' OR @ma = 'tot_nghiep_gpa_toi_thieu') AND @gia_tri NOT BETWEEN 0 AND 4 RETURN -2;
  IF @ma IN ('tc_f_ton_dong_toi_da','tot_nghiep_f_ton_toi_da') AND @gia_tri NOT BETWEEN 0 AND 400 RETURN -2;
  IF @ma = 'cong_no_chan_so_ngay' AND @gia_tri NOT BETWEEN 1 AND 3650 RETURN -2;
  IF @ma = 'cong_no_chan_so_tien' AND @gia_tri NOT BETWEEN 0 AND 1000000000 RETURN -2;
  IF @ma = 'tot_nghiep_ha_bac_hoc_lai_phan_tram' AND @gia_tri NOT BETWEEN 0 AND 100 RETURN -2;
  IF @ma IN ('tc_f_ton_dong_toi_da','tot_nghiep_f_ton_toi_da','cong_no_chan_so_ngay','cong_no_chan_so_tien')
    AND @gia_tri <> FLOOR(@gia_tri) RETURN -2;
  IF @ma IN ('cong_no_chan_dang_ky','cong_no_chan_bang_diem','ctdt_chan_tien_quyet','tot_nghiep_het_no','tot_nghiep_chuan_dau_ra','tot_nghiep_yeu_cau_ctdt')
    AND @gia_tri NOT IN (0,1) RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.sys_cau_hinh_hoc_vu_theo_khoa WITH (UPDLOCK, HOLDLOCK) WHERE khoa_hoc = @khoa_hoc AND ma = @ma)
    UPDATE dbo.sys_cau_hinh_hoc_vu_theo_khoa
    SET gia_tri = @gia_tri, last_modified_times = GETDATE(), last_modified_user_id = @tk
    WHERE khoa_hoc = @khoa_hoc AND ma = @ma;
  ELSE
    INSERT dbo.sys_cau_hinh_hoc_vu_theo_khoa (khoa_hoc, ma, gia_tri, created_user_id)
    VALUES (@khoa_hoc, @ma, @gia_tri, @tk);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung)
  VALUES (@tk, 'CAU_HINH_HOC_VU', @khoa_hoc, CONCAT(@ma, N' = ', @gia_tri));
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.CauHinh_hoc_vu_xoa @khoa_hoc INT, @ma VARCHAR(40), @tk INT AS
  SET XACT_ABORT ON;
  IF @khoa_hoc NOT BETWEEN 1 AND 99 OR @ma NOT IN (
    'gpa_hk_ky_dau','gpa_hk_ky_sau','gpa_tl_nam1','gpa_tl_nam2','gpa_tl_nam3','gpa_tl_nam4','tc_f_ton_dong_toi_da',
    'cong_no_chan_so_ngay','cong_no_chan_so_tien','cong_no_chan_dang_ky','cong_no_chan_bang_diem','ctdt_chan_tien_quyet',
    'tot_nghiep_gpa_toi_thieu','tot_nghiep_f_ton_toi_da','tot_nghiep_het_no','tot_nghiep_chuan_dau_ra',
    'tot_nghiep_ha_bac_hoc_lai_phan_tram','tot_nghiep_yeu_cau_ctdt'
  ) RETURN -2;
  BEGIN TRAN;
  DELETE dbo.sys_cau_hinh_hoc_vu_theo_khoa WHERE khoa_hoc = @khoa_hoc AND ma = @ma;
  IF @@ROWCOUNT = 0 BEGIN ROLLBACK; RETURN -2; END
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung)
  VALUES (@tk, 'KHOI_PHUC_CAU_HINH_HOC_VU', @khoa_hoc, @ma);
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER FUNCTION dbo.fn_hoc_vu (@sv INT, @hk VARCHAR(20)) RETURNS TABLE AS RETURN
SELECT r.so_hoc_ky, r.gpa_hk, r.tc_dk, r.tc_truot, r.gpa_tl, r.tc_tl, r.tc_f_ton,
  CAST(CASE WHEN r.tc_dk > 0 AND (r.gpa_hk < r.nguong_hk OR r.gpa_tl < r.nguong_tl OR r.tc_f_ton > r.nguong_f) THEN 1 ELSE 0 END AS BIT) AS canh_bao,
  CONCAT(CASE WHEN r.gpa_hk < r.nguong_hk THEN CONCAT(N'Điểm TB học kỳ dưới ', r.nguong_hk, N'. ') END,
         CASE WHEN r.gpa_tl < r.nguong_tl THEN CONCAT(N'Điểm TB tích lũy dưới ', r.nguong_tl, N'. ') END,
         CASE WHEN r.tc_f_ton > r.nguong_f THEN CONCAT(N'Tín chỉ F tồn đọng ', r.tc_f_ton, N' (tối đa ', CAST(r.nguong_f AS INT), N').') END) AS ly_do
FROM (
  SELECT hk.so_hoc_ky, hk.gpa_hk, hk.tc_dk, hk.tc_truot, tl.gpa_tl, tl.tc_tl, tl.tc_f_ton,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, CASE WHEN hk.so_hoc_ky <= 1 THEN 'gpa_hk_ky_dau' ELSE 'gpa_hk_ky_sau' END)) AS nguong_hk,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, CONCAT('gpa_tl_nam', CASE WHEN (hk.so_hoc_ky + 1) / 2 > 4 THEN 4 ELSE (hk.so_hoc_ky + 1) / 2 END))) AS nguong_tl,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, 'tc_f_ton_dong_toi_da')) AS nguong_f
  FROM (SELECT (SELECT COUNT(DISTINCT hoc_ky) FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky <= @hk) AS so_hoc_ky,
          CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_hk,
          ISNULL(SUM(so_tin_chi), 0) AS tc_dk, ISNULL(SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END), 0) AS tc_truot
        FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky = @hk) hk
  CROSS JOIN (SELECT CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
          ISNULL(SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END), 0) AS tc_tl, ISNULL(SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END), 0) AS tc_f_ton
        FROM (SELECT he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn
              FROM dbo.v_ket_qua_hoc_phan WHERE sinh_vien_id = @sv AND hoc_ky <= @hk) x WHERE x.rn = 1) tl
) r;
GO
CREATE OR ALTER FUNCTION dbo.fn_hoc_vu_nhom (@hk VARCHAR(20)) RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_hk, r.tc_dk, r.tc_truot, r.gpa_tl, r.tc_tl, r.tc_f_ton,
  CAST(CASE WHEN r.tc_dk > 0 AND (r.gpa_hk < c.nguong_hk_ky_dau
      OR r.gpa_hk < c.nguong_hk_ky_sau AND r.so_hoc_ky > 1
      OR r.gpa_tl < c.nguong_tl_nam1 AND r.so_hoc_ky <= 2
      OR r.gpa_tl < c.nguong_tl_nam2 AND r.so_hoc_ky BETWEEN 3 AND 4
      OR r.gpa_tl < c.nguong_tl_nam3 AND r.so_hoc_ky BETWEEN 5 AND 6
      OR r.gpa_tl < c.nguong_tl_nam4 AND r.so_hoc_ky >= 7
      OR r.tc_f_ton > c.nguong_f) THEN 1 ELSE 0 END AS BIT) AS canh_bao,
  CONCAT(CASE WHEN r.gpa_hk < CASE WHEN r.so_hoc_ky <= 1 THEN c.nguong_hk_ky_dau ELSE c.nguong_hk_ky_sau END
           THEN CONCAT(N'Điểm TB học kỳ dưới ', CASE WHEN r.so_hoc_ky <= 1 THEN c.nguong_hk_ky_dau ELSE c.nguong_hk_ky_sau END, N'. ') END,
         CASE WHEN r.gpa_tl < CASE WHEN r.so_hoc_ky <= 2 THEN c.nguong_tl_nam1
                                  WHEN r.so_hoc_ky <= 4 THEN c.nguong_tl_nam2
                                  WHEN r.so_hoc_ky <= 6 THEN c.nguong_tl_nam3
                                  ELSE c.nguong_tl_nam4 END
           THEN CONCAT(N'Điểm TB tích lũy dưới ', CASE WHEN r.so_hoc_ky <= 2 THEN c.nguong_tl_nam1
                                                        WHEN r.so_hoc_ky <= 4 THEN c.nguong_tl_nam2
                                                        WHEN r.so_hoc_ky <= 6 THEN c.nguong_tl_nam3
                                                        ELSE c.nguong_tl_nam4 END, N'. ') END,
         CASE WHEN r.tc_f_ton > c.nguong_f THEN CONCAT(N'Tín chỉ F tồn đọng ', r.tc_f_ton, N' (tối đa ', CAST(c.nguong_f AS INT), N').') END) AS ly_do
FROM (
  SELECT hk.sinh_vien_id, nk.so_hoc_ky, hk.gpa_hk, hk.tc_dk, hk.tc_truot, tl.gpa_tl, tl.tc_tl, tl.tc_f_ton
  FROM (SELECT sinh_vien_id, CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_hk,
          SUM(so_tin_chi) AS tc_dk, SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END) AS tc_truot
        FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky = @hk GROUP BY sinh_vien_id) hk
  JOIN (SELECT sinh_vien_id, COUNT(DISTINCT hoc_ky) AS so_hoc_ky
        FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky <= @hk GROUP BY sinh_vien_id) nk ON nk.sinh_vien_id = hk.sinh_vien_id
  JOIN (SELECT x.sinh_vien_id, CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
          SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END) AS tc_tl,
          SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END) AS tc_f_ton
        FROM (SELECT sinh_vien_id, he4, so_tin_chi,
                ROW_NUMBER() OVER (PARTITION BY sinh_vien_id, hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn
              FROM dbo.v_ket_qua_hoc_phan WHERE hoc_ky <= @hk) x
        WHERE x.rn = 1 GROUP BY x.sinh_vien_id) tl ON tl.sinh_vien_id = hk.sinh_vien_id
) r
JOIN dbo.SinhVien sv ON sv.tai_khoan_id = r.sinh_vien_id
JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
CROSS APPLY dbo.fn_cau_hinh_hoc_vu_theo_khoa(l.khoa_hoc) c;
GO
CREATE OR ALTER FUNCTION dbo.fn_bi_chan_cong_no (@sv INT) RETURNS TABLE AS RETURN
SELECT TOP (1) v.hoc_ky, v.con_no AS so_tien_no, DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) AS so_ngay_qua_han
FROM dbo.v_hoc_phi v
WHERE v.sinh_vien_id = @sv AND v.han_dong IS NOT NULL
  AND v.con_no >= (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, 'cong_no_chan_so_tien'))
  AND DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) >= (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, 'cong_no_chan_so_ngay'))
  AND NOT EXISTS (SELECT 1 FROM dbo.MienTruCongNo m WHERE m.sinh_vien_id = @sv AND m.is_deleted = 0 AND m.den_ngay >= CAST(GETDATE() AS DATE))
ORDER BY DATEDIFF(DAY, v.han_dong, CAST(GETDATE() AS DATE)) DESC;
GO
CREATE OR ALTER PROCEDURE dbo.DangKy_insert @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  EXEC sp_getapplock @Resource = 'LichHoc', @LockMode = 'Shared', @LockOwner = 'Transaction', @LockTimeout = 10000;
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WITH (UPDLOCK) JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'SINH_VIEN' WHERE t.id = @sv)
  BEGIN ROLLBACK; RETURN -5; END
  IF (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, 'cong_no_chan_dang_ky')) = 1
     AND EXISTS (SELECT 1 FROM dbo.fn_bi_chan_cong_no(@sv)) BEGIN ROLLBACK; RETURN -7; END
  DECLARE @hk VARCHAR(20), @hp INT, @si_so INT, @tc INT, @max INT;
  SELECT @hk = l.hoc_ky, @hp = l.hoc_phan_id, @si_so = l.si_so_toi_da, @tc = h.so_tin_chi
  FROM dbo.LopHocPhan l WITH (UPDLOCK) JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @lop AND l.is_deleted = 0;
  SELECT @max = tin_chi_toi_da FROM dbo.DotDangKy WHERE hoc_ky = @hk AND is_deleted = 0 AND GETDATE() BETWEEN tu_ngay AND den_ngay;
  IF @max IS NULL BEGIN ROLLBACK; RETURN -1; END
  IF (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@sv, 'ctdt_chan_tien_quyet')) = 1 AND EXISTS (
    SELECT 1 FROM dbo.HocPhanTienQuyet tq WHERE tq.hoc_phan_id = @hp AND (
      (tq.loai = 'DAT' AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = tq.tien_quyet_id AND r.he4 >= 1))
      OR (tq.loai = 'HOC_TRUOC' AND NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
          WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = tq.tien_quyet_id AND l.hoc_ky < @hk))
    )
  ) BEGIN ROLLBACK; RETURN -8; END
  IF EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
             WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_ky = @hk AND l.hoc_phan_id = @hp)
  BEGIN ROLLBACK; RETURN -3; END
  IF (SELECT COUNT(*) FROM dbo.DangKyHocPhan WHERE lop_id = @lop AND huy_time IS NULL) >= @si_so BEGIN ROLLBACK; RETURN -2; END
  IF @tc + ISNULL((SELECT SUM(h.so_tin_chi) FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
                   WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_ky = @hk), 0) > @max
  BEGIN ROLLBACK; RETURN -4; END
  IF EXISTS (SELECT 1 FROM dbo.LichHoc n
             JOIN dbo.LichHoc c ON c.thu = n.thu AND c.tiet_bat_dau <= n.tiet_bat_dau + n.so_tiet - 1 AND n.tiet_bat_dau <= c.tiet_bat_dau + c.so_tiet - 1
             JOIN dbo.DangKyHocPhan k ON k.lop_id = c.lop_id AND k.sinh_vien_id = @sv AND k.huy_time IS NULL
             JOIN dbo.LopHocPhan l ON l.id = c.lop_id AND l.hoc_ky = @hk WHERE n.lop_id = @lop)
  BEGIN ROLLBACK; RETURN -6; END
  INSERT dbo.DangKyHocPhan (sinh_vien_id, lop_id) VALUES (@sv, @lop);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id) VALUES (@sv, 'DANG_KY_LOP', @lop);
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.CongNo_cua_toi @tk INT AS
  SELECT c.hoc_ky, c.so_tien_no, c.so_ngay_qua_han,
    CAST(CASE WHEN (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@tk, 'cong_no_chan_dang_ky')) = 1 THEN 1 ELSE 0 END AS BIT) AS chan_dang_ky,
    CAST(CASE WHEN (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(@tk, 'cong_no_chan_bang_diem')) = 1 THEN 1 ELSE 0 END AS BIT) AS chan_bang_diem
  FROM dbo.fn_bi_chan_cong_no(@tk) c;
GO
CREATE OR ALTER FUNCTION dbo.fn_xet_tot_nghiep () RETURNS TABLE AS RETURN
SELECT r.sinh_vien_id, r.so_hoc_ky, r.gpa_tl, r.tc_tl, r.tc_f_ton, r.tc_hoc_lai, r.tin_chi_toi_thieu, r.so_nam_chuan, r.tong_no, r.ngoai_ngu, r.tin_hoc,
  CASE WHEN r.tc_hoc_lai * 100.0 > r.tin_chi_toi_thieu * r.nguong_hoc_lai AND x.ten IN (N'Xuất sắc', N'Giỏi') THEN CASE WHEN x.ten = N'Xuất sắc' THEN N'Giỏi' ELSE N'Khá' END ELSE x.ten END AS xep_loai,
  f.du_dieu_kien, CAST(CASE WHEN r.so_hoc_ky <= r.so_nam_chuan * 2 THEN 1 ELSE 0 END AS BIT) AS dung_han,
  CONCAT(CASE WHEN r.tc_tl < r.tin_chi_toi_thieu THEN CONCAT(N'Thiếu tín chỉ (', r.tc_tl, N'/', r.tin_chi_toi_thieu, N'). ') END,
         CASE WHEN r.gpa_tl IS NULL OR r.gpa_tl < r.nguong_gpa THEN N'Điểm TB tích lũy chưa đạt. ' END,
         CASE WHEN r.co_ctdt = 0 AND r.tc_f_ton > r.nguong_f THEN N'Còn học phần điểm F. ' END,
         CASE WHEN r.nguong_het_no = 1 AND r.tong_no > 0 THEN CONCAT(N'Còn nợ học phí ', FORMAT(r.tong_no, 'N0', 'vi-VN'), N' đ. ') END,
         CASE WHEN r.nguong_chuan = 1 AND r.ngoai_ngu = 0 THEN N'Chưa đạt chuẩn ngoại ngữ. ' END,
         CASE WHEN r.nguong_chuan = 1 AND r.tin_hoc = 0 THEN N'Chưa đạt chuẩn tin học. ' END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.bb_thieu > 0 THEN CONCAT(N'Thiếu ', r.bb_thieu, N' học phần bắt buộc. ') END,
         CASE WHEN r.nguong_ctdt = 1 AND r.co_ctdt = 1 AND r.tc_tu_chon < r.tin_chi_tu_chon_toi_thieu THEN CONCAT(N'Thiếu tín chỉ tự chọn (', r.tc_tu_chon, N'/', r.tin_chi_tu_chon_toi_thieu, N'). ') END,
         CASE WHEN r.nguong_ctdt = 1 AND r.nhom_thieu > 0 THEN CONCAT(N'Chưa đủ ', r.nhom_thieu, N' nhóm tự chọn. ') END) AS ly_do
FROM (
  SELECT sv.tai_khoan_id AS sinh_vien_id, ISNULL(nk.so_hoc_ky, 0) AS so_hoc_ky, tl.gpa_tl, ISNULL(tl.tc_tl, 0) AS tc_tl, ISNULL(tl.tc_f_ton, 0) AS tc_f_ton, ISNULL(hl.tc_hoc_lai, 0) AS tc_hoc_lai,
    n.tin_chi_toi_thieu, n.so_nam_chuan, ISNULL(dn.tong_no, 0) AS tong_no, ISNULL(cd.ngoai_ngu, 0) AS ngoai_ngu, ISNULL(cd.tin_hoc, 0) AS tin_hoc,
    ISNULL(ct.bb_thieu, 0) AS bb_thieu, ISNULL(nt.nhom_thieu, 0) AS nhom_thieu, ISNULL(ct.tc_tu_chon, 0) AS tc_tu_chon, n.tin_chi_tu_chon_toi_thieu,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = n.id AND khoa_hoc IN (0, l.khoa_hoc)) THEN 1 ELSE 0 END AS BIT) AS co_ctdt,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_gpa_toi_thieu')) AS nguong_gpa,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_f_ton_toi_da')) AS nguong_f,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_het_no')) AS nguong_het_no,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_chuan_dau_ra')) AS nguong_chuan,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_ha_bac_hoc_lai_phan_tram')) AS nguong_hoc_lai,
    (SELECT gia_tri FROM dbo.fn_cau_hinh_hoc_vu(sv.tai_khoan_id, 'tot_nghiep_yeu_cau_ctdt')) AS nguong_ctdt
  FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  LEFT JOIN (SELECT x.sinh_vien_id, CAST(ROUND(SUM(x.he4 * x.so_tin_chi) / NULLIF(SUM(x.so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
               SUM(CASE WHEN x.he4 >= 1 THEN x.so_tin_chi ELSE 0 END) AS tc_tl, SUM(CASE WHEN x.he4 < 1 THEN x.so_tin_chi ELSE 0 END) AS tc_f_ton
             FROM (SELECT sinh_vien_id, he4, so_tin_chi, ROW_NUMBER() OVER (PARTITION BY sinh_vien_id, hoc_phan_id ORDER BY he4 DESC, hoc_ky DESC) AS rn FROM dbo.v_ket_qua_hoc_phan) x
             WHERE x.rn = 1 GROUP BY x.sinh_vien_id) tl ON tl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, COUNT(DISTINCT hoc_ky) AS so_hoc_ky FROM dbo.v_ket_qua_hoc_phan GROUP BY sinh_vien_id) nk ON nk.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(so_tin_chi) AS tc_hoc_lai FROM (SELECT sinh_vien_id, hoc_phan_id, MAX(so_tin_chi) AS so_tin_chi FROM dbo.v_ket_qua_hoc_phan
             GROUP BY sinh_vien_id, hoc_phan_id HAVING COUNT(*) >= 2 AND MIN(he4) < 1) y GROUP BY sinh_vien_id) hl ON hl.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT sinh_vien_id, SUM(con_no) AS tong_no FROM dbo.v_hoc_phi GROUP BY sinh_vien_id) dn ON dn.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN dbo.ChuanDauRa cd ON cd.sinh_vien_id = sv.tai_khoan_id
  LEFT JOIN (SELECT s2.tai_khoan_id AS sv, SUM(CASE WHEN c.loai = 'BAT_BUOC' AND d.hoc_phan_id IS NULL THEN 1 ELSE 0 END) AS bb_thieu,
               SUM(CASE WHEN c.loai = 'TU_CHON' AND d.hoc_phan_id IS NOT NULL THEN hp.so_tin_chi ELSE 0 END) AS tc_tu_chon
             FROM dbo.SinhVien s2 JOIN dbo.LopHanhChinh l2 ON l2.id = s2.lop_hanh_chinh_id CROSS APPLY dbo.fn_khoa_ctdt(l2.nganh_id, l2.khoa_hoc) k2 JOIN dbo.ChuongTrinhHocPhan c ON c.nganh_id = l2.nganh_id AND c.khoa_hoc = k2.khoa JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
             LEFT JOIN (SELECT DISTINCT sinh_vien_id, hoc_phan_id FROM dbo.v_ket_qua_hoc_phan WHERE he4 >= 1) d ON d.sinh_vien_id = s2.tai_khoan_id AND d.hoc_phan_id = c.hoc_phan_id
             WHERE s2.trang_thai = 'DANG_HOC' GROUP BY s2.tai_khoan_id) ct ON ct.sv = sv.tai_khoan_id
  LEFT JOIN (SELECT s3.tai_khoan_id AS sv, COUNT(*) AS nhom_thieu
             FROM dbo.SinhVien s3 JOIN dbo.LopHanhChinh l3 ON l3.id = s3.lop_hanh_chinh_id CROSS APPLY dbo.fn_khoa_ctdt(l3.nganh_id, l3.khoa_hoc) k3
             JOIN dbo.NhomTuChon nh ON nh.nganh_id = l3.nganh_id AND nh.khoa_hoc = k3.khoa
             WHERE s3.trang_thai = 'DANG_HOC' AND EXISTS (SELECT 1 FROM (SELECT COUNT(*) AS so, ISNULL(SUM(hp.so_tin_chi), 0) AS tc
                 FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id
                 WHERE c.nhom_id = nh.id AND EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = s3.tai_khoan_id AND r.hoc_phan_id = c.hoc_phan_id AND r.he4 >= 1)) d
               WHERE d.so < nh.so_mon_toi_thieu OR d.tc < nh.tin_chi_toi_thieu)
             GROUP BY s3.tai_khoan_id) nt ON nt.sv = sv.tai_khoan_id
  WHERE sv.trang_thai = 'DANG_HOC'
) r
OUTER APPLY (SELECT TOP (1) ten FROM dbo.sys_xep_loai_hoc_luc WHERE r.gpa_tl >= tu ORDER BY tu DESC) x
CROSS APPLY (SELECT CAST(CASE WHEN r.tc_tl >= r.tin_chi_toi_thieu AND r.gpa_tl >= r.nguong_gpa AND (r.co_ctdt = 1 OR r.tc_f_ton <= r.nguong_f)
  AND (r.nguong_het_no = 0 OR r.tong_no <= 0) AND (r.nguong_chuan = 0 OR (r.ngoai_ngu = 1 AND r.tin_hoc = 1))
  AND (r.nguong_ctdt = 0 OR r.co_ctdt = 0 OR (r.bb_thieu = 0 AND r.tc_tu_chon >= r.tin_chi_tu_chon_toi_thieu))
  AND (r.nguong_ctdt = 0 OR r.nhom_thieu = 0) THEN 1 ELSE 0 END AS BIT) AS du_dieu_kien) f;
GO
