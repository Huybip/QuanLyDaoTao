# Mô tả database Essoft

## Đã có (theo migration)
| Đối tượng | Nội dung |
|---|---|
| `dbo.Ids` | Table type (`id INT`) cho SP xóa nhiều |
| `dbo.sys_exception` | `id`, `exception_message`, `user_name`, `url`, `created_time` |
| `sys_exception_insert`, `sys_exception_select_all` | Ghi và đọc lỗi |
| `sys_health_check` | Trả `ok`, `server_time` |
| `dbo.sys_vai_tro` | `ma` (PK), `ten`, `nhom`, `la_he_thong_ngoai`; 11 dòng sau migration 0007 |

`dbo.TaiKhoan` (0006): tài khoản, mật khẩu đã băm, khóa 15 phút sau 5 lần sai.

Migration 0007: `TaiKhoan_VaiTro` (nhiều vai trò), `sys_nhat_ky` (đăng nhập, lưu tài khoản), cột `bi_khoa`, `phien_ban`; tách `KHOA_BO_MON` thành `KHOA`, `BO_MON`.

DbUp ghi lịch sử script vào `dbo.SchemaVersions`.

## Đề xuất, CHƯA tạo (chờ duyệt)
| Nhóm | Bảng dự kiến |
|---|---|
| Tài khoản | `Quyen`, `VaiTro_Quyen` |
| Danh mục | `Khoa`, `BoMon`, `Nganh`, `Lop`, `HocKy` |
| Con người | `SinhVien`, `GiangVien` |
| Đào tạo | `HocPhan`, `ChuongTrinhDaoTao`, `LopHocPhan`, `DangKyHocPhan`, `LichHoc` |
| Khảo thí | `LichThi`, `Diem` |
| Cố vấn | `PhanCongCoVan`, `CanhBaoHocVu` |
| Tài chính | `HocPhi`, `GiaoDichThanhToan` |
| Thông báo | `ThongBao`, `NhatKyGui` |

## Tham khảo trong `docs/database/`
Chép nguyên từ dự án Cố vấn học tập: schema DB đào tạo gốc và bản nháp của module đó. Không phải migration, chưa áp dụng cho Essoft. Thiếu `reuse_schema_detai.sql`.

Migration 0008: `Khoa`, `BoMon`, cột `TaiKhoan.khoa_id`, `TaiKhoan.bo_mon_id`.

Migration 0009: `sys_chuc_nang`, `sys_quyen` (vai trò được dùng chức năng nào).

Migration 0010: `Nganh`, `HocPhan` (NHAP/DA_DUYET), `LopHocPhan`; hàm `fn_khoa_duoc`, `fn_bo_mon_duoc`.

Migration 0011: `DotDangKy`, `DangKyHocPhan` (hủy ghi `huy_time`), trigger bảo vệ lớp đã có đăng ký.

Migration 0012: `PhongHoc`, `LichHoc` (thứ, tiết, phòng; lặp hằng tuần). Dùng `sp_getapplock` `LichHoc` để xếp lịch và đăng ký không chạy lệch nhau.

Migration 0013: `DiemSinhVien`, `sys_quy_doi_diem` (Điều 9 TT 08/2021), cột trọng số và `trang_thai_diem` trên `LopHocPhan`.

Migration 0014: `LopHanhChinh` (ngành, khóa, cố vấn), `SinhVien` (mã SV, lớp, trạng thái); màn điểm hiện mã SV.

Migration 0015: `sys_cau_hinh_hoc_vu` (ngưỡng cảnh báo), `sys_xep_loai_hoc_luc`, view `v_ket_qua_hoc_phan`, hàm `fn_hoc_vu`. Điểm trung bình chỉ tính trên điểm đã phê duyệt công bố; TB tích lũy lấy lần học điểm cao nhất của mỗi học phần.

Migration 0016: thủ tục `TongQuan_select` trả JSON cho dashboard. Chưa có "tốt nghiệp đúng hạn" và chênh lệch so với kỳ trước vì chưa có dữ liệu ngày tốt nghiệp và lịch sử.

Migration 0017: thêm `fn_hoc_vu_nhom` (tính điểm TB và cảnh báo cho cả nhóm sinh viên trong một lần quét) và viết lại `TongQuan_select`, `HocVu_canh_bao` dùng hàm này. Lý do: bản 0016 gọi `fn_hoc_vu` cho từng sinh viên và từng học kỳ nên bị quá thời gian chờ. `fn_hoc_vu` (một sinh viên) vẫn dùng ở màn của sinh viên; sửa logic cảnh báo thì sửa cả hai hàm.

Migration 0018: `sys_ca_thi`, `LichThi`, `PhongThi`, `ThiSinh`; cấu hình `suc_chua_thi_phan_tram` nằm trong `sys_cau_hinh_hoc_vu`. Xếp lịch và xếp phòng dùng khóa `sp_getapplock` `LichThi`.

Migration 0019: `DonGiaTinChi`, `MienGiam`, `HanDongHocPhi`, `PhieuHocPhi`, `ThanhToan`, view `v_hoc_phi`. Dòng đơn giá mặc định 500.000 đ/tín chỉ là giá mẫu, cần sửa. Thanh toán ghi tay; ma_giao_dich không trùng; tổng thanh toán không vượt số phải đóng.

Migration 0020: `GiaoDichOnline` (CHO, THANH_CONG, THAT_BAI, HET_HAN, CAN_XU_LY), `ThanhToan.hinh_thuc` thêm `ONLINE`. `GiaoDich_xac_nhan` khóa giao dịch, đối chiếu số tiền, ghi `ThanhToan` với `ma_giao_dich` duy nhất nên không ghi hai lần.

Migration 0021: `TaiKhoan.email`, `TaiKhoan.so_dien_thoai`, `sys_cau_hinh_thong_bao` (loại nào gửi email, SMS), `ThongBao` (hàng đợi; `khoa_trung` duy nhất nên mỗi sự kiện gửi một lần cho mỗi người và kênh). `ThongBao_lay_cho_gui` nhận lô bằng `UPDLOCK, READPAST` nên hai tiến trình không nhận trùng.

Migration 0022: email tên miền thử nghiệm (.test, .invalid, example.com...) được đánh dấu BO_QUA ngay khi tạo (và chuyển các dòng cũ), `ThongBao_dem` đếm theo kênh.

Migration 0023: hàm `fn_bi_chan_cong_no`, bảng `MienTruCongNo`, bốn mục `cong_no_chan_*` trong `sys_cau_hinh_hoc_vu` (cột `gia_tri` nới thành DECIMAL(18,2)); `DangKy_insert` trả -7 khi bị chặn.

Migration 0024: `Nganh.tin_chi_toi_thieu` (mặc định 120), `Nganh.so_nam_chuan` (mặc định 4), `ChuanDauRa`, `TotNghiep`, hàm `fn_xet_tot_nghiep` (xét cho mọi sinh viên đang học trong một lần quét), năm mục `tot_nghiep_*` trong `sys_cau_hinh_hoc_vu`; `TongQuan_select` thêm `ty_le_dung_han`.

Migration 0025: `ChuongTrinhHocPhan` (ngành, học phần, bắt buộc hay tự chọn, học kỳ gợi ý), `HocPhanTienQuyet`, `Nganh.tin_chi_tu_chon_toi_thieu`, hai mục cấu hình `ctdt_chan_tien_quyet` và `tot_nghiep_yeu_cau_ctdt`. `DangKy_insert` trả -8 khi chưa đạt tiên quyết; `fn_xet_tot_nghiep` thêm điều kiện chương trình đào tạo (chỉ với ngành đã có chương trình).
