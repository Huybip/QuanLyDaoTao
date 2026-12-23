# Hợp đồng API

Viết hợp đồng vào đây trước khi code. Trường dùng snake_case.

## Response chung
    { "status_code": 200, "is_success": true, "message": "", "data": {} }

## Phân trang
Request: `page_index`, `page_size`, `sort_by`, `sort_mode`, `search_key`.
Kết quả: `total_count`, `page_count`, `page_number`, `page_size`, `data`, `extras`.
Đề xuất `page_index` bắt đầu từ 0.

## Đã có
### GET api/system/health
Luôn trả 200. `data`: `app`, `db` (`ok` | `error`), `server_time`, `version`.

### GET api/system/throw
Chỉ Development, dùng thử ghi lỗi.

### Xác thực (cookie, hết hạn sau 8 giờ)
- POST `api/auth/dang-nhap`: `{ ten_dang_nhap, mat_khau }` → `data`: `ho_ten`, `vai_tro` (mảng mã). Sai hoặc bị khóa trả 400.
- GET `api/auth/toi`: `data`: `ho_ten`, `vai_tro`. Chưa đăng nhập trả 401.
- POST `api/auth/dang-xuat`.

Mọi API khác yêu cầu đăng nhập, trừ `api/system/*`.

### Tài khoản (chỉ `QUAN_TRI`)
- GET `api/tai-khoan?search_key=&page_index=&page_size=` → `data`: `total_count`, `data[]` (`id`, `ten_dang_nhap`, `ho_ten`, `bi_khoa`, `vai_tro[]`).
- GET `api/tai-khoan/vai-tro` → `ma`, `ten` (các vai trò gán được).
- POST `api/tai-khoan`: `id` (0 = tạo), `ten_dang_nhap`, `ho_ten`, `mat_khau` (bỏ trống khi sửa = giữ), `vai_tro[]`, `bi_khoa`. Lỗi trả 400 kèm `message`.

## Các nhóm API đã làm (tiếp)
### GET api/tong-quan?hoc_ky= (quyền `TONG_QUAN`, đã lọc theo phạm vi khoa của người xem)
`data`: `hoc_ky`, `danh_sach_hoc_ky[]`, `tong_sv`, `dang_hoc`, `da_tot_nghiep`, `canh_bao`, `so_sv_xet`, `dang_ky_theo_khoa_hoc[]`, `ket_qua` (`dat`, `khong_dat`), `theo_khoa[]`, `xu_huong[]` (6 học kỳ gần nhất), `hoc_phan_truot[]` (5 học phần, tối thiểu 5 sinh viên), `hoat_dong[]` (chỉ khi có quyền `NHAT_KY`). Mục không có dữ liệu thì vắng mặt.

### Đơn vị và nhật ký (0008)
- GET `api/don-vi`: lọc theo phạm vi người đăng nhập. POST `api/don-vi`, POST `api/don-vi/gan`, GET `api/nhat-ky`: chỉ `QUAN_TRI`.

### Phân quyền (0009)
- GET `api/phan-quyen/cua-toi`: chức năng của người đăng nhập.
- GET/POST `api/phan-quyen`, POST `api/phan-quyen/vai-tro`: cần quyền `PHAN_QUYEN`.
- API khác kiểm tra quyền bằng `[Quyen("MA")]`, thiếu quyền trả 403. Thay cho mô tả "chỉ `QUAN_TRI`" ở trên.

### Đào tạo (0010), `{loai}` = `nganh` | `hoc-phan` | `lop`
- GET `api/dao-tao/{loai}`, GET `.../lua-chon`, POST `.../{loai}` (`id`, `ma`, `ten`, `cha_id`, `so`, `hoc_ky`, `giang_vien_id`).
- POST `api/dao-tao/hoc-phan/{id}/duyet`, GET `api/dao-tao/{loai}/xuat` (CSV).
- Quyền xem, `_SUA`, `_DUYET`, `_XUAT`; phạm vi lọc trong SP.

### Đăng ký tín chỉ (0011)
- GET `api/dang-ky` (lớp đang mở và lớp của mình), POST/DELETE `api/dang-ky/{lopId}`: quyền `DANG_KY`.
- GET/POST `api/dot-dang-ky`: `DOT_DK`, `DOT_DK_SUA`.

### Thời khóa biểu (0012)
- GET/POST `api/thoi-khoa-bieu`, DELETE `.../{id}`, GET `.../lua-chon`: xem cần `THOI_KHOA_BIEU`, ghi cần `THOI_KHOA_BIEU_SUA`.
- GET/POST `api/phong-hoc`: `THOI_KHOA_BIEU_SUA`.
- Lỗi xếp lịch trả 400: trùng phòng, giảng viên, sinh viên, sức chứa. Đăng ký lớp trùng giờ cũng bị chặn.

### Điểm (0013)
- GET `api/diem/lop`, `api/diem/lop/{id}`, `api/diem/cua-toi`: `KET_QUA`.
- POST `api/diem/lop/{id}` (mảng `{id, cc, gk, ck}`), `.../trong-so` (`cc`,`gk`,`ck` cộng 100), `.../gui-duyet`: `DIEM_NHAP`, chỉ giảng viên của lớp.
- POST `.../duyet`, `.../tra-lai`: `DIEM_DUYET`. Sinh viên chỉ thấy điểm lớp đã duyệt.

### Hồ sơ sinh viên (0014)
- GET/POST `api/lop-hanh-chinh` (`SINH_VIEN`, `SINH_VIEN_SUA`): lớp có ngành, khóa, cố vấn.
- GET/POST `api/sinh-vien`, GET `.../lua-chon` (`SINH_VIEN_SUA`), GET `.../cua-toi` (`HO_SO`).

### Tài chính (0019), route `api/tai-chinh`
- GET `cua-toi` (`TAI_CHINH`): phiếu học phí của chính mình. Cần `TAI_CHINH_SUA`: GET `hoc-ky`, GET `phieu?hoc_ky=&search_key=`, POST `lap` (`hoc_ky`, `han_dong`), POST `phieu/{id}/thanh-toan` (`so_tien`, `hinh_thuc`, `ma_giao_dich`), GET/POST `don-gia`, GET/POST `mien-giam`, DELETE `mien-giam/{id}`, GET `lua-chon` (ngành).
- Chưa có thanh toán trực tuyến, không có endpoint callback cổng thanh toán.

### Chương trình đào tạo (0025), route `api/ctdt`
- `CTDT`: GET `lua-chon` (ngành trong phạm vi, học phần đã duyệt), GET `nganh/{id}`, GET `tien-quyet`, GET `tien-do/{maSv}` (Khoa theo ngành, Cố vấn theo lớp phụ trách, Phòng đào tạo toàn trường).
- `CTDT_SUA`: POST `` (`nganh_id`, `hoc_phan_id`, `loai`, `hoc_ky_goi_y`), DELETE `nganh/{n}/hoc-phan/{h}`, POST `tu-chon` (`nganh_id`, `tin_chi`), POST `tien-quyet`, DELETE `tien-quyet/{hp}/{tq}`. Tiên quyết chỉ Quản trị và Phòng đào tạo sửa được (dùng chung mọi ngành); chặn vòng lặp.
- `TIEN_DO`: GET `tien-do` (của chính mình). POST `api/dang-ky/{lop}` trả 400 khi chưa đạt tiên quyết (`ctdt_chan_tien_quyet`).

### Xét tốt nghiệp (0024), route `api/tot-nghiep`
- `TOT_NGHIEP`: GET `xet?search_key=` (mọi sinh viên đang học trong phạm vi kèm kết quả xét và lý do), GET `da-cong-nhan`, GET `yeu-cau` (tín chỉ tối thiểu, số năm chuẩn theo ngành).
- `TOT_NGHIEP_SUA`: POST `yeu-cau`, POST `chuan-dau-ra` (`ma_sv`, `ngoai_ngu`, `tin_hoc`), POST `cong-nhan` (`sinh_vien_ids[]`, `so_quyet_dinh`, `ngay`): điều kiện được xét lại trong database, ai không đủ thì bị bỏ qua.
- `api/tong-quan` có thêm `ty_le_dung_han` (phần trăm sinh viên đã được công nhận tốt nghiệp đúng hạn).

### Chặn do nợ học phí (0023)
- GET `api/tai-chinh/chan-cua-toi` (`TAI_CHINH`): rỗng nếu không bị chặn; có thì trả `so_tien_no`, `so_ngay_qua_han`, `chan_dang_ky`, `chan_bang_diem`.
- Cần `TAI_CHINH_SUA`: GET `cong-no-bi-chan`, GET/POST `mien-tru` (`ma_sv`, `den_ngay`, `ly_do`), DELETE `mien-tru/{id}`.
- Cần `TAI_CHINH_SUA` (hủy lớp do nợ): GET `huy-do-no?hoc_ky=` xem trước (`ma_sv`, `ho_ten`, `so_tien_no`, `so_lop`); POST `huy-do-no` (`hoc_ky`) hủy; POST `huy-do-no/khoi-phuc` (`hoc_ky`, `ma_sv`).
- POST `api/dang-ky/{lop}` trả 400 khi bị chặn. GET `api/hoc-vu/bang-diem` (`KET_QUA`): tải bảng điểm CSV, trả 400 khi bị chặn, mỗi lần tải ghi nhật ký `CAP_BANG_DIEM`.

### Thanh toán trực tuyến (0020), route `api/thanh-toan`
- POST `tao` (`TAI_CHINH`, `{phieu_id}`): tạo giao dịch cho phiếu của chính mình, số tiền là toàn bộ số còn nợ; trả `ma_giao_dich`, `so_tien`. Có giao dịch đang chờ cùng số tiền thì dùng lại.
- POST `ipn/gia-lap` (không cần đăng nhập, ký HMAC-SHA256 `ma|so_tien|ket_qua|ma_ncc`): nhận kết quả từ cổng. Sai chữ ký trả 400 và không đụng database; số tiền lệch bị từ chối; gửi lại cùng kết quả không ghi hai lần.
- POST `gia-lap/{ma}/{thanh-cong|that-bai}` (`TAI_CHINH`): chỉ bật khi chạy Development và có `ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT`.
- Cần `TAI_CHINH_SUA`: GET `giao-dich?trang_thai=`, POST `giao-dich/het-han`.
- Gắn cổng thật: viết thêm bộ nối theo tài liệu của cổng (tạo đường dẫn thanh toán có ký, endpoint IPN xác thực chữ ký) rồi gọi `GiaoDich_xac_nhan`; phần ghi giao dịch dùng chung.

### Thông báo (0021), route `api/thong-bao`
- GET `` (`THONG_BAO`, `trang_thai`, `kenh`), GET `trang-thai` (cấu hình SMTP, tự động hay không, số lượng theo trạng thái).
- Cần `THONG_BAO_SUA`: POST `quet` (tạo thông báo mới vào hàng đợi, không gửi), POST `gui-ngay` (gửi một lô các kênh đã cấu hình), POST `{id}/gui-lai`.
- `POST api/tai-khoan` thêm `email`, `so_dien_thoai` (tùy chọn).
- Gửi tự động bằng tiến trình nền, mặc định tắt: `ESSOFT_THONG_BAO_TU_DONG=1`.

### Khảo thí (0018), route `api/khao-thi`
- GET `lich` (`KHAO_THI`): người có `KHAO_THI_SUA` thấy cả lịch nháp; người khác chỉ thấy lịch đã công bố của lớp mình học, dạy hoặc phụ trách (kèm `phong_cua_toi`, `so_bao_danh` cho sinh viên). GET `lich/{id}/thi-sinh`: danh sách thí sinh (không dành cho sinh viên).
- Cần `KHAO_THI_SUA`: GET `lua-chon` (lớp chưa có lịch thi, phòng, ca), POST `lich` (`id`, `lop_id`, `ngay_thi`, `ca_thi`, `hinh_thuc`), POST `lich/{id}/xep-phong` (`phong_ids[]`), POST `lich/{id}/cong-bo`, POST `lich/{id}/huy-cong-bo`, DELETE `lich/{id}`.

### Học vụ (0015)
- GET `api/hoc-vu/cua-toi` (`KET_QUA`): từng học kỳ của chính mình: TB học kỳ, TB tích lũy (hệ 4), xếp loại, cảnh báo.
- GET `api/hoc-vu/hoc-ky`, GET `api/hoc-vu/canh-bao?hoc_ky=` (`CANH_BAO`): sinh viên trong phạm vi, kèm cờ `canh_bao` và `ly_do`.

## Giảng viên (migration 0028)

- Cần `GIANG_VIEN`: GET `api/giang-vien?search_key=&hoc_ky=` (kèm `so_lop`, `tong_tin_chi`).
- Cần `GIANG_VIEN_SUA`: GET `api/giang-vien/lua-chon`, POST `api/giang-vien` (`id`, `tai_khoan_id`, `ma_gv`, `hoc_vi`, `trang_thai`: `DANG_DAY`, `NGHI_PHEP`, `NGHI_VIEC`).
- Cần `HO_SO`: GET `api/giang-vien/cua-toi`. Giảng viên nay có quyền `HO_SO`, màn hồ sơ phải gọi đúng API theo vai trò.
