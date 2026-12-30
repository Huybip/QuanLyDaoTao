-- Tải các ngưỡng cảnh báo một lần cho cả tập kết quả thay vì tra cứu lại cho từng sinh viên.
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
CROSS JOIN (
  SELECT MAX(CASE WHEN ma = 'gpa_hk_ky_dau' THEN gia_tri END) AS nguong_hk_ky_dau,
         MAX(CASE WHEN ma = 'gpa_hk_ky_sau' THEN gia_tri END) AS nguong_hk_ky_sau,
         MAX(CASE WHEN ma = 'gpa_tl_nam1' THEN gia_tri END) AS nguong_tl_nam1,
         MAX(CASE WHEN ma = 'gpa_tl_nam2' THEN gia_tri END) AS nguong_tl_nam2,
         MAX(CASE WHEN ma = 'gpa_tl_nam3' THEN gia_tri END) AS nguong_tl_nam3,
         MAX(CASE WHEN ma = 'gpa_tl_nam4' THEN gia_tri END) AS nguong_tl_nam4,
         MAX(CASE WHEN ma = 'tc_f_ton_dong_toi_da' THEN gia_tri END) AS nguong_f
  FROM dbo.sys_cau_hinh_hoc_vu
) c;
