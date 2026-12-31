CREATE OR ALTER PROCEDURE dbo.BaoCao_tong_hop @hoc_ky VARCHAR(20), @tk INT AS
  SET NOCOUNT ON;
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, ISNULL(
    (SELECT MAX(hoc_ky) FROM dbo.v_ket_qua_hoc_phan),
    (SELECT MAX(hoc_ky) FROM dbo.DotDangKy WHERE is_deleted = 0)
  ));
  DECLARE @co_tong_quan BIT = CASE WHEN EXISTS (
    SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.sys_quyen q ON q.vai_tro = r.vai_tro
    WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'TONG_QUAN'
  ) THEN 1 ELSE 0 END;
  DECLARE @co_giang_vien BIT = CASE WHEN EXISTS (
    SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.sys_quyen q ON q.vai_tro = r.vai_tro
    WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'GIANG_VIEN'
  ) THEN 1 ELSE 0 END;
  DECLARE @co_tai_chinh BIT = CASE WHEN EXISTS (
    SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.sys_quyen q ON q.vai_tro = r.vai_tro
    WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'TAI_CHINH_SUA'
  ) THEN 1 ELSE 0 END;
  DECLARE @co_khao_thi BIT = CASE WHEN EXISTS (
    SELECT 1 FROM dbo.TaiKhoan_VaiTro r JOIN dbo.sys_quyen q ON q.vai_tro = r.vai_tro
    WHERE r.tai_khoan_id = @tk AND q.chuc_nang = 'KHAO_THI'
  ) THEN 1 ELSE 0 END;
  DECLARE @co_hoc_vu BIT = CASE WHEN @co_tong_quan = 1
    OR EXISTS (SELECT 1 FROM dbo.fn_khoa_duoc(@tk))
    OR EXISTS (SELECT 1 FROM dbo.fn_bo_mon_duoc(@tk))
    OR EXISTS (SELECT 1 FROM dbo.LopHanhChinh WHERE co_van_id = @tk)
    THEN 1 ELSE 0 END;
  DECLARE @hoc_vu NVARCHAR(MAX) = NULL, @giang_vien NVARCHAR(MAX) = NULL, @tai_chinh NVARCHAR(MAX) = NULL, @khao_thi NVARCHAR(MAX) = NULL;

  IF @co_hoc_vu = 1
  BEGIN
    SELECT sv.tai_khoan_id AS sinh_vien_id, sv.ma_sv, t.ho_ten, l.ma AS ma_lop, n.ten AS ten_nganh,
      l.khoa_hoc, sv.trang_thai, n.khoa_id, k.ten AS ten_khoa
    INTO #sv
    FROM dbo.SinhVien sv
    JOIN dbo.TaiKhoan t ON t.id = sv.tai_khoan_id
    JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id
    JOIN dbo.Nganh n ON n.id = l.nganh_id
    JOIN dbo.Khoa k ON k.id = n.khoa_id
    WHERE n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk))
      OR l.co_van_id = @tk
      OR EXISTS (
        SELECT 1 FROM dbo.DangKyHocPhan d
        JOIN dbo.LopHocPhan lh ON lh.id = d.lop_id AND lh.hoc_ky = @hk AND lh.is_deleted = 0
        JOIN dbo.HocPhan hp ON hp.id = lh.hoc_phan_id
        WHERE d.sinh_vien_id = sv.tai_khoan_id AND d.huy_time IS NULL
          AND hp.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
      );

    SELECT @hoc_vu = (
      SELECT @hk AS hoc_ky,
        (SELECT COUNT(*) FROM #sv) AS tong_sv,
        (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'DANG_HOC') AS dang_hoc,
        (SELECT COUNT(*) FROM #sv WHERE trang_thai = 'TOT_NGHIEP') AS da_tot_nghiep,
        (SELECT COUNT(DISTINCT d.sinh_vien_id) FROM dbo.DangKyHocPhan d JOIN dbo.LopHocPhan l ON l.id = d.lop_id
          WHERE l.hoc_ky = @hk AND d.huy_time IS NULL AND d.sinh_vien_id IN (SELECT sinh_vien_id FROM #sv)) AS so_sv_dang_ky,
        (SELECT COUNT(*) FROM dbo.fn_hoc_vu_nhom(@hk) f
          WHERE f.sinh_vien_id IN (SELECT sinh_vien_id FROM #sv) AND f.tc_dk > 0 AND f.canh_bao = 1) AS canh_bao_hoc_vu,
        (SELECT COUNT(*) FROM dbo.v_ket_qua_hoc_phan r
          WHERE r.hoc_ky = @hk AND r.sinh_vien_id IN (SELECT sinh_vien_id FROM #sv) AND r.he4 >= 1) AS luot_dat,
        (SELECT COUNT(*) FROM dbo.v_ket_qua_hoc_phan r
          WHERE r.hoc_ky = @hk AND r.sinh_vien_id IN (SELECT sinh_vien_id FROM #sv) AND r.he4 < 1) AS luot_truot,
        (SELECT CAST(100.0 * SUM(CASE WHEN r.he4 >= 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,1))
          FROM dbo.v_ket_qua_hoc_phan r WHERE r.hoc_ky = @hk AND r.sinh_vien_id IN (SELECT sinh_vien_id FROM #sv)) AS ty_le_dat,
        JSON_QUERY((SELECT khoa_hoc, COUNT(*) AS tong_sv,
          SUM(CASE WHEN trang_thai = 'DANG_HOC' THEN 1 ELSE 0 END) AS dang_hoc,
          SUM(CASE WHEN trang_thai = 'TOT_NGHIEP' THEN 1 ELSE 0 END) AS da_tot_nghiep
          FROM #sv GROUP BY khoa_hoc ORDER BY khoa_hoc FOR JSON PATH)) AS theo_khoa_hoc,
        JSON_QUERY((SELECT khoa_id, ten_khoa, COUNT(*) AS tong_sv,
          SUM(CASE WHEN trang_thai = 'DANG_HOC' THEN 1 ELSE 0 END) AS dang_hoc,
          SUM(CASE WHEN trang_thai = 'TOT_NGHIEP' THEN 1 ELSE 0 END) AS da_tot_nghiep
          FROM #sv GROUP BY khoa_id, ten_khoa ORDER BY ten_khoa FOR JSON PATH)) AS theo_khoa
      FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    );
  END

  IF @co_giang_vien = 1 OR @co_tong_quan = 1
  BEGIN
    SELECT @giang_vien = (
      SELECT @hk AS hoc_ky,
        (SELECT COUNT(DISTINCT g.tai_khoan_id)
          FROM dbo.GiangVien g JOIN dbo.TaiKhoan t ON t.id = g.tai_khoan_id
          WHERE t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))) AS tong_giang_vien,
        (SELECT COUNT(DISTINCT l.id) FROM dbo.LopHocPhan l JOIN dbo.HocPhan hp ON hp.id = l.hoc_phan_id
          WHERE l.hoc_ky = @hk AND l.is_deleted = 0 AND l.giang_vien_id IS NOT NULL
            AND hp.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))) AS tong_lop,
        (SELECT ISNULL(SUM(hp.so_tin_chi), 0) FROM dbo.LopHocPhan l JOIN dbo.HocPhan hp ON hp.id = l.hoc_phan_id
          WHERE l.hoc_ky = @hk AND l.is_deleted = 0 AND l.giang_vien_id IS NOT NULL
            AND hp.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))) AS tong_tin_chi,
        JSON_QUERY((SELECT g.ma_gv, t.ho_ten, b.ten AS ten_bo_mon, g.hoc_vi, g.trang_thai,
          COUNT(DISTINCT l.id) AS so_lop,
          ISNULL(SUM(hp.so_tin_chi), 0) AS tong_tin_chi
          FROM dbo.GiangVien g
          JOIN dbo.TaiKhoan t ON t.id = g.tai_khoan_id
          JOIN dbo.BoMon b ON b.id = t.bo_mon_id
          LEFT JOIN dbo.LopHocPhan l ON l.giang_vien_id = g.tai_khoan_id AND l.hoc_ky = @hk AND l.is_deleted = 0
          LEFT JOIN dbo.HocPhan hp ON hp.id = l.hoc_phan_id
          WHERE t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
          GROUP BY g.ma_gv, t.ho_ten, b.ten, g.hoc_vi, g.trang_thai
          ORDER BY t.ho_ten FOR JSON PATH)) AS danh_sach
      FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    );
  END

  IF @co_tai_chinh = 1
  BEGIN
    SELECT @tai_chinh = (
      SELECT @hk AS hoc_ky,
        COUNT(*) AS so_phieu,
        ISNULL(SUM(v.phai_dong), 0) AS phai_dong,
        ISNULL(SUM(v.da_dong), 0) AS da_dong,
        ISNULL(SUM(v.con_no), 0) AS con_no,
        ISNULL(SUM(CASE WHEN v.trang_thai = 'DA_DONG' THEN 1 ELSE 0 END), 0) AS da_thanh_toan,
        ISNULL(SUM(CASE WHEN v.trang_thai = 'QUA_HAN' THEN 1 ELSE 0 END), 0) AS qua_han,
        ISNULL(SUM(CASE WHEN v.trang_thai = 'DONG_MOT_PHAN' THEN 1 ELSE 0 END), 0) AS dong_mot_phan,
        ISNULL(SUM(CASE WHEN v.trang_thai = 'CHUA_DONG' THEN 1 ELSE 0 END), 0) AS chua_dong
      FROM dbo.v_hoc_phi v WHERE v.hoc_ky = @hk
      FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
    );
  END

  IF @co_khao_thi = 1
  BEGIN
    SELECT t.id, t.ngay_thi, t.trang_thai, l.id AS lop_id
    INTO #lich_thi
    FROM dbo.LichThi t
    JOIN dbo.LopHocPhan l ON l.id = t.lop_id
    JOIN dbo.HocPhan hp ON hp.id = l.hoc_phan_id
    WHERE t.is_deleted = 0 AND l.is_deleted = 0 AND l.hoc_ky = @hk
      AND (
        EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI'))
        OR hp.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
      );

    SELECT @khao_thi = (
      SELECT @hk AS hoc_ky,
        (SELECT COUNT(*) FROM #lich_thi) AS tong_lich,
        (SELECT COUNT(*) FROM #lich_thi WHERE trang_thai = 'CONG_BO') AS da_cong_bo,
        (SELECT COUNT(*) FROM #lich_thi WHERE trang_thai = 'NHAP') AS ban_nhap,
        (SELECT COUNT(*) FROM dbo.LopHocPhan l JOIN dbo.HocPhan hp ON hp.id = l.hoc_phan_id
          WHERE l.hoc_ky = @hk AND l.is_deleted = 0
            AND EXISTS (SELECT 1 FROM dbo.DangKyHocPhan d WHERE d.lop_id = l.id AND d.huy_time IS NULL)
            AND (
              EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO','KHAO_THI'))
              OR hp.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
            )
            AND NOT EXISTS (SELECT 1 FROM #lich_thi t WHERE t.lop_id = l.id)
        ) AS lop_chua_co_lich,
        (SELECT COUNT(*) FROM dbo.DangKyHocPhan d JOIN #lich_thi t ON t.lop_id = d.lop_id WHERE d.huy_time IS NULL) AS tong_thi_sinh,
        (SELECT COUNT(*) FROM dbo.ThiSinh ts JOIN dbo.PhongThi p ON p.id = ts.phong_thi_id JOIN #lich_thi t ON t.id = p.lich_thi_id) AS da_xep_cho,
        JSON_QUERY((SELECT x.ngay_thi, COUNT(*) AS so_lich, SUM(x.so_thi_sinh) AS so_thi_sinh
          FROM (
            SELECT t.id, t.ngay_thi, t.lop_id, COUNT(d.id) AS so_thi_sinh
            FROM #lich_thi t
            LEFT JOIN dbo.DangKyHocPhan d ON d.lop_id = t.lop_id AND d.huy_time IS NULL
            GROUP BY t.id, t.ngay_thi, t.lop_id
          ) x
          GROUP BY x.ngay_thi ORDER BY x.ngay_thi FOR JSON PATH)) AS theo_ngay
      FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    );
  END

  SELECT (
    SELECT @hk AS hoc_ky,
      JSON_QUERY((SELECT hoc_ky FROM (
        SELECT hoc_ky FROM dbo.DotDangKy WHERE is_deleted = 0
        UNION
        SELECT hoc_ky FROM dbo.v_ket_qua_hoc_phan
      ) h ORDER BY hoc_ky DESC FOR JSON PATH)) AS danh_sach_hoc_ky,
      JSON_QUERY(@hoc_vu) AS hoc_vu,
      JSON_QUERY(@giang_vien) AS giang_vien,
      JSON_QUERY(@tai_chinh) AS tai_chinh,
      JSON_QUERY(@khao_thi) AS khao_thi
    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
  ) AS du_lieu;
GO
