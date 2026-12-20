CREATE TABLE dbo.sys_vai_tro (
  ma VARCHAR(30) NOT NULL PRIMARY KEY,
  ten NVARCHAR(100) NOT NULL,
  nhom VARCHAR(20) NOT NULL CHECK (nhom IN ('QUAN_LY','NGHIEP_VU','HO_TRO')),
  la_he_thong_ngoai BIT NOT NULL DEFAULT 0
);
INSERT dbo.sys_vai_tro (ma, ten, nhom, la_he_thong_ngoai) VALUES
('QUAN_TRI',N'Quản trị viên','QUAN_LY',0),
('PHONG_DAO_TAO',N'Phòng đào tạo','QUAN_LY',0),
('KHOA_BO_MON',N'Khoa/Bộ môn','QUAN_LY',0),
('SINH_VIEN',N'Sinh viên','NGHIEP_VU',0),
('GIANG_VIEN',N'Giảng viên','NGHIEP_VU',0),
('CO_VAN_HOC_TAP',N'Cố vấn học tập','NGHIEP_VU',0),
('PHONG_TAI_CHINH',N'Phòng tài chính','HO_TRO',0),
('KHAO_THI',N'Khảo thí','HO_TRO',0),
('CONG_THANH_TOAN',N'Cổng thanh toán','HO_TRO',1),
('EMAIL_SMS',N'Email/SMS','HO_TRO',1);
