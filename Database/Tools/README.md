# Database/Tools

Thư mục chứa **công cụ chạy tay** cho database của Essoft. **Không phải migration**: thư mục nằm ngoài `Database/Scripts/` và không được nhúng vào assembly (`Database.csproj` chỉ nhúng `Scripts\**\*.sql`; các file `Tools/sinh-du-lieu-gia/*.sql` chỉ được copy ra thư mục chạy), nên chạy migration không bao giờ chạy các file ở đây.

Không đưa dữ liệu thật của sinh viên, giảng viên hay nhân viên vào repo dưới bất kỳ hình thức nào.

## sinh-du-lieu-gia/ – dữ liệu giả cho dev/demo

Các file T-SQL đánh số theo thứ tự chạy; `99_kiem_tra.sql` là file kiểm tra (chỉ đọc).

    # Đặt biến môi trường như khi chạy migration (README.md ở thư mục gốc): DB_CONNECTION, DB_TEN_MONG_DOI
    dotnet run --project Database -- --sinh-du-lieu-gia                    # sinh lần đầu (hạt giống mặc định 2026)
    dotnet run --project Database -- --sinh-du-lieu-gia --xoa-truoc        # xóa dữ liệu giả cũ rồi sinh lại
    dotnet run --project Database -- --sinh-du-lieu-gia --hat-giong 7      # hạt giống khác
    dotnet run --project Database -- --kiem-tra-du-lieu-gia                # chạy 99_kiem_tra.sql (chỉ đọc), in kết quả

Chạy migration (`dotnet run --project Database`) trước để database có đủ bảng (đến script `0025`).

- Tên database trong connection string và `DB_NAME()` phải khớp `DB_TEN_MONG_DOI`; mỗi file còn tự kiểm tra `DB_NAME() = Essoft`. Không in connection string.
- Chạy bằng DbUp với `NullJournal` (không ghi `SchemaVersions`), **một transaction cho cả lần chạy**: lỗi ở file nào thì rollback toàn bộ.
- Không tạo đối tượng database lâu dài (chỉ bảng tạm `#`): số đối tượng trong `sys.objects` theo `type_desc` không đổi.
- Tất định: số ngẫu nhiên lấy từ hàm băm SHA2_256 của (hạt giống, khóa nghiệp vụ, chỉ số); không dùng `NEWID()` hay `RAND()`. Riêng ngày của đợt đăng ký học kỳ hiện tại tính theo giờ chạy.
- Mọi dòng dữ liệu giả có `created_user_id = '00000000-0000-0000-0000-00000000DA7A'` (bảng không có cột này thì truy ngược theo bảng cha). Đã có dữ liệu giả mà không có `--xoa-truoc` thì dừng. `--xoa-truoc` chỉ xóa dòng có mã đánh dấu, theo thứ tự ngược phụ thuộc, rồi đặt lại IDENTITY.
- **Database phải trống ở các bảng nghiệp vụ** (chỉ có tài khoản admin). Nếu đã có khoa, học phần, sinh viên... nhập tay thì script dừng, không trộn dữ liệu giả với dữ liệu thật.
- Không đụng bảng cấu hình (`sys_vai_tro`, `sys_chuc_nang`, `sys_quyen`, `sys_quy_doi_diem`), tài khoản `admin` và `sys_exception`.

### Nội dung từng file

| File | Nội dung |
|---|---|
| `00_chuan_bi.sql` | Kiểm tra database, xóa dữ liệu giả cũ khi có `--xoa-truoc`, chặn trộn với dữ liệu thật |
| `01_danh_muc.sql` | 3 khoa, 8 bộ môn, 8 ngành (mã theo danh mục cấp IV), 6 phòng học |
| `02_to_chuc_ctdt.sql` | 24 học phần (22 đã duyệt, 2 còn ở trạng thái nháp), chương trình đào tạo mẫu cho 8 ngành (2 học phần bắt buộc, còn lại tự chọn, tự chọn tối thiểu 3 tín chỉ) và 8 cặp tiên quyết |
| `03_ky_hoc.sql` | Đợt đăng ký từ 2023-2024.1 đến 2026-2027.1; các kỳ đến 2025-2026.2 đã đóng, 2026-2027.1 đang mở |
| `04_nguoi_dung.sql` | Cán bộ: Phòng đào tạo, tài chính, khảo thí, 3 khoa, 3 bộ môn, 10 giảng viên, 3 cố vấn học tập |
| `05_sinh_vien.sql` | 24 lớp hành chính (6 ngành cho mỗi khóa K17–K20), 480 sinh viên có tài khoản và hồ sơ; mã sinh viên dạng `YY` + số thứ tự 5 chữ số (K17 bắt đầu `2301001`, K20 `2601001`) |
| `06_dang_ky_diem.sql` | Lớp học phần từ 2023-2024.1 đến 2026-2027.1, thời khóa biểu không trùng, đăng ký tín chỉ và điểm giả các kỳ đã kết thúc: K17 từ 2023-2024.1, K18 từ 2024-2025.1, K19 từ 2025-2026.1; K20 bắt đầu ở kỳ đang mở nên chưa có điểm; 2 lớp 2025-2026.2 chờ duyệt |
| `07_tong_hop.sql` | Giữ chỗ: điểm trung bình và cảnh báo học vụ đã tính trực tiếp từ điểm ở `06`, không cần dữ liệu riêng |
| `08_chung_chi_trang_thai.sql` | Trạng thái sinh viên: bảo lưu, thôi học (tốt nghiệp xem `13`). Chứng chỉ chưa có bảng, chuẩn đầu ra ở `13` |
| `09_khen_thuong_ky_luat.sql` | Giữ chỗ (chưa có bảng) |
| `10_tai_chinh.sql` | Đơn giá tín chỉ theo ngành (giá mẫu), hạn đóng, 6 khoản miễn giảm, phiếu học phí lập bằng thủ tục của hệ thống, thanh toán học kỳ đã qua (khoảng 70% đóng đủ, 20% đóng một nửa, 10% quá hạn) |
| `11_do_an.sql` | Giữ chỗ (chưa có bảng) |
| `12_khao_thi.sql` | Lịch thi cuối kỳ cho các lớp học kỳ đang mở, xếp phòng và đánh số báo danh bằng thủ tục của hệ thống, khoảng 1/5 lịch còn ở trạng thái nháp |
| `13_tot_nghiep.sql` | Hạ yêu cầu ngành xuống 24 tín chỉ để dữ liệu giả có người đủ điều kiện tốt nghiệp, chuẩn đầu ra (khoảng 85% đạt ngoại ngữ, 90% đạt tin học), công nhận tốt nghiệp lớp CNTT K17 bằng thủ tục của hệ thống (chỉ ai đủ điều kiện) |
| `99_kiem_tra.sql` | Đếm dòng theo bảng, đếm đối tượng database, kiểm tra toàn vẹn (trùng phòng, giảng viên, sinh viên, sĩ số, tín chỉ...) |

### Tài khoản demo

Mọi tài khoản giả có email dạng `demo_...@demo.essoft.test` (tên miền `.test` không tồn tại, không thể gửi nhầm tới người thật) và có tên bắt đầu bằng `demo_` và dùng chung mật khẩu **`Essoft@Demo2026`**. Chỉ dùng cho dev/demo; không bao giờ chạy công cụ này trên database thật.

| Tên đăng nhập | Vai trò |
|---|---|
| `demo_pdt01` | Phòng đào tạo |
| `demo_tc01`, `demo_kt01` | Phòng tài chính, Khảo thí (`demo_kt01` xếp lịch thi) |
| `demo_khoa_cntt`, `demo_khoa_kt`, `demo_khoa_nn` | Khoa |
| `demo_bm_cnpm`, `demo_bm_ketoan`, `demo_bm_tienganh` | Bộ môn |
| `demo_gv01` ... `demo_gv10` | Giảng viên |
| `demo_cv01` ... `demo_cv03` | Cố vấn học tập |
| `demo_2301001`, ... | Sinh viên (mã đăng nhập là `demo_` + mã sinh viên; K17 bắt đầu `2301001`, K18 `2401001`, K19 `2501001`, K20 `2601001`) |

