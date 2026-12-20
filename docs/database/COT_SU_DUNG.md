# Danh mục cột sử dụng – 34 bảng tái sử dụng

> Ngày lập, cập nhật: 2026-10-06. Đầu vào cho công cụ sinh dữ liệu giả (task sau) và cho SP đọc dữ liệu.

Nguyên tắc (đã chốt 2026-10-06): **schema giữ đủ cột** như DB gốc (`Database/Scripts/0005`), nhưng module, tài liệu và
dữ liệu giả chỉ quan tâm các cột phục vụ 258 chức năng (`docs/DS_CHUC_NANG_CVHT.md`) và các cột bắt buộc khi insert.
Cột không có trong danh mục: dữ liệu giả để NULL/DEFAULT, module không đọc.

Cách đọc:

- **Dùng cho chức năng**: mã `CVHT-NN.MM`; "Khóa"/"Join"/"Lọc xóa mềm" là cột cần cho khóa, liên kết, lọc.
  "**Dùng (hiển thị/chỉ số/lọc – chưa gán mã)**": cột được dùng (dữ liệu giả sẽ điền) cho hiển thị, chỉ số hoặc lọc nhưng
  chưa gán mã chức năng cụ thể (đã chốt 2026-10-06: coi là được dùng); ghi chú trong ngoặc giữ mã đã biết.
- **Bắt buộc khi insert**: "**Có**" = thuộc PK hoặc `NOT NULL` không có DEFAULT (không tính cột IDENTITY).
- **Bí mật** (Q40, chỉ áp cho cột của bảng nguồn tái sử dụng): cột có tên chứa `mat_khau`, `pass`, `password`, `token`,
  `secret`, `confirmcode` (không phân biệt hoa thường) hoặc thuộc danh sách tối thiểu của Q40; trừ
  `STU_DanhSach.IsInitialPassword`, `LastChangePassword` (đã xác nhận không phải cột bí mật, không thuộc danh mục). Không bao giờ chứa giá trị thật; dữ liệu giả để `NULL` (hoặc `''` nếu
  `NOT NULL` không có DEFAULT).
- Cột audit thêm ở `0006` không liệt kê (nhận DEFAULT). Cột audit có sẵn trong bảng gốc chỉ liệt kê khi dùng để lọc.
- Join sang bảng danh mục tái sử dụng dùng `LEFT JOIN`; lọc xóa mềm theo cột gốc (`DB_CONVENTIONS.md` §3.1).

## Thống kê

| Nhóm | Bảng | Cột trong danh mục / tổng cột | Cột bắt buộc khi insert | Cột bí mật |
|---|---|---|---|---|
| Danh mục tổ chức, trạng thái | `dmKhoa` | 4 / 16 | 0 |  |
| Danh mục tổ chức, trạng thái | `dmNganh` | 5 / 15 | 0 |  |
| Danh mục tổ chức, trạng thái | `dmChuyenNganh` | 5 / 25 | 0 |  |
| Danh mục tổ chức, trạng thái | `dmHe` | 4 / 27 | 1 |  |
| Danh mục tổ chức, trạng thái | `dmTrangThaiHoc` | 2 / 2 | 0 |  |
| Sinh viên, lớp, cán bộ | `STU_Lop` | 12 / 35 | 1 |  |
| Sinh viên, lớp, cán bộ | `STU_HoSoSinhVien` | 22 / 346 | 1 | 2 |
| Sinh viên, lớp, cán bộ | `STU_DanhSach` | 12 / 30 | 2 | 3 |
| Sinh viên, lớp, cán bộ | `stu_trangthaihocky` | 9 / 20 | 3 |  |
| Sinh viên, lớp, cán bộ | `SYS_NguoiDung` | 11 / 16 | 7 | 1 |
| Kết quả học tập, CTĐT, đăng ký học phần | `MARK_TongHopKy` | 14 / 34 | 4 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `MARK_TongHopToanKhoa` | 7 / 30 | 1 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `dmXepLoaiHocTap` | 6 / 11 | 3 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `dmXeploaiRenLuyen` | 5 / 7 | 0 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `dmMonHoc` | 5 / 69 | 1 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_ChuongTrinhDaoTao` | 11 / 23 | 0 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_ChuongTrinhDaoTaoChiTiet` | 13 / 85 | 2 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_ChuongTrinhDaoTaoNhomTuChon` | 9 / 15 | 4 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_ChuongTrinhDaoTaoRangBuoc` | 7 / 11 | 3 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `MARK_TongHopDiem_MonHoc_TheoSinhVien` | 15 / 26 | 1 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_HocKyDangKy_TC` | 10 / 29 | 3 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_MonTinChi_TC` | 15 / 30 | 0 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_LopTinChi_TC` | 10 / 85 | 0 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `STU_DanhSachLopTinChi` | 11 / 61 | 2 |  |
| Kết quả học tập, CTĐT, đăng ký học phần | `PLAN_QuyDinhSoTinChi_TC` | 14 / 60 | 1 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `STU_KhenThuong` | 8 / 11 | 3 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `STU_KhenThuongSinhVien` | 2 / 2 | 2 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `STU_KyLuat` | 12 / 12 | 4 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `STU_KyLuatSinhVien` | 6 / 6 | 2 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `STU_XuLy` | 6 / 9 | 2 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `dmHanhVi` | 4 / 4 | 0 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `dmLoaiChungChiSinhVien` | 4 / 6 | 0 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `MARK_ChuanDauRa_ChungChi` | 2 / 2 | 2 |  |
| Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra | `MARK_ChungChiSinhVien` | 8 / 41 | 5 |  |
| **Tổng** | **34 bảng** | **290 / 1201** | 60 | 6 |

Số cột "Dùng – chưa gán mã": 93.

## Danh mục tổ chức, trạng thái

### dmKhoa (4/16 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_khoa` | int NOT NULL | Khóa; join từ STU_Lop.ID_khoa, dmNganh.ID_khoa; phạm vi khoa của vai trò (CVHT_NguoiDungVaiTro.pham_vi_id_khoa, CVHT-24.02) | Tự sinh (IDENTITY) |  |
| `Ten_khoa` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (hiển thị khoa trên hồ sơ/báo cáo) | Không |  |
| `Ma_khoa` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit NOT NULL | Lọc xóa mềm (cột gốc) | Không (có DEFAULT) |  |

### dmNganh (5/15 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_nganh` | int NOT NULL | Khóa; join từ STU_Lop.Id_nganh | Tự sinh (IDENTITY) |  |
| `Ten_nganh` | nvarchar(300) | CVHT-02.05, CVHT-03.03 | Không |  |
| `ID_khoa` | int | Join → dmKhoa | Không |  |
| `Ma_nganh` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit NOT NULL | Lọc xóa mềm (cột gốc) | Không (có DEFAULT) |  |

### dmChuyenNganh (5/25 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_chuyen_nganh` | int NOT NULL | Khóa; join từ STU_Lop.ID_chuyen_nganh | Tự sinh (IDENTITY) |  |
| `Chuyen_nganh` | nvarchar(500) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (hiển thị chuyên ngành, CVHT-03.03) | Không |  |
| `ID_nganh` | int | Join → dmNganh | Không |  |
| `Ma_chuyen_nganh` | nvarchar(500) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit NOT NULL | Lọc xóa mềm (cột gốc) | Không (có DEFAULT) |  |

### dmHe (4/27 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_he` | int NOT NULL | Khóa; join từ STU_Lop.ID_he; phạm vi quy tắc cảnh báo (CVHT_QuyTacCanhBao.id_he, CVHT-07.02–CVHT-07.07); quy định tín chỉ (CVHT-06.04, CVHT-06.05) | Tự sinh (IDENTITY) |  |
| `Ten_he` | nvarchar(200) NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (hiển thị hệ đào tạo) | **Có** |  |
| `Quy_che` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không (có DEFAULT) |  |
| `is_deleted` | bit NOT NULL | Lọc xóa mềm (cột gốc) | Không (có DEFAULT) |  |

### dmTrangThaiHoc (2/2 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_tt` | int NOT NULL | Khóa; join từ STU_DanhSach.Trang_thai; CVHT-01.02, CVHT-01.03, CVHT-02.07, CVHT-03.04 | Tự sinh (IDENTITY) |  |
| `Trang_thai` | nvarchar(20) | CVHT-02.07, CVHT-03.04 | Không |  |

## Sinh viên, lớp, cán bộ

### STU_Lop (12/35 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_lop` | int NOT NULL | Khóa; CVHT-02.01, CVHT-24.01 (CVHT_PhanCong.id_lop), CVHT-14.03, CVHT-19.01 (CVHT_HoatDong.id_lop) | Tự sinh (IDENTITY) |  |
| `Ma_lop` | nvarchar(50) NOT NULL | CVHT-02.01, CVHT-02.06 | Không (có DEFAULT) |  |
| `Ten_lop` | nvarchar(100) NOT NULL | CVHT-02.01, CVHT-02.06, CVHT-03.03 | **Có** |  |
| `ID_he` | int | Join → dmHe | Không |  |
| `ID_khoa` | int | Join → dmKhoa | Không |  |
| `Id_nganh` | int | CVHT-02.05, CVHT-03.03; join → dmNganh | Không |  |
| `ID_chuyen_nganh` | int | Join → dmChuyenNganh (Dùng (hiển thị/chỉ số/lọc – chưa gán mã)) | Không |  |
| `Khoa_hoc` | int | CVHT-02.04, CVHT-03.03 | Không |  |
| `Nien_khoa` | nvarchar(15) | CVHT-03.03 | Không |  |
| `ID_dt` | int | CVHT-05.01 (CTĐT mặc định của lớp) | Không |  |
| `ThongTu_QuyChe` | nvarchar(10) | CVHT-07.02–CVHT-07.07 (chọn quy chế/ngưỡng qua CVHT_QuyChe.ma_nguon) | Không |  |
| `Ra_truong` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### STU_HoSoSinhVien (22/346 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_sv` | nvarchar(50) NOT NULL | Khóa; join từ STU_DanhSach.ID_sv và mọi bảng CVHT_ (id_sv) | **Có** |  |
| `Ma_sv` | nvarchar(20) | CVHT-02.03, CVHT-03.01 | Không |  |
| `Ho_ten` | nvarchar(255) | CVHT-02.03, CVHT-03.01 | Không |  |
| `Ngay_sinh` | date | CVHT-03.01 | Không |  |
| `ID_gioi_tinh` | int | CVHT-03.01 | Không |  |
| `Dienthoai_canhan` | nvarchar(50) | CVHT-03.02 | Không |  |
| `Email` | nvarchar(100) | CVHT-03.02 | Không |  |
| `EmailTruong` | nvarchar(250) | CVHT-03.02, CVHT-14.04 | Không |  |
| `NoiO_hiennay` | nvarchar(200) | CVHT-03.02 (dữ liệu nhạy cảm, Q23) | Không |  |
| `Image_Url` | nvarchar(500) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (ảnh hồ sơ, CVHT-03.01) | Không |  |
| `Ngay_nhap_hoc` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Ho_ten_cha` | nvarchar(255) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01, nếu đọc phụ huynh từ hồ sơ SV) | Không |  |
| `Ho_ten_me` | nvarchar(255) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `So_dien_thoai_me` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `Ho_ten_giam_ho` | nvarchar(250) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `So_dien_thoai_giam_ho` | nvarchar(250) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `Email_Bo` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `NguoiBaoTin` | nvarchar(250) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `SoDienThoaiNguoiBaoTin` | nvarchar(250) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-15.01) | Không |  |
| `IsDeleted` | bit | Lọc xóa mềm (cột gốc; NULL = chưa xóa) | Không |  |
| `Mat_khau_nhap_hoc` | nvarchar(50) | Không dùng – cột bí mật (Q40) | Không | **Có** (Q40) |
| `PassEmailTruong` | nvarchar(50) | Không dùng – cột bí mật (Q40) | Không | **Có** (Q40) |

### STU_DanhSach (12/30 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_dssv` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_lop` | int NOT NULL | Join → STU_Lop; CVHT-02.02, CVHT-24.01 (phạm vi theo lớp, fn_CVHT_PhamViSinhVien) | **Có** |  |
| `ID_sv` | nvarchar(36) NOT NULL | Join → STU_HoSoSinhVien; CVHT-02.02, CVHT-24.01 | **Có** |  |
| `Trang_thai` | int | CVHT-01.02, CVHT-01.03, CVHT-02.07, CVHT-03.04 (→ dmTrangThaiHoc; đang học theo TRANG_THAI_DANG_HOC) | Không |  |
| `ID_dt_sv` | int | CVHT-05.01 (CTĐT riêng của SV, nếu có) | Không |  |
| `Da_tot_nghiep` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Active` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `No_hoc_phi` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-10.01; trạng thái học phí theo kỳ ở CVHT_NghiaVuTaiChinh) | Không |  |
| `IsDeleted` | bit | Lọc xóa mềm (cột gốc; NULL = chưa xóa) | Không |  |
| `Mat_khau` | nvarchar(300) | Không dùng – cột bí mật (Q40) | Không | **Có** (Q40) |
| `Mat_khau_phu_huynh` | nvarchar(300) | Không dùng – cột bí mật (Q40) | Không | **Có** (Q40) |
| `ConfirmCode` | nvarchar(20) | Không dùng – cột bí mật (Q40) | Không | **Có** (Q40) |

### stu_trangthaihocky (9/20 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `id` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `id_sv` | nvarchar(36) NOT NULL | CVHT-03.05 | **Có** |  |
| `nam_hoc` | nvarchar(10) NOT NULL | CVHT-03.05 | **Có** |  |
| `hoc_ky` | int NOT NULL | CVHT-03.05 | **Có** |  |
| `id_lop_cu` | int NOT NULL | CVHT-03.05 | Không (có DEFAULT) |  |
| `id_lop_moi` | int NOT NULL | CVHT-03.05 | Không (có DEFAULT) |  |
| `trang_thai` | int NOT NULL | CVHT-03.05 | Không (có DEFAULT) |  |
| `id_qd` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-03.05, quyết định kèm theo) | Không (có DEFAULT) |  |
| `is_deleted` | bit NOT NULL | Lọc xóa mềm (cột gốc) | Không (có DEFAULT) |  |

### SYS_NguoiDung (11/16 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `UserID` | int NOT NULL | Khóa; join từ CVHT_TaiKhoan.UserID (CVHT-24) | Tự sinh (IDENTITY) |  |
| `UserName` | nvarchar(20) NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `FullName` | nvarchar(30) NOT NULL | CVHT-23.07 (người phụ trách), hiển thị cán bộ/CVHT | **Có** |  |
| `UserGroup` | int NOT NULL | Chỉ bắt buộc khi insert | **Có** |  |
| `ID_phong` | int NOT NULL | Chỉ bắt buộc khi insert | **Có** |  |
| `ID_khoa` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert; phạm vi khoa?) | **Có** |  |
| `ID_Bomon` | int NOT NULL | Chỉ bắt buộc khi insert | **Có** |  |
| `Email` | nvarchar(100) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Dien_thoai` | nvarchar(100) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Active` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không (có DEFAULT) |  |
| `PassWord` | nvarchar(50) NOT NULL | Không dùng – cột bí mật (Q40) | **Có** | **Có** (Q40) |

## Kết quả học tập, CTĐT, đăng ký học phần

### MARK_TongHopKy (14/34 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_sv` | nvarchar(50) NOT NULL | Khóa (PK); join → SV | **Có** |  |
| `Hoc_ky` | int NOT NULL | Khóa (PK); CVHT-04.02, CVHT-04.10 | **Có** |  |
| `Nam_hoc` | nvarchar(10) NOT NULL | Khóa (PK); CVHT-04.02, CVHT-04.10 | **Có** |  |
| `Ky_phu` | bit NOT NULL | Khóa (PK); xác định kỳ chính liền trước (Q39b) | **Có** |  |
| `TBCHT` | real | CVHT-01.08, CVHT-04.02, CVHT-04.10, CVHT-07.02 | Không |  |
| `TBCTL` | real | CVHT-04.03, CVHT-07.02 | Không |  |
| `So_tc_tich_luy` | real | CVHT-04.04 | Không |  |
| `TBCRL` | real | CVHT-01.09, CVHT-09.01, CVHT-09.02 | Không |  |
| `ID_xep_loai_ht` | int | CVHT-01.08; CVHT-06.04, CVHT-06.05 (Q39b) → dmXepLoaiHocTap | Không |  |
| `ID_xep_loai_rl` | int | CVHT-09.01 → dmXeploaiRenLuyen | Không |  |
| `So_tc_hoc_tap` | real | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-07.06, chỉ số PT_TC_KHONG_DAT_KY) | Không |  |
| `So_tc_hoc_lai` | real | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Dat_tien_do` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-07.05) | Không |  |
| `So_mon_tbc_duoi_5` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-07.04) | Không |  |

### MARK_TongHopToanKhoa (7/30 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_sv` | nvarchar(50) NOT NULL | Join → SV | **Có** |  |
| `ID_dt` | int NOT NULL | Join → PLAN_ChuongTrinhDaoTao | Không (có DEFAULT) |  |
| `So_tc_tich_luy` | int | CVHT-17.02 | Không |  |
| `TBCTL` | real | CVHT-04.03 | Không |  |
| `TBCHT` | real | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Dat_tien_do` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### dmXepLoaiHocTap (6/11 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_xep_loai` | int NOT NULL | Khóa; join từ MARK_TongHopKy.ID_xep_loai_ht | Tự sinh (IDENTITY) |  |
| `Xep_loai` | nvarchar(50) NOT NULL | CVHT-01.08; CVHT-06.04, CVHT-06.05 (Yếu/Kém, Q39b) | **Có** |  |
| `Tu_diem` | real NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `Den_diem` | real NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `ThongTu_QuyChe` | nvarchar(10) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### dmXeploaiRenLuyen (5/7 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_xep_loai` | int NOT NULL | Khóa; join từ MARK_TongHopKy.ID_xep_loai_rl | Tự sinh (IDENTITY) |  |
| `Xep_loai` | nvarchar(50) | CVHT-09.01, CVHT-09.02 | Không |  |
| `Tu_diem` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Den_diem` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `NamHoc` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### dmMonHoc (5/69 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_mon` | int NOT NULL | Khóa; join từ các bảng PLAN_*, MARK_TongHopDiem_*, CVHT_KeHoachHocTap_ChiTiet | Tự sinh (IDENTITY) |  |
| `Ky_hieu` | nvarchar(225) NOT NULL | CVHT-04.01, CVHT-05.02 | **Có** |  |
| `Ten_mon` | nvarchar(260) | CVHT-04.01, CVHT-05.02, CVHT-05.03, CVHT-06.01, CVHT-16.02 | Không |  |
| `Ten_tieng_anh` | nvarchar(200) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_ChuongTrinhDaoTao (11/23 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_dt` | int NOT NULL | Khóa; join từ STU_Lop.ID_dt, STU_DanhSach.ID_dt_sv | Tự sinh (IDENTITY) |  |
| `Ky_hieu_ctdt` | nvarchar(50) | CVHT-05.01 | Không |  |
| `So_hoc_trinh` | real | CVHT-05.07, CVHT-17.01, CVHT-17.03 | Không |  |
| `So_ky_hoc` | int | CVHT-17.08 | Không |  |
| `ID_he` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `ID_khoa` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `id_nganh` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `ID_chuyen_nganh` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Khoa_hoc` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `MaKhung` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_ChuongTrinhDaoTaoChiTiet (13/85 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_dt` | int NOT NULL | Join → PLAN_ChuongTrinhDaoTao; CVHT-05.01 | **Có** |  |
| `ID_mon` | int NOT NULL | Join → dmMonHoc; CVHT-05.02 | **Có** |  |
| `So_hoc_trinh` | real | CVHT-05.07, CVHT-17.03 | Không |  |
| `Tu_chon` | bit | CVHT-05.02, CVHT-05.03 | Không |  |
| `Nhom_tu_chon` | int | CVHT-05.03, CVHT-17.05 | Không |  |
| `Mon_dk_tn` | bit | CVHT-17.07 | Không |  |
| `Mon_chuan_dau_ra` | bit | CVHT-17.06 | Không |  |
| `Ky_thu` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (kỳ dự kiến, CVHT-16.02) | Không |  |
| `Kien_thuc` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Khong_tinh_TBCHT` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Mon_tot_nghiep` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-17.07) | Không |  |
| `Mon_khoa_luan` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-25) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_ChuongTrinhDaoTaoNhomTuChon (9/15 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `id` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_dt` | int NOT NULL | Join → PLAN_ChuongTrinhDaoTao; CVHT-05.03 | **Có** |  |
| `Nhom_tu_chon` | int NOT NULL | CVHT-05.03, CVHT-17.05; join với PLAN_ChuongTrinhDaoTaoChiTiet.Nhom_tu_chon | **Có** |  |
| `So_tin_chi_tu_chon` | real NOT NULL | CVHT-17.05 | Không (có DEFAULT) |  |
| `So_mon_tu_chon` | int NOT NULL | CVHT-17.05 | **Có** |  |
| `So_mon_dang_ky` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `Ten_nhom` | nvarchar(50) | CVHT-05.03 | Không |  |
| `BatBuoc` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_ChuongTrinhDaoTaoRangBuoc (7/11 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_rb` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_dt` | int | Join → PLAN_ChuongTrinhDaoTao | Không |  |
| `ID_mon` | int NOT NULL | CVHT-05.04, CVHT-05.05, CVHT-05.06, CVHT-06.07 | **Có** |  |
| `ID_mon_rb` | int NOT NULL | CVHT-05.04, CVHT-05.05, CVHT-05.06, CVHT-06.07 | **Có** |  |
| `Loai_rang_buoc` | int NOT NULL | CVHT-05.04, CVHT-05.05, CVHT-05.06 (1 Tiên quyết, 2 Học trước, 3 Song hành, 4 Thay thế) | **Có** |  |
| `isActive` | bit NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (lọc ràng buộc còn hiệu lực?) | Không (có DEFAULT) |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### MARK_TongHopDiem_MonHoc_TheoSinhVien (15/26 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_SV` | nvarchar(36) NOT NULL | Join → SV; CVHT-04.01 | **Có** |  |
| `ID_mon` | int NOT NULL | Join → dmMonHoc; CVHT-04.01 | Không (có DEFAULT) |  |
| `ID_dt` | int NOT NULL | Join → CTĐT; CVHT-05.08, CVHT-17.04 | Không (có DEFAULT) |  |
| `So_tin_chi` | real | CVHT-04.05, CVHT-07.03 (chỉ số TC_NO_DONG) | Không |  |
| `TBCMH_CaoNhat` | real | CVHT-04.01 | Không |  |
| `DiemSo_CaoNhat` | real NOT NULL | CVHT-04.01 | Không (có DEFAULT) |  |
| `DiemChu_CaoNhat` | nvarchar(2) | CVHT-04.01, CVHT-04.06, CVHT-07.03 | Không |  |
| `Tu_chon` | bit NOT NULL | CVHT-17.05 | Không (có DEFAULT) |  |
| `Nhom_mon_tu_chon` | int NOT NULL | CVHT-17.05 | Không (có DEFAULT) |  |
| `Mon_dk_tn` | bit | CVHT-17.07 | Không |  |
| `Mon_chuan_dau_ra` | bit | CVHT-17.06 | Không |  |
| `TBCMH_Lan1` | real | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `DiemChu_Lan1` | nvarchar(2) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `SoLan_ThiHocLai` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-04.07) | Không (có DEFAULT) |  |
| `Nam_hoc` | nvarchar(10) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### PLAN_HocKyDangKy_TC (10/29 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `Ky_dang_ky` | int NOT NULL | Khóa; join từ PLAN_MonTinChi_TC.Ky_dang_ky, PLAN_QuyDinhSoTinChi_TC.Ky_dang_ky | Tự sinh (IDENTITY) |  |
| `Hoc_ky` | int NOT NULL | CVHT-06.01, CVHT-06.02, CVHT-08.01 (kỳ của lớp học phần) | **Có** |  |
| `Nam_hoc` | nvarchar(10) NOT NULL | CVHT-06.01, CVHT-06.02, CVHT-08.01 | **Có** |  |
| `Ky_phu` | bit | Xác định kỳ chính (Q39b) | Không |  |
| `Ky_chinh` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (Q39b) | Không |  |
| `Dot` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `Tu_ngay` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Den_ngay` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `id_he` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_MonTinChi_TC (15/30 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_mon_tc` | int NOT NULL | Khóa; join từ PLAN_LopTinChi_TC.ID_mon_tc | Tự sinh (IDENTITY) |  |
| `Ky_dang_ky` | int NOT NULL | Join → PLAN_HocKyDangKy_TC (kỳ); CVHT-06.01–CVHT-06.06, CVHT-08.01–CVHT-08.04 | Không (có DEFAULT) |  |
| `ID_mon` | int | Join → dmMonHoc; CVHT-06.01 | Không |  |
| `Ky_hieu_lop_tc` | nvarchar(100) | CVHT-06.01 | Không |  |
| `So_tin_chi` | int | CVHT-01.07, CVHT-06.03, CVHT-06.04, CVHT-06.05 (chỉ số SO_TC_DANG_KY_KY) | Không |  |
| `Ly_thuyet` | int | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không |  |
| `Thuc_hanh` | int | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không |  |
| `Bai_tap` | int | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không |  |
| `Bai_tap_lon` | int | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không |  |
| `Thao_luan` | int NOT NULL | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không (có DEFAULT) |  |
| `Thi_nghiem` | int NOT NULL | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không (có DEFAULT) |  |
| `Thuc_tap` | int NOT NULL | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không (có DEFAULT) |  |
| `Tich_hop` | int NOT NULL | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không (có DEFAULT) |  |
| `Kiem_tra` | int NOT NULL | CVHT-08.03, CVHT-08.04 (cộng vào tổng số tiết, Q39d) | Không (có DEFAULT) |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_LopTinChi_TC (10/85 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_lop_tc` | int NOT NULL | Khóa; join từ STU_DanhSachLopTinChi.ID_lop_tc | Tự sinh (IDENTITY) |  |
| `ID_mon_tc` | int NOT NULL | Join → PLAN_MonTinChi_TC | Không (có DEFAULT) |  |
| `Ten_lop_hp` | nvarchar(200) | CVHT-06.01 | Không |  |
| `Huy_lop` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (loại lớp đã hủy, CVHT-06.01) | Không |  |
| `ID_cb` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (giảng viên, CVHT-08) | Không |  |
| `Ma_nhom` | nvarchar(50) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Si_so` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Tu_ngay` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Den_ngay` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### STU_DanhSachLopTinChi (11/61 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_lop_tc` | int NOT NULL | Join → PLAN_LopTinChi_TC; CVHT-06.01 | **Có** |  |
| `ID_sv` | nvarchar(36) NOT NULL | Join → SV; CVHT-06.01 | **Có** |  |
| `Huy_dang_ky` | bit NOT NULL | CVHT-01.07, CVHT-06.01, CVHT-06.03 (chỉ số SO_TC_DANG_KY_KY) | Không (có DEFAULT) |  |
| `Hoc_lai` | int NOT NULL | CVHT-04.07 | Không (có DEFAULT) |  |
| `Cai_thien` | int | CVHT-04.08 | Không |  |
| `SoTietNghi` | int | CVHT-08.01, CVHT-08.02, CVHT-08.03, CVHT-08.04 | Không |  |
| `Ngay_dang_ky` | datetime | CVHT-06.02 | Không |  |
| `Rut_bot_hoc_phan` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Duyet` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không (có DEFAULT) |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

### PLAN_QuyDinhSoTinChi_TC (14/60 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_quy_dinh_dang_ky` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `ID_he` | int NOT NULL | Phạm vi quy định; CVHT-06.04, CVHT-06.05 | Không (có DEFAULT) |  |
| `ID_khoa` | int NOT NULL | Phạm vi quy định; CVHT-06.04, CVHT-06.05 | Không (có DEFAULT) |  |
| `Khoa_hoc` | int NOT NULL | Phạm vi quy định; CVHT-06.04, CVHT-06.05 | Không (có DEFAULT) |  |
| `Ky_dang_ky` | int NOT NULL | Join → PLAN_HocKyDangKy_TC; CVHT-06.04, CVHT-06.05 | **Có** |  |
| `So_hoc_trinh_min_bt` | int | CVHT-06.04 (Q39b) | Không |  |
| `So_hoc_trinh_max_bt` | int | CVHT-06.05 (Q39b) | Không |  |
| `So_hoc_trinh_min_yeu` | int | CVHT-06.04 (Q39b, học lực Yếu/Kém) | Không |  |
| `So_hoc_trinh_max_yeu` | int | CVHT-06.05 (Q39b, học lực Yếu/Kém) | Không |  |
| `Check_so_hoc_trinh_min_bt` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Check_so_hoc_trinh_max_bt` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Check_so_hoc_trinh_min_yeu` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Check_so_hoc_trinh_max_yeu` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

## Rèn luyện, khen thưởng, kỷ luật, chuẩn đầu ra

### STU_KhenThuong (8/11 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_khen_thuong` | int NOT NULL | Khóa; join từ STU_KhenThuongSinhVien | Tự sinh (IDENTITY) |  |
| `So_QD` | nvarchar(20) | CVHT-09.03 | Không |  |
| `Ngay_QD` | datetime | CVHT-09.03 | Không |  |
| `Hoc_ky` | int NOT NULL | CVHT-09.03 | **Có** |  |
| `Nam_hoc` | nvarchar(10) NOT NULL | CVHT-09.03 | **Có** |  |
| `Hinh_thuc` | nvarchar(50) | CVHT-09.03 | Không |  |
| `ID_loai_kt` | int NOT NULL | Bắt buộc khi insert; trỏ danh mục loại khen thưởng không thuộc 34 bảng – hiển thị loại bằng cột `Hinh_thuc` | **Có** |  |
| `ID_cap` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không (có DEFAULT) |  |

### STU_KhenThuongSinhVien (2/2 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_khen_thuong` | int NOT NULL | Khóa (PK); join → STU_KhenThuong; CVHT-09.03 | **Có** |  |
| `ID_sv` | nvarchar(50) NOT NULL | Khóa (PK); join → SV; CVHT-09.03 | **Có** |  |

### STU_KyLuat (12/12 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_ky_luat` | int NOT NULL | Khóa; join từ STU_KyLuatSinhVien | Tự sinh (IDENTITY) |  |
| `So_qd` | nvarchar(30) | CVHT-09.04 | Không |  |
| `Ngay_qd` | datetime | CVHT-09.04 | Không |  |
| `Hoc_ky` | int NOT NULL | CVHT-09.04 | **Có** |  |
| `Nam_hoc` | nvarchar(10) NOT NULL | CVHT-09.04 | **Có** |  |
| `ID_hanh_vi` | int NOT NULL | CVHT-09.04 → dmHanhVi (LEFT JOIN) | **Có** |  |
| `ID_xu_ly` | int NOT NULL | CVHT-09.04 → STU_XuLy (LEFT JOIN, có bản ghi mồ côi) | **Có** |  |
| `Noi_dung` | nvarchar(200) NOT NULL | CVHT-09.04 | Không (có DEFAULT) |  |
| `Ngay_hetqd` | datetime | CVHT-09.04 (thời hạn hiệu lực) | Không |  |
| `File_dinh_kem` | ntext | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (ntext) | Không |  |
| `Id_Cap_KL` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `IsKhongDangKyHoc` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### STU_KyLuatSinhVien (6/6 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_ky_luat` | int NOT NULL | Khóa (PK); join → STU_KyLuat; CVHT-09.04 | **Có** |  |
| `ID_sv` | nvarchar(50) NOT NULL | Khóa (PK); join → SV; CVHT-09.04 | **Có** |  |
| `ID_xu_ly` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-09.04) | Không |  |
| `Xoa_ky_luat` | bit NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-09.04) | Không (có DEFAULT) |  |
| `Ngay_Xoa` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Lydo_Xoa` | nvarchar(200) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### STU_XuLy (6/9 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_xu_ly` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `Xu_ly` | nvarchar(50) NOT NULL | CVHT-09.04 | Không (có DEFAULT) |  |
| `ID_cap` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `So_thang` | int NOT NULL | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (bắt buộc khi insert) | **Có** |  |
| `Ma_xl` | nvarchar(10) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Thoi_hoc` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### dmHanhVi (4/4 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_hanh_vi` | int NOT NULL | Khóa | Tự sinh (IDENTITY) |  |
| `Hanh_vi` | nvarchar(500) | CVHT-09.04 | Không |  |
| `Ma_hanh_vi` | nvarchar(500) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Canh_bao_hoc_vu` | bit | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) (CVHT-09.06) | Không |  |

### dmLoaiChungChiSinhVien (4/6 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_chung_chi` | int NOT NULL | Khóa; join từ MARK_ChuanDauRa_ChungChi, MARK_ChungChiSinhVien | Tự sinh (IDENTITY) |  |
| `Loai_chung_chi` | nvarchar(200) | CVHT-17.06 | Không |  |
| `Ky_hieu` | nvarchar(20) | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `Thoi_han_chung_chi` | int | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |

### MARK_ChuanDauRa_ChungChi (2/2 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_dt` | int NOT NULL | Khóa (PK); CVHT-17.06, CVHT-17.07 (mọi dòng là chứng chỉ bắt buộc, Q39c) | **Có** |  |
| `ID_chung_chi` | int NOT NULL | Khóa (PK); CVHT-17.06, CVHT-17.07 | **Có** |  |

### MARK_ChungChiSinhVien (8/41 cột)

| Cột | Kiểu | Dùng cho chức năng | Bắt buộc khi insert? | Bí mật? |
|---|---|---|---|---|
| `ID_sv` | nvarchar(36) NOT NULL | Khóa (PK); CVHT-17.06 | **Có** |  |
| `ID_dt` | int NOT NULL | Khóa (PK); CVHT-17.06 | **Có** |  |
| `ID_chung_chi` | int NOT NULL | Khóa (PK); CVHT-17.06 | **Có** |  |
| `Lan_xet` | int NOT NULL | Khóa (PK) | **Có** |  |
| `Nam_hoc` | nvarchar(10) NOT NULL | Khóa (PK) | **Có** |  |
| `Dat` | bit NOT NULL | CVHT-17.06 | Không (có DEFAULT) |  |
| `Ngay_cap_chung_chi` | datetime | Dùng (hiển thị/chỉ số/lọc – chưa gán mã) | Không |  |
| `is_deleted` | bit | Lọc xóa mềm (cột gốc) | Không |  |

## Cột bí mật (Q40)

| Bảng | Cột | Kiểu | Giá trị trong dữ liệu giả |
|---|---|---|---|
| `STU_HoSoSinhVien` | `Mat_khau_nhap_hoc` | nvarchar(50) | NULL (hoặc DEFAULT của cột) |
| `STU_HoSoSinhVien` | `PassEmailTruong` | nvarchar(50) | NULL (hoặc DEFAULT của cột) |
| `STU_DanhSach` | `Mat_khau` | nvarchar(300) | NULL (hoặc DEFAULT của cột) |
| `STU_DanhSach` | `Mat_khau_phu_huynh` | nvarchar(300) | NULL (hoặc DEFAULT của cột) |
| `STU_DanhSach` | `ConfirmCode` | nvarchar(20) | NULL (hoặc DEFAULT của cột) |
| `SYS_NguoiDung` | `PassWord` | nvarchar(50) NOT NULL | `''` (NOT NULL không DEFAULT) |

`STU_DanhSach.IsInitialPassword` (bit) và `STU_DanhSach.LastChangePassword` (datetime2): tên khớp quy tắc nhưng **không**
phải cột bí mật (đã xác nhận 2026-10-06); module không dùng, không có trong danh mục. `CVHT_TaiKhoan.mat_khau_hash` không
thuộc Q40 (Q40 chỉ cho cột nguồn) nhưng vẫn không trả ra API, không ghi log (Q43).

## Tổng số tiết của học phần (Q39d – đã chốt 2026-10-06)

Tổng số tiết = `Ly_thuyet + Thuc_hanh + Bai_tap + Bai_tap_lon + Thao_luan + Thi_nghiem + Thuc_tap + Tich_hop + Kiem_tra`
của `PLAN_MonTinChi_TC` (NULL coi là 0). **Không** tính `Tu_hoc`. Không phải số tiết: `So_tin_chi`, `So_tin_chi_lt`,
`So_tin_chi_th` (tín chỉ), `Tu_chon` (cờ tự chọn), `He_so`, `So_tien`.

## Cột "Dùng – chưa gán mã"

`dmKhoa.Ten_khoa`, `dmKhoa.Ma_khoa`, `dmNganh.Ma_nganh`, `dmChuyenNganh.Chuyen_nganh`, `dmChuyenNganh.Ma_chuyen_nganh`, `dmHe.Ten_he`, `dmHe.Quy_che`, `STU_Lop.ID_chuyen_nganh`, `STU_Lop.Ra_truong`, `STU_HoSoSinhVien.Image_Url`, `STU_HoSoSinhVien.Ngay_nhap_hoc`, `STU_HoSoSinhVien.Ho_ten_cha`, `STU_HoSoSinhVien.Ho_ten_me`, `STU_HoSoSinhVien.So_dien_thoai_me`, `STU_HoSoSinhVien.Ho_ten_giam_ho`, `STU_HoSoSinhVien.So_dien_thoai_giam_ho`, `STU_HoSoSinhVien.Email_Bo`, `STU_HoSoSinhVien.NguoiBaoTin`, `STU_HoSoSinhVien.SoDienThoaiNguoiBaoTin`, `STU_DanhSach.Da_tot_nghiep`, `STU_DanhSach.Active`, `STU_DanhSach.No_hoc_phi`, `stu_trangthaihocky.id_qd`, `SYS_NguoiDung.UserName`, `SYS_NguoiDung.ID_khoa`, `SYS_NguoiDung.Email`, `SYS_NguoiDung.Dien_thoai`, `SYS_NguoiDung.Active`, `MARK_TongHopKy.So_tc_hoc_tap`, `MARK_TongHopKy.So_tc_hoc_lai`, `MARK_TongHopKy.Dat_tien_do`, `MARK_TongHopKy.So_mon_tbc_duoi_5`, `MARK_TongHopToanKhoa.TBCHT`, `MARK_TongHopToanKhoa.Dat_tien_do`, `dmXepLoaiHocTap.Tu_diem`, `dmXepLoaiHocTap.Den_diem`, `dmXepLoaiHocTap.ThongTu_QuyChe`, `dmXeploaiRenLuyen.Tu_diem`, `dmXeploaiRenLuyen.Den_diem`, `dmXeploaiRenLuyen.NamHoc`, `dmMonHoc.Ten_tieng_anh`, `PLAN_ChuongTrinhDaoTao.ID_he`, `PLAN_ChuongTrinhDaoTao.ID_khoa`, `PLAN_ChuongTrinhDaoTao.id_nganh`, `PLAN_ChuongTrinhDaoTao.ID_chuyen_nganh`, `PLAN_ChuongTrinhDaoTao.Khoa_hoc`, `PLAN_ChuongTrinhDaoTao.MaKhung`, `PLAN_ChuongTrinhDaoTaoChiTiet.Ky_thu`, `PLAN_ChuongTrinhDaoTaoChiTiet.Kien_thuc`, `PLAN_ChuongTrinhDaoTaoChiTiet.Khong_tinh_TBCHT`, `PLAN_ChuongTrinhDaoTaoChiTiet.Mon_tot_nghiep`, `PLAN_ChuongTrinhDaoTaoChiTiet.Mon_khoa_luan`, `PLAN_ChuongTrinhDaoTaoNhomTuChon.So_mon_dang_ky`, `PLAN_ChuongTrinhDaoTaoNhomTuChon.BatBuoc`, `PLAN_ChuongTrinhDaoTaoRangBuoc.isActive`, `MARK_TongHopDiem_MonHoc_TheoSinhVien.TBCMH_Lan1`, `MARK_TongHopDiem_MonHoc_TheoSinhVien.DiemChu_Lan1`, `MARK_TongHopDiem_MonHoc_TheoSinhVien.SoLan_ThiHocLai`, `MARK_TongHopDiem_MonHoc_TheoSinhVien.Nam_hoc`, `PLAN_HocKyDangKy_TC.Ky_chinh`, `PLAN_HocKyDangKy_TC.Dot`, `PLAN_HocKyDangKy_TC.Tu_ngay`, `PLAN_HocKyDangKy_TC.Den_ngay`, `PLAN_HocKyDangKy_TC.id_he`, `PLAN_LopTinChi_TC.Huy_lop`, `PLAN_LopTinChi_TC.ID_cb`, `PLAN_LopTinChi_TC.Ma_nhom`, `PLAN_LopTinChi_TC.Si_so`, `PLAN_LopTinChi_TC.Tu_ngay`, `PLAN_LopTinChi_TC.Den_ngay`, `STU_DanhSachLopTinChi.Rut_bot_hoc_phan`, `STU_DanhSachLopTinChi.Duyet`, `PLAN_QuyDinhSoTinChi_TC.Check_so_hoc_trinh_min_bt`, `PLAN_QuyDinhSoTinChi_TC.Check_so_hoc_trinh_max_bt`, `PLAN_QuyDinhSoTinChi_TC.Check_so_hoc_trinh_min_yeu`, `PLAN_QuyDinhSoTinChi_TC.Check_so_hoc_trinh_max_yeu`, `STU_KhenThuong.ID_cap`, `STU_KyLuat.File_dinh_kem`, `STU_KyLuat.Id_Cap_KL`, `STU_KyLuat.IsKhongDangKyHoc`, `STU_KyLuatSinhVien.ID_xu_ly`, `STU_KyLuatSinhVien.Xoa_ky_luat`, `STU_KyLuatSinhVien.Ngay_Xoa`, `STU_KyLuatSinhVien.Lydo_Xoa`, `STU_XuLy.ID_cap`, `STU_XuLy.So_thang`, `STU_XuLy.Ma_xl`, `STU_XuLy.Thoi_hoc`, `dmHanhVi.Ma_hanh_vi`, `dmHanhVi.Canh_bao_hoc_vu`, `dmLoaiChungChiSinhVien.Ky_hieu`, `dmLoaiChungChiSinhVien.Thoi_han_chung_chi`, `MARK_ChungChiSinhVien.Ngay_cap_chung_chi`.
