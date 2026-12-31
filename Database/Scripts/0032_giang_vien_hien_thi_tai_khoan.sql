CREATE OR ALTER PROCEDURE dbo.GiangVien_select_all @search_key NVARCHAR(100), @hoc_ky VARCHAR(20), @tk INT AS
  DECLARE @hk VARCHAR(20) = ISNULL(@hoc_ky, (SELECT MAX(hoc_ky) FROM dbo.LopHocPhan WHERE is_deleted = 0));
  SELECT TOP (200)
    ISNULL(g.id, 0) AS id,
    t.id AS tai_khoan_id,
    g.ma_gv,
    t.ho_ten,
    b.ten AS ten_bo_mon,
    g.hoc_vi,
    COALESCE(g.trang_thai, 'CHUA_HO_SO') AS trang_thai,
    @hk AS hoc_ky,
    d.so_lop,
    d.tong_tin_chi
  FROM dbo.TaiKhoan t
  JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'GIANG_VIEN'
  LEFT JOIN dbo.GiangVien g ON g.tai_khoan_id = t.id
  LEFT JOIN dbo.BoMon b ON b.id = t.bo_mon_id
  CROSS APPLY (
    SELECT COUNT(*) AS so_lop, ISNULL(SUM(h.so_tin_chi), 0) AS tong_tin_chi
    FROM dbo.LopHocPhan l
    JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id
    WHERE l.giang_vien_id = t.id AND l.hoc_ky = @hk AND l.is_deleted = 0
  ) d
  WHERE (
      t.bo_mon_id IN (SELECT id FROM dbo.fn_bo_mon_duoc(@tk))
      OR (t.bo_mon_id IS NULL AND EXISTS (
        SELECT 1 FROM dbo.TaiKhoan_VaiTro q
        WHERE q.tai_khoan_id = @tk AND q.vai_tro IN ('QUAN_TRI', 'PHONG_DAO_TAO')
      ))
    )
    AND (@search_key = N'' OR CHARINDEX(@search_key, ISNULL(g.ma_gv, N'')) > 0 OR CHARINDEX(@search_key, t.ho_ten) > 0)
  ORDER BY CASE WHEN g.id IS NULL THEN 0 ELSE 1 END, g.ma_gv, t.ho_ten;
GO
