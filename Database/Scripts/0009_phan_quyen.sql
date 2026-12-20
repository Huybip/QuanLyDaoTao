CREATE TABLE dbo.sys_chuc_nang (ma VARCHAR(30) PRIMARY KEY, ten NVARCHAR(100) NOT NULL, thu_tu INT NOT NULL,
  chi_quan_tri BIT NOT NULL DEFAULT 0, bat_buoc BIT NOT NULL DEFAULT 0);
CREATE TABLE dbo.sys_quyen (vai_tro VARCHAR(30) NOT NULL REFERENCES dbo.sys_vai_tro(ma),
  chuc_nang VARCHAR(30) NOT NULL REFERENCES dbo.sys_chuc_nang(ma), PRIMARY KEY (vai_tro, chuc_nang));
-- chi_quan_tri: không cấp cho vai trò khác (tránh tự nâng quyền); bat_buoc: quản trị luôn giữ
INSERT dbo.sys_chuc_nang VALUES
('TONG_QUAN',N'Tổng quan',1,0,0),('NGUOI_DUNG',N'Quản lý người dùng',2,1,1),('DAO_TAO',N'Quản lý đào tạo',3,0,0),
('SINH_VIEN',N'Quản lý sinh viên',4,0,0),('GIANG_VIEN',N'Quản lý giảng viên',5,0,0),('HOC_PHAN',N'Quản lý học phần',6,0,0),
('THOI_KHOA_BIEU',N'Thời khóa biểu',7,0,0),('KET_QUA',N'Kết quả học tập',8,0,0),('TAI_CHINH',N'Tài chính - Học phí',9,0,0),
('KHAO_THI',N'Khảo thí',10,0,0),('BAO_CAO',N'Báo cáo & Thống kê',11,0,0),('CAU_HINH',N'Cấu hình hệ thống',12,1,0),
('DON_VI',N'Khoa & Bộ môn',13,0,1),('DON_VI_SUA',N'Thêm, gán Khoa/Bộ môn',14,1,1),
('NHAT_KY',N'Nhật ký hệ thống',15,1,0),('PHAN_QUYEN',N'Phân quyền',16,1,1);
INSERT dbo.sys_quyen SELECT 'QUAN_TRI', ma FROM dbo.sys_chuc_nang;
INSERT dbo.sys_quyen (vai_tro, chuc_nang)
SELECT v.vai_tro, s.value FROM (VALUES
('PHONG_DAO_TAO','TONG_QUAN,DAO_TAO,SINH_VIEN,HOC_PHAN,THOI_KHOA_BIEU,KET_QUA,BAO_CAO,DON_VI'),
('KHOA','DAO_TAO,SINH_VIEN,GIANG_VIEN,HOC_PHAN,KET_QUA,BAO_CAO,DON_VI'),
('BO_MON','GIANG_VIEN,HOC_PHAN,KET_QUA,BAO_CAO,DON_VI'),
('SINH_VIEN','DAO_TAO,THOI_KHOA_BIEU,KET_QUA,TAI_CHINH'),
('GIANG_VIEN','THOI_KHOA_BIEU,KET_QUA,DON_VI'),
('CO_VAN_HOC_TAP','SINH_VIEN,KET_QUA,BAO_CAO'),
('PHONG_TAI_CHINH','TAI_CHINH,BAO_CAO'),
('KHAO_THI','KHAO_THI,KET_QUA,BAO_CAO')) v(vai_tro, ds) CROSS APPLY STRING_SPLIT(v.ds, ',') s;
GO
CREATE OR ALTER PROCEDURE dbo.Quyen_cua_toi @tai_khoan_id INT AS
  SELECT c.ma, c.ten, c.chi_quan_tri, c.bat_buoc FROM dbo.sys_chuc_nang c
  WHERE EXISTS (SELECT 1 FROM dbo.sys_quyen q JOIN dbo.TaiKhoan_VaiTro t ON t.vai_tro = q.vai_tro
                WHERE q.chuc_nang = c.ma AND t.tai_khoan_id = @tai_khoan_id)
  ORDER BY c.thu_tu;
GO
CREATE OR ALTER PROCEDURE dbo.sys_chuc_nang_select_all AS SELECT ma, ten, chi_quan_tri, bat_buoc FROM dbo.sys_chuc_nang ORDER BY thu_tu;
GO
CREATE OR ALTER PROCEDURE dbo.sys_quyen_select_all AS SELECT vai_tro, chuc_nang FROM dbo.sys_quyen;
GO
CREATE OR ALTER PROCEDURE dbo.sys_quyen_luu @vai_tro VARCHAR(30), @ds VARCHAR(2000), @nguoi INT AS
  SET XACT_ABORT ON;
  IF NOT EXISTS (SELECT 1 FROM dbo.sys_vai_tro WHERE ma = @vai_tro AND la_he_thong_ngoai = 0) RETURN -1;
  BEGIN TRAN;
  DELETE dbo.sys_quyen WHERE vai_tro = @vai_tro;
  INSERT dbo.sys_quyen SELECT @vai_tro, c.ma FROM dbo.sys_chuc_nang c
  WHERE (c.ma IN (SELECT value FROM STRING_SPLIT(@ds, ',')) AND (@vai_tro = 'QUAN_TRI' OR c.chi_quan_tri = 0))
     OR (@vai_tro = 'QUAN_TRI' AND c.bat_buoc = 1);
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'PHAN_QUYEN', 0, LEFT(CONCAT(@vai_tro, N': ', @ds), 1000));
  COMMIT;
  RETURN 1;
GO
CREATE OR ALTER PROCEDURE dbo.sys_vai_tro_insert @ma VARCHAR(30), @ten NVARCHAR(100), @nguoi INT AS
  IF EXISTS (SELECT 1 FROM dbo.sys_vai_tro WHERE ma = @ma) RETURN -1;
  INSERT dbo.sys_vai_tro (ma, ten, nhom) VALUES (@ma, @ten, 'NGHIEP_VU');
  INSERT dbo.sys_nhat_ky (nguoi_thuc_hien, hanh_dong, doi_tuong_id, noi_dung) VALUES (@nguoi, 'TAO_VAI_TRO', 0, @ma);
  RETURN 1;
