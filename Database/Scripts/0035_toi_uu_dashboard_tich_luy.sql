CREATE OR ALTER PROCEDURE dbo.TongQuan_select @hoc_ky VARCHAR(20), @tk INT AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, ISNULL(
    (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan),
    (SELECT MAX(hoc_ky) FROM dbo.DotDangKy WHERE is_deleted = 0)
  ));

  SELECT sv.tai_khoan_id AS sv_id, sv.trang_thai, l.khoa_hoc, g.khoa_id, k.ten AS ten_khoa
  INTO #sv
  FROM dbo.SinhVien sv
  JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
  JOIN dbo.Nganh g ON g.id = l.nganh_id
  JOIN dbo.Khoa k ON k.id = g.khoa_id
  WHERE g.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk));
  CREATE UNIQUE CLUSTERED INDEX IX_sv_id ON #sv (sv_id);

  SELECT TOP (6) hoc_ky INTO #hk
  FROM (SELECT DISTINCT hoc_ky FROM dbo.v_ket_qua_hoc_phan) x
  ORDER BY hoc_ky DESC;

  SELECT r.sinh_vien_id, r.hoc_ky, r.hoc_phan_id, r.so_tin_chi, r.he4
  INTO #kq
  FROM dbo.v_ket_qua_hoc_phan r
  WHERE EXISTS (SELECT 1 FROM #sv s WHERE s.sv_id = r.sinh_vien_id);
  CREATE CLUSTERED INDEX IX_kq_sinh_vien_hoc_ky_hoc_phan ON #kq (sinh_vien_id, hoc_ky, hoc_phan_id);
  CREATE NONCLUSTERED INDEX IX_kq_sinh_vien_hoc_phan_he4_hoc_ky
    ON #kq (sinh_vien_id, hoc_phan_id, he4 DESC, hoc_ky DESC) INCLUDE (so_tin_chi);

  SELECT DISTINCT s.khoa_hoc, c.nguong_hk_ky_dau, c.nguong_hk_ky_sau,
    c.nguong_tl_nam1, c.nguong_tl_nam2, c.nguong_tl_nam3, c.nguong_tl_nam4, c.nguong_f
  INTO #nguong
  FROM (SELECT DISTINCT khoa_hoc FROM #sv) s
  CROSS APPLY dbo.fn_cau_hinh_hoc_vu_theo_khoa(s.khoa_hoc) c;
  CREATE UNIQUE CLUSTERED INDEX IX_nguong_khoa_hoc ON #nguong (khoa_hoc);

  SELECT hoc_ky INTO #moc FROM #hk
  UNION
  SELECT @hk WHERE @hk IS NOT NULL;
  CREATE UNIQUE CLUSTERED INDEX IX_moc_hoc_ky ON #moc (hoc_ky);

  SELECT sinh_vien_id, hoc_ky,
    CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_hk,
    SUM(so_tin_chi) AS tc_dk,
    SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END) AS tc_truot
  INTO #hk_kq
  FROM #kq
  GROUP BY sinh_vien_id, hoc_ky;
  CREATE UNIQUE CLUSTERED INDEX IX_hk_kq_sinh_vien_hoc_ky ON #hk_kq (sinh_vien_id, hoc_ky);

  SELECT sinh_vien_id, hoc_phan_id, MIN(hoc_ky) AS hoc_ky_dau
  INTO #kq_hoc_phan
  FROM #kq
  GROUP BY sinh_vien_id, hoc_phan_id;
  CREATE UNIQUE CLUSTERED INDEX IX_kq_hoc_phan_sinh_vien_hoc_phan
    ON #kq_hoc_phan (sinh_vien_id, hoc_phan_id);

  ;WITH x AS (
    SELECT m.hoc_ky AS moc, c.sinh_vien_id, r.he4, r.so_tin_chi
    FROM #moc m
    JOIN #kq_hoc_phan c ON c.hoc_ky_dau <= m.hoc_ky
    CROSS APPLY (
      SELECT TOP (1) q.he4, q.so_tin_chi
      FROM #kq q
      WHERE q.sinh_vien_id = c.sinh_vien_id
        AND q.hoc_phan_id = c.hoc_phan_id
        AND q.hoc_ky <= m.hoc_ky
      ORDER BY q.he4 DESC, q.hoc_ky DESC
    ) r
  )
  SELECT moc, sinh_vien_id,
    CAST(ROUND(SUM(he4 * so_tin_chi) / NULLIF(SUM(so_tin_chi), 0), 2) AS DECIMAL(3,2)) AS gpa_tl,
    SUM(CASE WHEN he4 >= 1 THEN so_tin_chi ELSE 0 END) AS tc_tl,
    SUM(CASE WHEN he4 < 1 THEN so_tin_chi ELSE 0 END) AS tc_f_ton
  INTO #tl
  FROM x
  GROUP BY moc, sinh_vien_id;
  CREATE UNIQUE CLUSTERED INDEX IX_tl_moc_sinh_vien ON #tl (moc, sinh_vien_id);

  ;WITH hoc_ky_dem AS (
    SELECT sinh_vien_id, hoc_ky, gpa_hk, tc_dk, tc_truot,
      COUNT(*) OVER (
        PARTITION BY sinh_vien_id ORDER BY hoc_ky ROWS UNBOUNDED PRECEDING
      ) AS so_hoc_ky
    FROM #hk_kq
  )
  SELECT h.sinh_vien_id AS sv_id, s.khoa_id, h.hoc_ky, h.tc_dk,
    CAST(CASE WHEN h.tc_dk > 0 AND (
        h.gpa_hk < c.nguong_hk_ky_dau
        OR h.gpa_hk < c.nguong_hk_ky_sau AND h.so_hoc_ky > 1
        OR t.gpa_tl < c.nguong_tl_nam1 AND h.so_hoc_ky <= 2
        OR t.gpa_tl < c.nguong_tl_nam2 AND h.so_hoc_ky BETWEEN 3 AND 4
        OR t.gpa_tl < c.nguong_tl_nam3 AND h.so_hoc_ky BETWEEN 5 AND 6
        OR t.gpa_tl < c.nguong_tl_nam4 AND h.so_hoc_ky >= 7
        OR t.tc_f_ton > c.nguong_f
      ) THEN 1 ELSE 0 END AS BIT) AS canh_bao
  INTO #hv
  FROM hoc_ky_dem h
  JOIN #tl t ON t.moc = h.hoc_ky AND t.sinh_vien_id = h.sinh_vien_id
  JOIN #sv s ON s.sv_id = h.sinh_vien_id
  JOIN #nguong c ON c.khoa_hoc = s.khoa_hoc;
  CREATE UNIQUE CLUSTERED INDEX IX_hv_hoc_ky_sinh_vien ON #hv (hoc_ky, sv_id);

  SELECT h.sv_id, h.khoa_id, h.canh_bao
  INTO #cb
  FROM #hv h
  JOIN #sv s ON s.sv_id = h.sv_id
  WHERE h.hoc_ky = @hk AND s.trang_thai = 'DANG_HOC' AND h.tc_dk > 0;
  CREATE UNIQUE CLUSTERED INDEX IX_cb_sv_id ON #cb (sv_id);

  SELECT h.hoc_ky,
    CAST(100.0 * SUM(CASE WHEN s.sv_id IS NOT NULL AND v.canh_bao = 1 THEN 1 ELSE 0 END)
      / NULLIF(COUNT(s.sv_id), 0) AS DECIMAL(5,1)) AS ty_le_canh_bao
  INTO #xh
  FROM #hk h
  LEFT JOIN #hv v ON v.hoc_ky = h.hoc_ky AND v.tc_dk > 0
  LEFT JOIN #sv s ON s.sv_id = v.sv_id AND s.trang_thai = 'DANG_HOC'
  GROUP BY h.hoc_ky;

  SELECT (
    SELECT
      @hk AS hoc_ky,
      (SELECT hoc_ky FROM (SELECT DISTINCT hoc_ky FROM dbo.DotDangKy WHERE is_deleted = 0) x ORDER BY hoc_ky DESC FOR JSON PATH) AS danh_sach_hoc_ky,
      (SELECT COUNT(*) FROM #sv) AS tong_sv,
      (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'DANG_HOC') AS dang_hoc,
      (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'TOT_NGHIEP') AS da_tot_nghiep,
      (SELECT COUNT(*) FROM #cb) AS so_sv_xet,
      (SELECT COUNT(*) FROM #cb WHERE canh_bao = 1) AS canh_bao,
      (SELECT s.khoa_hoc,
        SUM(CASE WHEN dk.sv_id IS NOT NULL THEN 1 ELSE 0 END) AS da_dang_ky,
        SUM(CASE WHEN dk.sv_id IS NULL THEN 1 ELSE 0 END) AS chua_dang_ky
       FROM #sv s
       OUTER APPLY (
         SELECT TOP (1) k.sinh_vien_id AS sv_id
         FROM dbo.DangKyHocPhan k
         JOIN dbo.LopHocPhan l ON l.id = k.lop_id
         WHERE k.sinh_vien_id = s.sv_id AND k.huy_time IS NULL AND l.hoc_ky = @hk
       ) dk
       WHERE s.trang_thai = 'DANG_HOC'
       GROUP BY s.khoa_hoc ORDER BY s.khoa_hoc FOR JSON PATH) AS dang_ky_theo_khoa_hoc,
      (SELECT SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END) AS dat,
        SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) AS khong_dat
       FROM #kq r WHERE r.hoc_ky = @hk FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS ket_qua,
      (SELECT s.ten_khoa AS ten, COUNT(*) AS tong_sv,
        SUM(CASE WHEN s.trang_thai = 'DANG_HOC' THEN 1 ELSE 0 END) AS dang_hoc,
        SUM(CASE WHEN s.trang_thai = 'TOT_NGHIEP' THEN 1 ELSE 0 END) AS da_tot_nghiep,
        SUM(CASE WHEN c.canh_bao = 1 THEN 1 ELSE 0 END) AS canh_bao
       FROM #sv s LEFT JOIN #cb c ON c.sv_id = s.sv_id
       GROUP BY s.khoa_id, s.ten_khoa ORDER BY s.ten_khoa FOR JSON PATH) AS theo_khoa,
      (SELECT h.hoc_ky,
        (SELECT CAST(100.0 * SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0) AS DECIMAL(5,1)) FROM #kq r WHERE r.hoc_ky = h.hoc_ky) AS ty_le_dat,
        (SELECT x.ty_le_canh_bao FROM #xh x WHERE x.hoc_ky = h.hoc_ky) AS ty_le_canh_bao
       FROM #hk h ORDER BY h.hoc_ky FOR JSON PATH) AS xu_huong,
      (SELECT TOP (5) hp.ten, k.ten AS don_vi, COUNT(*) AS so_sv,
        SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) AS so_truot,
        CAST(100.0 * SUM(CASE WHEN r.he4 < 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS ty_le_truot
       FROM #kq r
       JOIN dbo.HocPhan hp ON hp.id = r.hoc_phan_id
       JOIN dbo.BoMon b ON b.id = hp.bo_mon_id
       JOIN dbo.Khoa k ON k.id = b.khoa_id
       WHERE r.hoc_ky = @hk
       GROUP BY hp.id, hp.ten, k.ten HAVING COUNT(*) >= 5
       ORDER BY ty_le_truot DESC, hp.ten FOR JSON PATH) AS hoc_phan_truot,
      (SELECT TOP (6) t.ten_dang_nhap, n.hanh_dong, n.created_time
       FROM dbo.sys_nhat_ky n
       LEFT JOIN dbo.TaiKhoan t ON t.id = n.nguoi_thuc_hien
       WHERE EXISTS (
         SELECT 1 FROM dbo.sys_quyen q
         JOIN dbo.TaiKhoan_VaiTro r ON r.vai_tro = q.vai_tro
         WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'NHAT_KY'
       )
       ORDER BY n.id DESC FOR JSON PATH) AS hoat_dong
    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
  ) AS du_lieu;
END;
GO
