-- Hai loại điều kiện: DAT (phải đạt học phần trước) và HOC_TRUOC (chỉ cần đã học ở học kỳ trước, không cần đạt)
ALTER TABLE dbo.HocPhanTienQuyet ADD loai VARCHAR(10) NOT NULL CONSTRAINT DF_TienQuyet_loai DEFAULT 'DAT' CONSTRAINT CK_TienQuyet_loai CHECK (loai IN ('DAT','HOC_TRUOC'));
GO
CREATE OR ALTER PROCEDURE dbo.DangKy_insert @sv INT, @lop INT AS
  SET XACT_ABORT ON;
  BEGIN TRAN;
  EXEC sp_getapplock @Resource = 'LichHoc', @LockMode = 'Shared', @LockOwner = 'Transaction', @LockTimeout = 10000;
  -- khóa dòng sinh viên rồi dòng lớp: hai yêu cầu cùng lúc không vượt được tín chỉ hay sĩ số
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WITH (UPDLOCK) JOIN dbo.TaiKhoan_VaiTro r ON r.tai_khoan_id = t.id AND r.vai_tro = 'SINH_VIEN' WHERE t.id = @sv)
  BEGIN ROLLBACK; RETURN -5; END
  DECLARE @hk VARCHAR(20), @hp INT, @si_so INT, @tc INT, @max INT;
  SELECT @hk = l.hoc_ky, @hp = l.hoc_phan_id, @si_so = l.si_so_toi_da, @tc = h.so_tin_chi
  FROM dbo.LopHocPhan l WITH (UPDLOCK) JOIN dbo.HocPhan h ON h.id = l.hoc_phan_id WHERE l.id = @lop AND l.is_deleted = 0;
  SELECT @max = tin_chi_toi_da FROM dbo.DotDangKy WHERE hoc_ky = @hk AND is_deleted = 0 AND GETDATE() BETWEEN tu_ngay AND den_ngay;
  IF @max IS NULL BEGIN ROLLBACK; RETURN -1; END
  -- nợ học phí học kỳ trước thì không đăng ký được kỳ sau (sổ tay, Q20); miễn trừ còn hạn thì bỏ qua
  IF (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'cong_no_chan_dang_ky') = 1
     AND EXISTS (SELECT 1 FROM dbo.v_hoc_phi WHERE sinh_vien_id = @sv AND con_no > 0 AND hoc_ky < @hk)
     AND NOT EXISTS (SELECT 1 FROM dbo.MienTruCongNo WHERE sinh_vien_id = @sv AND is_deleted = 0 AND den_ngay >= CAST(GETDATE() AS DATE)) BEGIN ROLLBACK; RETURN -7; END
  -- chưa đạt học phần tiên quyết (điểm đã công bố, từ D trở lên) thì chưa cho đăng ký
  IF (SELECT gia_tri FROM dbo.sys_cau_hinh_hoc_vu WHERE ma = 'ctdt_chan_tien_quyet') = 1 AND EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet tq WHERE tq.hoc_phan_id = @hp AND (
      (tq.loai = 'DAT' AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = tq.tien_quyet_id AND r.he4 >= 1))
      OR (tq.loai = 'HOC_TRUOC' AND NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
          WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = tq.tien_quyet_id AND l.hoc_ky < @hk)))) BEGIN ROLLBACK; RETURN -8; END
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
CREATE OR ALTER PROCEDURE dbo.CTDT_select @nganh INT, @khoa_hoc INT, @tk INT AS
  SELECT c.hoc_phan_id, hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, c.nhom_id, nh.ten AS nhom, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(CONCAT(p.ma, CASE WHEN t.loai = 'HOC_TRUOC' THEN N' (học trước)' END), N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id LEFT JOIN dbo.NhomTuChon nh ON nh.id = c.nhom_id
  WHERE c.nganh_id = @nganh AND c.khoa_hoc = @khoa_hoc AND n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
CREATE OR ALTER PROCEDURE dbo.CTDT_tien_do @ma_sv NVARCHAR(20), @tk INT AS
  DECLARE @sv INT, @nganh INT, @khoa INT;
  SELECT @sv = sv.tai_khoan_id, @nganh = l.nganh_id, @khoa = l.khoa_hoc FROM dbo.SinhVien sv JOIN dbo.LopHanhChinh l ON l.id = sv.lop_hanh_chinh_id JOIN dbo.Nganh n ON n.id = l.nganh_id
  WHERE (@ma_sv IS NULL AND sv.tai_khoan_id = @tk)
     OR (@ma_sv IS NOT NULL AND sv.ma_sv = @ma_sv AND (n.khoa_id IN (SELECT id FROM dbo.fn_khoa_duoc(@tk)) OR l.co_van_id = @tk));
  SELECT @khoa = khoa FROM dbo.fn_khoa_ctdt(@nganh, @khoa);
  SELECT nh.ten AS nhom, nh.so_mon_toi_thieu, nh.tin_chi_toi_thieu AS tin_chi_nhom, hp.ma, hp.ten, hp.so_tin_chi, c.loai, c.hoc_ky_goi_y, n.ten AS ten_nganh, n.tin_chi_toi_thieu, n.tin_chi_tu_chon_toi_thieu,
    (SELECT STRING_AGG(CONCAT(p.ma, CASE WHEN t.loai = 'HOC_TRUOC' THEN N' (học trước)' END), N', ') FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan p ON p.id = t.tien_quyet_id WHERE t.hoc_phan_id = c.hoc_phan_id) AS tien_quyet,
    best.tong_ket, best.chu,
    CASE WHEN best.he4 >= 1 THEN 'DA_DAT' WHEN best.he4 IS NOT NULL THEN 'KHONG_DAT' WHEN dk.hoc_phan_id IS NOT NULL THEN 'DANG_HOC' ELSE 'CHUA_HOC' END AS trang_thai,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet t WHERE t.hoc_phan_id = c.hoc_phan_id
      AND ((t.loai = 'DAT' AND NOT EXISTS (SELECT 1 FROM dbo.v_ket_qua_hoc_phan r WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = t.tien_quyet_id AND r.he4 >= 1))
        OR (t.loai = 'HOC_TRUOC' AND NOT EXISTS (SELECT 1 FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = t.tien_quyet_id)))) THEN 0 ELSE 1 END AS BIT) AS du_tien_quyet
  FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan hp ON hp.id = c.hoc_phan_id JOIN dbo.Nganh n ON n.id = c.nganh_id LEFT JOIN dbo.NhomTuChon nh ON nh.id = c.nhom_id
  OUTER APPLY (SELECT TOP (1) r.tong_ket, r.he4, q.chu FROM dbo.v_ket_qua_hoc_phan r
               OUTER APPLY (SELECT TOP (1) chu FROM dbo.sys_quy_doi_diem WHERE r.tong_ket >= tu ORDER BY tu DESC) q
               WHERE r.sinh_vien_id = @sv AND r.hoc_phan_id = c.hoc_phan_id ORDER BY r.he4 DESC, r.hoc_ky DESC) best
  OUTER APPLY (SELECT TOP (1) l.hoc_phan_id FROM dbo.DangKyHocPhan k JOIN dbo.LopHocPhan l ON l.id = k.lop_id
               WHERE k.sinh_vien_id = @sv AND k.huy_time IS NULL AND l.hoc_phan_id = c.hoc_phan_id AND l.trang_thai_diem <> 'DA_DUYET') dk
  WHERE c.nganh_id = @nganh AND c.khoa_hoc = @khoa ORDER BY c.hoc_ky_goi_y, c.loai, hp.ma;
GO
CREATE OR ALTER PROCEDURE dbo.TienQuyet_select_all AS
  SELECT t.hoc_phan_id, a.ma AS ma, a.ten AS ten, t.tien_quyet_id, b.ma AS ma_tien_quyet, b.ten AS ten_tien_quyet, t.loai
  FROM dbo.HocPhanTienQuyet t JOIN dbo.HocPhan a ON a.id = t.hoc_phan_id JOIN dbo.HocPhan b ON b.id = t.tien_quyet_id ORDER BY a.ma, b.ma;
GO
CREATE OR ALTER PROCEDURE dbo.TienQuyet_luu @hoc_phan INT, @tien_quyet INT, @tk INT, @loai VARCHAR(10) = 'DAT' AS
  SET XACT_ABORT ON;
  IF @loai NOT IN ('DAT','HOC_TRUOC') RETURN -2;
  IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan_VaiTro WHERE tai_khoan_id = @tk AND vai_tro IN ('QUAN_TRI','PHONG_DAO_TAO')) OR @hoc_phan = @tien_quyet
     OR (SELECT COUNT(*) FROM dbo.HocPhan WHERE id IN (@hoc_phan, @tien_quyet) AND is_deleted = 0) <> 2 RETURN -2;
  BEGIN TRAN;
  IF EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id = @hoc_phan AND tien_quyet_id = @tien_quyet)
  BEGIN UPDATE dbo.HocPhanTienQuyet SET loai = @loai WHERE hoc_phan_id = @hoc_phan AND tien_quyet_id = @tien_quyet; COMMIT; RETURN 1; END
  ;WITH c AS (SELECT tien_quyet_id AS id FROM dbo.HocPhanTienQuyet WHERE hoc_phan_id = @tien_quyet
              UNION ALL SELECT t.tien_quyet_id FROM dbo.HocPhanTienQuyet t JOIN c ON t.hoc_phan_id = c.id)
  SELECT id INTO #vong FROM c WHERE id = @hoc_phan OPTION (MAXRECURSION 50);
  IF EXISTS (SELECT 1 FROM #vong) BEGIN ROLLBACK; RETURN -3; END
  INSERT dbo.HocPhanTienQuyet (hoc_phan_id, tien_quyet_id, loai) VALUES (@hoc_phan, @tien_quyet, @loai);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@tk, 'LUU_TIEN_QUYET', @hoc_phan, CAST(@tien_quyet AS NVARCHAR(10)));
  COMMIT;
  RETURN 1;
