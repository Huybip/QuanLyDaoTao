# Đối chiếu 34 bảng tái sử dụng với schema nguồn

Nguồn: `reuse_schema_script.sql` (31 bảng), `additional_script.sql` (3 bảng), `dmHanhVi_script.sql` (1 bảng), generate
từ DB đào tạo gốc, mã hóa UTF-16 LE. Bản UTF-8 cùng nội dung: `*.utf8.sql`. Danh sách 34 bảng theo Q29 (đã chốt
2026-10-06). `STU_TrangThaiHoc` có trong file nguồn nhưng **không** thuộc 34 bảng, không đưa vào migration.

Kết quả: **34/34 bảng có schema nguồn**. Tổng trong nguồn (34 bảng): 478 default, 44 index, 3 FK, 1 trigger,
4 extended property; không có CHECK constraint, không có `USE`, mọi đối tượng thuộc schema `dbo`, mọi cột chuỗi
`COLLATE SQL_Latin1_General_CP1_CI_AS`. 17 bảng đã có đủ 5 cột audit, 17 bảng chưa có cột audit nào (85 cột cần thêm).

Cột "Cột audit": số cột trong 5 cột chuẩn (Q32) đã có sẵn trong bảng gốc. "Cột xóa mềm gốc": cột xóa mềm riêng của
bảng gốc ngoài `is_deleted`. Bảng có `is_deleted` từ nguồn thì `is_deleted` đó là cột gốc.

| Bảng | File nguồn | Số cột | PK | IDENTITY | Cột audit | FK | Trigger | Cột xóa mềm gốc |
|---|---|---|---|---|---|---|---|---|
| dmKhoa | reuse_schema_script | 16 | ID_khoa | ID_khoa | 5/5 có; 5 khác chuẩn | – (được tham chiếu từ STU_Lop.[ID_khoa]) | – | – |
| dmNganh | reuse_schema_script | 15 | ID_nganh | ID_nganh | 5/5 có; 5 khác chuẩn | – | – | – |
| dmChuyenNganh | reuse_schema_script | 25 | ID_chuyen_nganh | ID_chuyen_nganh | 5/5 có; 5 khác chuẩn | – | – | – |
| dmHe | reuse_schema_script | 27 | ID_he | ID_he | 5/5 có; 5 khác chuẩn | – (được tham chiếu từ STU_Lop.[ID_he]) | – | – |
| dmTrangThaiHoc | reuse_schema_script | 2 | ID_tt | ID_tt | 0/5 | – | – | – |
| STU_Lop | reuse_schema_script | 35 | ID_lop | ID_lop | 0/5 | FK_STU_Lop_dmHe, FK_STU_Lop_dmKhoa | – | – |
| STU_HoSoSinhVien | reuse_schema_script | 346 | ID_sv | – | 0/5 | – | trg_STU_HoSoSinhVien_Check_Ma_sv | IsDeleted |
| STU_DanhSach | reuse_schema_script | 30 | ID_dssv, ID_lop, ID_sv | ID_dssv | 0/5 | – | – | IsDeleted |
| stu_trangthaihocky | reuse_schema_script | 20 | id | id | 5/5 có; 3 khác chuẩn | – | – | – |
| SYS_NguoiDung | reuse_schema_script | 16 | UserID | UserID | 0/5 | – | – | – |
| MARK_TongHopKy | reuse_schema_script | 34 | ID_sv, Hoc_ky, Nam_hoc, Ky_phu | ID | 0/5 | – | – | – |
| MARK_TongHopToanKhoa | reuse_schema_script | 30 | ID | ID | 0/5 | – | – | – |
| dmXepLoaiHocTap | reuse_schema_script | 11 | ID_xep_loai | ID_xep_loai | 5/5 có | – | – | – |
| dmXeploaiRenLuyen | reuse_schema_script | 7 | ID_xep_loai | ID_xep_loai | 0/5 | – | – | – |
| dmMonHoc | reuse_schema_script | 69 | ID_mon | ID_mon | 5/5 có; 3 khác chuẩn | – (được tham chiếu từ PLAN_ChuongTrinhDaoTaoChiTiet.[ID_mon]) | – | – |
| PLAN_ChuongTrinhDaoTao | reuse_schema_script | 23 | ID_dt | ID_dt | 5/5 có; 2 khác chuẩn | – | – | – |
| PLAN_ChuongTrinhDaoTaoChiTiet | reuse_schema_script | 85 | **không có PK** | ID_dt_mon | 5/5 có; 2 khác chuẩn | FK_PLAN_ChuongTrinhDaoTaoChiTiet_dmMonHoc | – | – |
| PLAN_ChuongTrinhDaoTaoNhomTuChon | reuse_schema_script | 15 | id | id | 5/5 có; 5 khác chuẩn | – | – | – |
| PLAN_ChuongTrinhDaoTaoRangBuoc | reuse_schema_script | 11 | ID_rb | ID_rb | 5/5 có; 2 khác chuẩn | – | – | – |
| MARK_TongHopDiem_MonHoc_TheoSinhVien | reuse_schema_script | 26 | **không có PK** | ID | 0/5 | – | – | – |
| PLAN_MonTinChi_TC | reuse_schema_script | 30 | ID_mon_tc | ID_mon_tc | 5/5 có; 2 khác chuẩn | – | – | – |
| PLAN_LopTinChi_TC | reuse_schema_script | 85 | ID_lop_tc | ID_lop_tc | 5/5 có; 2 khác chuẩn | – | – | – |
| STU_DanhSachLopTinChi | reuse_schema_script | 61 | ID | ID | 5/5 có; 4 khác chuẩn | – | – | – |
| PLAN_QuyDinhSoTinChi_TC | reuse_schema_script | 60 | ID_quy_dinh_dang_ky | ID_quy_dinh_dang_ky | 5/5 có; 5 khác chuẩn | – | – | – |
| STU_KhenThuongSinhVien | reuse_schema_script | 2 | ID_khen_thuong, ID_sv | – | 0/5 | – | – | – |
| STU_KyLuatSinhVien | reuse_schema_script | 6 | ID_ky_luat, ID_sv | – | 0/5 | – | – | – |
| dmLoaiChungChiSinhVien | reuse_schema_script | 6 | ID_chung_chi | ID_chung_chi | 0/5 | – | – | – |
| MARK_ChuanDauRa_ChungChi | reuse_schema_script | 2 | ID_dt, ID_chung_chi | – | 0/5 | – | – | – |
| MARK_ChungChiSinhVien | reuse_schema_script | 41 | ID_sv, ID_dt, ID_chung_chi, Lan_xet, Nam_hoc | – | 5/5 có | – | – | – |
| PLAN_HocKyDangKy_TC | reuse_schema_script | 29 | Ky_dang_ky | Ky_dang_ky | 5/5 có | – | – | – |
| STU_KhenThuong | additional_script | 11 | ID_khen_thuong | ID_khen_thuong | 0/5 | – | – | – |
| STU_KyLuat | additional_script | 12 | ID_ky_luat | ID_ky_luat | 0/5 | – | – | – |
| STU_XuLy | additional_script | 9 | ID_xu_ly | ID_xu_ly | 0/5 | – | – | – |
| dmHanhVi | dmHanhVi_script | 4 | ID_hanh_vi | ID_hanh_vi | 0/5 | – | – | – |

## Cột audit sẵn có khác định nghĩa chuẩn (giữ nguyên, không sửa)

Chuẩn Q32: `is_deleted BIT NULL DEFAULT(0)`, `created_time DATETIME NULL DEFAULT(GETDATE())`,
`created_user_id NVARCHAR(36) NULL`, `last_modified_times DATETIME NULL DEFAULT(GETDATE())`,
`last_modified_user_id NVARCHAR(36) NULL`. Cột đã có trong bảng gốc giữ nguyên định nghĩa gốc (D4).

| Bảng | Cột audit sẵn có khác chuẩn |
|---|---|
| dmKhoa | is_deleted: NOT NULL; created_time: NOT NULL; created_user_id: nvarchar(50); last_modified_times: NOT NULL; last_modified_user_id: nvarchar(50) |
| dmNganh | is_deleted: NOT NULL; created_time: NOT NULL; created_user_id: nvarchar(50); last_modified_times: NOT NULL; last_modified_user_id: nvarchar(50) |
| dmChuyenNganh | is_deleted: NOT NULL; created_time: NOT NULL; created_user_id: nvarchar(500); last_modified_times: NOT NULL; last_modified_user_id: nvarchar(500) |
| dmHe | is_deleted: NOT NULL; created_time: NOT NULL; created_user_id: nvarchar(50); last_modified_times: NOT NULL; last_modified_user_id: nvarchar(50) |
| stu_trangthaihocky | is_deleted: NOT NULL; created_time: NOT NULL; last_modified_times: NOT NULL |
| dmMonHoc | is_deleted: không DEFAULT; created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| PLAN_ChuongTrinhDaoTao | created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| PLAN_ChuongTrinhDaoTaoChiTiet | created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| PLAN_ChuongTrinhDaoTaoNhomTuChon | is_deleted: không DEFAULT; created_time: không DEFAULT; created_user_id: nvarchar(100); last_modified_times: không DEFAULT; last_modified_user_id: nvarchar(100) |
| PLAN_ChuongTrinhDaoTaoRangBuoc | created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| PLAN_MonTinChi_TC | created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| PLAN_LopTinChi_TC | created_user_id: nvarchar(100); last_modified_user_id: nvarchar(100) |
| STU_DanhSachLopTinChi | created_time: không DEFAULT; created_user_id: nvarchar(100); last_modified_times: không DEFAULT; last_modified_user_id: nvarchar(100) |
| PLAN_QuyDinhSoTinChi_TC | is_deleted: không DEFAULT; created_time: không DEFAULT; created_user_id: nvarchar(100); last_modified_times: không DEFAULT; last_modified_user_id: nvarchar(100) |

`dmXepLoaiHocTap`, `MARK_ChungChiSinhVien`, `PLAN_HocKyDangKy_TC` có đủ 5 cột và khớp chuẩn.

## Lưu ý khác

- Không có PK: `PLAN_ChuongTrinhDaoTaoChiTiet` (IDENTITY `ID_dt_mon`), `MARK_TongHopDiem_MonHoc_TheoSinhVien`
  (IDENTITY `ID`). Giữ nguyên như nguồn.
- `dmKhoa`, `stu_trangthaihocky`: PK không đặt tên (tên do SQL Server sinh).
- Cột `ntext`: `STU_KyLuat.File_dinh_kem`.
- Cột nhạy cảm (không bao giờ chứa giá trị thật, Q40; danh sách đầy đủ: `COT_SU_DUNG.md`): `SYS_NguoiDung.PassWord`, `STU_DanhSach.Mat_khau`,
  `STU_DanhSach.Mat_khau_phu_huynh`, `STU_DanhSach.ConfirmCode`, các cột thông tin cá nhân/gia đình của
  `STU_HoSoSinhVien` (346 cột).
- `SYS_NguoiDung` gốc **không có** cột `Id_cb` (bản nháp thiết kế đã tự thêm).
- Quan hệ giữa các bảng (đã kiểm chứng trên dữ liệu, Q29/Q30) phần lớn **không** có FK trong nguồn; chỉ có 3 FK:
  `FK_STU_Lop_dmHe`, `FK_STU_Lop_dmKhoa`, `FK_PLAN_ChuongTrinhDaoTaoChiTiet_dmMonHoc`.
