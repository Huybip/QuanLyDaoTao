# CLAUDE.md – Essoft

Đọc `AGENTS.md` trước (quy tắc bắt buộc).

## Bối cảnh
Essoft là hệ thống quản lý đào tạo: ASP.NET Core (.NET 8), React 18 + TypeScript (Vite), SQL Server Express.
Khung kiến trúc lấy từ dự án Cố vấn học tập, không lấy nghiệp vụ của dự án đó.

## Tác nhân
| Nhóm | Vai trò (mã) |
|---|---|
| Quản lý | `QUAN_TRI`, `PHONG_DAO_TAO`, `KHOA`, `BO_MON` |
| Nghiệp vụ và đào tạo | `SINH_VIEN`, `GIANG_VIEN`, `CO_VAN_HOC_TAP` |
| Hỗ trợ và tích hợp | `PHONG_TAI_CHINH`, `KHAO_THI`, `CONG_THANH_TOAN`*, `EMAIL_SMS`* |

\* Hệ thống ngoài.

## Trạng thái
- Có (migration 0001–0034): đăng nhập, quản lý tài khoản, Khoa/Bộ môn, phân quyền theo chức năng, ngành, học phần, lớp học phần, đợt đăng ký và đăng ký tín chỉ, thời khóa biểu, nhập/duyệt/công bố điểm, hồ sơ sinh viên và lớp hành chính, điểm TB hệ 4 và cảnh báo học vụ, khảo thí (lịch thi, phòng thi), học phí và công nợ (ghi thanh toán thủ công, cổng giả lập và luồng VNPay Sandbox), thông báo email qua SMTP, chặn đăng ký và tải bảng điểm CSV khi nợ học phí quá hạn, xét và công nhận tốt nghiệp, chương trình đào tạo và tiên quyết, tiến độ học tập, báo cáo theo quyền (học vụ, giảng viên, khảo thí, tài chính), cấu hình ngưỡng học vụ theo khóa, nhật ký hệ thống, dữ liệu giả. Dashboard admin đã dùng số liệu thật (migration 0016). Migration 0030–0034 chưa chạy thành công trên SQL Server.
- Chưa có: chênh lệch dashboard so với kỳ trước (thiếu lịch sử), dự báo AI, in bằng và bảng điểm chính thức có dấu, module chứng chỉ, bộ nối MoMo, cấu hình và kiểm thử VNPay production, hoàn tiền, đối soát với sao kê cổng, SMS (chưa chọn nhà cung cấp), hộp thư thông báo trong ứng dụng, giám thị và điều kiện dự thi, khen thưởng kỷ luật, đồ án, đổi mật khẩu, phúc khảo, nhập liệu hàng loạt từ Excel, test frontend.
- Mẫu gốc dùng Primer React, redux-saga, MSW; Essoft chưa cài.
- Tên dự án và tên hiển thị: Essoft.
- Tài liệu chi tiết ở `docs/`.
- Công cụ dữ liệu giả: `Database/Tools/sinh-du-lieu-gia/` (xem `Database/Tools/README.md`).

## Câu hỏi đang chờ
- Xem `docs/OPEN_QUESTIONS.md`.

## CHANGELOG (mới nhất ở trên)
### 2026-12-31
- Mở rộng dữ liệu giả điểm theo học kỳ: K17 từ 2023-2024.1, K18 từ 2024-2025.1, K19 từ 2025-2026.1; thêm đợt đăng ký lịch sử để xem xu hướng. Giữ 2026-2027.1 đang mở, chưa sinh điểm cho K20.
- Thiết kế lại giao diện Tiến độ học tập sinh viên (`TienDoPage`, `BangTienDo` trong `CtdtPage.tsx` và `CtdtPage.css`) với 4 thẻ KPI, thanh tiến độ theo khối kiến thức, bảng kiểm tra điều kiện tốt nghiệp và danh sách học phần còn thiếu/đang học/đã đạt.
- Đồng bộ hộp thoại Modal Thêm mới / Chỉnh sửa / Xác nhận xóa (`HopThoai`, `HopThoaiXacNhanXoa`) cho toàn bộ các màn hình còn lại: Quản lý người dùng (`TaiKhoanPage.tsx`), Khoa & Bộ môn (`DonViPage.tsx`), Quản lý sinh viên & Lớp hành chính (`SinhVienPage.tsx`), Khảo thí (`KhaoThiPage.tsx`), Phân quyền (`PhanQuyenPage.tsx`), Quản lý giảng viên (`GiangVienPage.tsx`) và Tài chính - Học phí (`TaiChinhPage.tsx`).
- Bổ sung bộ hộp thoại Modal Thêm mới / Chỉnh sửa / Xác nhận xóa (`HopThoai.tsx`, `HopThoai.css`) có nhập mã xác nhận khi xóa, áp dụng đồng bộ cho `DaoTaoPage.tsx` (kèm nút Sửa & Xóa ở mỗi dòng), `CtdtPage.tsx`, `ThoiKhoaBieuPage.tsx` và `DotDangKyPage` (`DangKyPage.tsx`).
- Thêm migration 0035 tối ưu phần GPA tích lũy trong `TongQuan_select`: tra điểm cao nhất theo sinh viên/học phần tại từng mốc bằng index trên bảng tạm, tránh xếp hạng toàn bộ lịch sử lặp lại cho mỗi học kỳ; chưa chạy trên SQL Server.
- Tối ưu `TongQuan_select`: vật chất hóa kết quả theo phạm vi và tính chỉ số học kỳ/điểm tích lũy một lượt dùng chung cho KPI cảnh báo hiện tại và xu hướng 6 học kỳ, thay 7 lần gọi `fn_hoc_vu_nhom`; tăng timeout riêng lên 120 giây (migration 0034).
- Tối ưu các đường truy vấn báo cáo và xét tốt nghiệp: thêm chỉ mục cho thanh toán, đăng ký theo lớp, lớp học phần theo học kỳ và phiếu học phí; đặt timeout 120 giây riêng cho hai thủ tục (migration 0033, chưa kiểm thử trên SQL Server).
- Trang Quản lý giảng viên hiển thị tài khoản có vai trò `GIANG_VIEN` trong phạm vi được phép kể cả khi chưa có hồ sơ `GiangVien`; đánh dấu trạng thái thiếu hồ sơ và cho phép tạo hồ sơ từ dòng đó (migration 0032, chưa chạy trên SQL Server).
- Sửa migration 0030: đồng bộ alias các ngưỡng GPA và tín chỉ F trong `fn_cau_hinh_hoc_vu_theo_khoa` với các cột được `fn_hoc_vu_nhom` tham chiếu; cần chạy lại migration sau lần thất bại do SQL Server 207.
- Thêm báo cáo học vụ, khối lượng giảng viên, khảo thí và tổng hợp học phí theo quyền/phạm vi dữ liệu phía backend; xuất CSV, XLSX và PDF tiếng Việt. Migration 0031 tạo thủ tục tổng hợp báo cáo; tài chính chỉ có trong dữ liệu trả về khi tài khoản có `TAI_CHINH_SUA`.
- Thêm trang **Cấu hình hệ thống** cho ngưỡng cảnh báo, chặn do công nợ/tiên quyết và điều kiện tốt nghiệp theo khóa; giữ nguyên giá trị mặc định hiện hành, cho phép khôi phục mặc định và ghi nhật ký. Migration 0030 cập nhật các phép tính học vụ, chặn đăng ký, công nợ và xét tốt nghiệp; chưa chạy trên SQL Server.
- Thiết kế lại trang **Quản lý giảng viên** với KPI, lọc/tìm kiếm, hồ sơ thêm/sửa và khối lượng theo học kỳ; bổ sung route cho quyền `GIANG_VIEN` trong `App.tsx`.

### 2026-12-31
- Thiết kế lại giao diện Quản lý chương trình đào tạo & Chi tiết khung chương trình (`CtdtPage.tsx`, `CtdtPage.css`) và Quản lý danh mục học phần / đào tạo (`DaoTaoPage.tsx`, `DaoTaoPage.css`) với thẻ KPI, bộ lọc theo đơn vị/trạng thái/tính chất, tra cứu nhanh và xuất khung chương trình CSV.
- Triển khai 39 component dùng chung và bộ tiện ích `utils` trong `components-ui`, mỗi thư mục có file `.tsx` trùng tên (riêng `utils.ts`) và barrel `index.ts`; thêm kiểu giao diện và loại trừ class `ui-*` khỏi style form tổng quát để component tự kiểm soát kiểu dáng.
- Đổi các component trong `components-data` từ `index.tsx` sang tên file riêng theo folder (ví dụ `breadcrumblop.tsx`) và cập nhật barrel export.
- Triển khai 20 component có kiểu dữ liệu cho `components-data`: bộ chọn, tìm kiếm/lọc, cây lớp, breadcrumb, thẻ/hồ sơ sinh viên, lưu ý và các nhãn hiển thị; các component chỉ nhận dữ liệu qua props, chưa kết nối nghiệp vụ tư vấn/case chưa có trong Essoft.
- Tạo bộ khung thư mục component theo danh sách ảnh trong `WebApi/ClientApp/src/components-data/` và `components-ui/`; giữ từng thư mục trong Git bằng `.gitkeep`.

### 2026-12-30
- Chuẩn hóa thông báo thành công có nền xanh sau thao tác lưu/tạo/cập nhật/xóa, duyệt và các thay đổi nghiệp vụ trên các màn hình Đào tạo, Giảng viên, Sinh viên, Khoa/Bộ môn, Tài khoản, Đăng ký, Khảo thí, Phân quyền, Thời khóa biểu, CTĐT, Kết quả học tập, Thông báo và Tốt nghiệp; giữ thông báo lỗi riêng và vẫn xác nhận thao tác thành công nếu tải lại danh sách gặp lỗi.
- Thêm banner xanh thông báo thành công rõ ràng sau các thao tác lập học phí, ghi thanh toán, tạo đơn giá/miễn giảm và cấp/thu hồi miễn trừ trong trang Tài chính.
- Sửa ô ghi thanh toán học phí cho phép nhập mọi số tiền nguyên đến đúng số dư còn nợ; bước 1 đồng thay cho bước 1.000 đồng để tránh trình duyệt từ chối giá trị mặc định.
- Tối ưu truy vấn dashboard (migration 0029) để đọc ngưỡng học vụ một lần thay vì lặp theo từng sinh viên; tăng timeout riêng cho `TongQuan_select` lên 60 giây.
- Tích hợp VNPay Sandbox: tạo URL thanh toán HMAC-SHA512, IPN GET xác thực chữ ký/merchant/số tiền, Return URL không ghi nhận thành công, giao diện học phí chỉ hiện phương thức đã cấu hình; cấu hình tại `docs/VNPAY.md`. Chưa có tài khoản merchant và URL HTTPS công khai để kiểm thử callback.
- Dữ liệu giả sinh viên chuyển sang 24 lớp/480 sinh viên cho 6 ngành ở K17–K20; mã sinh viên dạng 7 chữ số theo tiền tố năm 23–26, cập nhật lớp CNTT K17 trong bước tốt nghiệp và kiểm tra dữ liệu.
- Xây dựng giao diện mới cho Kết quả học tập (`KetQuaPage.tsx`, `KetQuaPage.css`), Tài chính - Học phí sinh viên (`TaiChinhPage.tsx`, `TaiChinhPage.css`) và Dashboard sinh viên (`TongQuanSinhVien.tsx`, `TongQuanPage.tsx`, `TongQuanPage.css`) với các thẻ KPI, biểu đồ GPA/tiến độ, bảng điểm chi tiết, thông tin chuyển khoản và lịch tuần thu gọn.
- Thiết kế lại giao diện Đăng ký tín chỉ (`DangKyPage.tsx`, `DangKyPage.css`) theo bố cục 2 cột chọn học phần/lớp học phần kèm thanh tiến độ tín chỉ, bộ lọc giảng viên/thứ và tab Đã đăng ký; và Thời khóa biểu (`ThoiKhoaBieuPage.tsx`, `ThoiKhoaBieuPage.css`) với 3 thẻ tóm tắt, lưới lịch tuần theo ca Sáng/Chiều/Tối, chế độ Lịch ngày/Lịch dạng bảng và chip lọc Lịch học/Lịch thi.
- Tối ưu sidebar (`App.tsx`, `index.css`): cố định phần đầu logo (`.nav-dau`) và phần chân trợ lý/phiên bản (`.nav-chan`), chỉ cuộn vùng danh sách menu (`.nav-menu`) với thanh cuộn mảnh, gom nhóm chức năng theo nghiệp vụ (Đào tạo & Giảng dạy, Sinh viên & Học vụ, Quản trị & Hệ thống) và giữ nút AI icon khi thu gọn sidebar.
- Thay thẻ `<select>` mặc định của bộ chọn học kỳ và phạm vi đơn vị (Toàn trường/Khoa) bằng component dropdown tùy chỉnh `ChonMuc.tsx` đồng bộ với giao diện nút bo góc trắng trên Dashboard.
- Thêm giao diện Dashboard riêng cho tài khoản Phòng Đào tạo (`TongQuanPhongDaoTao.tsx`) theo bố cục 5 thẻ KPI, 3 khối biểu đồ & cảnh báo, 2 khối tiến độ nghiệp vụ & thống kê theo khoa, bảng đề xuất chờ phê duyệt; đồng thời cập nhật chế độ thu gọn sidebar (`nav.thu-gon`) giữ lại thanh icon thay vì ẩn hoàn toàn.
- Thiết kế lại giao diện khung ứng dụng (`App.tsx`, `index.css`) và Admin Dashboard (`TongQuanPage.tsx`, `TongQuanPage.css`) theo bố cục 4 thẻ KPI trắng, 3 khối giữa (đăng ký tín chỉ, tỷ lệ kết quả học tập, hoạt động gần đây), 2 khối thống kê đơn vị & xu hướng, và 2 khối cảnh báo học vụ & học phần tỷ lệ trượt cao.
- Tách thanh cuộn dọc độc lập cho sidebar (`nav`) và vùng nội dung chính (`main`) trong `index.css` (`.khung` cố định `100vh`/`100dvh`, `.thanh-tren` giữ cố định phía trên).
- Cố định chiều cao trang đăng nhập (`100vh`/`100dvh`, `overflow: hidden`) và thu gọn khoảng cách dọc trong `DangNhapPage.css` để không bị cuộn lên xuống.
- Cập nhật giao diện trang đăng nhập (`DangNhapPage.tsx`, `DangNhapPage.css`) theo bố cục 2 cột: ảnh khuôn viên bên trái (`/dang-nhap-campus.png`), khung đăng nhập bên phải với logo ESSOFT, tab chọn vai trò, ô nhập email/mã đăng nhập, mật khẩu có nút ẩn/hiện, ghi nhớ phiên đăng nhập và nút đăng nhập Google.
- Cập nhật script và CSV CTĐT CNTT K20: thêm mã/tín chỉ dự kiến cho Ngoại ngữ 2, Ngoại ngữ 3, Viết và thuyết trình tiếng Anh, Học máy ứng dụng; xác nhận Cách A cho 5 học phần bắt buộc D2. Dữ liệu còn nháp, chưa chạy trên SQL Server.
- Khai báo và triển khai `Core.GiangVien` trên service/repository wrappers để `GiangVienController` và `GiangVienService` biên dịch được.

### 2026-12-23
- Script nhập CTĐT CNTT K20 (`Database/Tools/nhap-ctdt/CNTT_K20.sql`, chạy tay, chưa chạy trên SQL Server); chi tiết phần thiếu ở cuối `docs/OPEN_QUESTIONS.md`.
- Hai loại điều kiện tiên quyết (phải đạt, học trước) ở migration 0028 (chưa chạy trên SQL Server); script nhập K20 lấy PRE là phải đạt, CO là học trước, Thị giác máy tính bắt buộc.
- Script nhập CTĐT CNTT K20 (`Database/Tools/nhap-ctdt/CNTT_K20.sql`, chạy tay, chưa chạy trên SQL Server); chi tiết phần thiếu ở cuối `docs/OPEN_QUESTIONS.md`.
- Cập nhật script nhập K20 theo xác nhận: 136 tín chỉ tốt nghiệp, tên khối A–E.
- Script nhập CTĐT CNTT K20 (`Database/Tools/nhap-ctdt/CNTT_K20.sql`, chạy tay, chưa chạy trên SQL Server); chi tiết phần thiếu ở cuối `docs/OPEN_QUESTIONS.md`.
- Chương trình đào tạo theo khóa và nhóm tự chọn (migration 0027, chưa chạy trên SQL Server). Xác nhận mã ngành CNTT là 7480201.
- Thêm `docs/ctdt/`: tài liệu CTĐT CNTT Phenikaa 2026 (bản trích từ website) và `CNTT_2026_mau_nhap.csv` để trường điền mã, tín chỉ, bộ môn, tiên quyết. Chưa nhập vào database, chưa đổi mã.
- Sửa theo `docs/OPEN_QUESTIONS.md` (migration 0026 và `QuyCheTests`, chưa chạy trên SQL Server): quy chế theo khóa, thang điểm Phenikaa, trọng số, thời hạn công bố lịch thi, miễn giảm Nhà nước, chặn đăng ký khi nợ kỳ trước, cảnh báo liên tiếp, điều kiện tốt nghiệp. Phần còn chờ và chưa làm ghi ở cuối file đó.

### 2026-12-17
- Chương trình đào tạo (migration 0025, chưa chạy trên SQL Server): học phần bắt buộc và tự chọn theo ngành (kèm học kỳ gợi ý và tín chỉ tự chọn tối thiểu), học phần tiên quyết dùng chung có chặn vòng lặp, chặn đăng ký khi chưa đạt tiên quyết (`DangKy_insert` trả -8), xét tốt nghiệp thêm điều kiện chương trình đào tạo, màn **Chương trình đào tạo** (Phòng đào tạo sửa; Khoa, Cố vấn xem và xem tiến độ từng sinh viên) và **Tiến độ học tập** cho sinh viên. Dữ liệu giả có chương trình mẫu cho 8 ngành (trong `02_to_chuc_ctdt.sql`). Quy tắc và giới hạn ở Q22.
- Xét tốt nghiệp (migration 0024, chưa chạy trên SQL Server): `fn_xet_tot_nghiep` (một lần quét cho mọi sinh viên), yêu cầu tín chỉ và số năm chuẩn theo ngành, chuẩn đầu ra tick tay (`ChuanDauRa`), công nhận có số quyết định (`TotNghiep`, xét lại điều kiện trong database), xếp loại có hạ bậc khi học lại nhiều, cờ đúng hạn; màn **Xét tốt nghiệp** cho Phòng đào tạo và Khoa. Dashboard thẻ **Tốt nghiệp đúng hạn** có số liệu thật (`ty_le_dung_han`). Dữ liệu giả `13_tot_nghiep.sql`. Quy tắc tạm ở Q21.
- Trả lời: không cần thư mục `storeprocedures` trong `Database`; mọi đối tượng database nằm trong `Database/Scripts/NNNN_*.sql`.
- Chặn khi còn nợ học phí quá hạn (migration 0023, chưa chạy trên SQL Server): `fn_bi_chan_cong_no` (nợ từ 100.000 đ và quá hạn từ 7 ngày, cấu hình ở `sys_cau_hinh_hoc_vu`); chặn đăng ký tín chỉ mới (`DangKy_insert` trả -7) và tải bảng điểm CSV (`api/hoc-vu/bang-diem`, mới, ghi nhật ký); miễn trừ tạm thời do Phòng tài chính cấp (`MienTruCongNo`); tab **Chặn do nợ**; sinh viên thấy thông báo lý do. Quy tắc tạm ở Q20. Thêm test `CsvAnToanTests`.
- Màn Thông báo: email tên miền thử nghiệm (`.test`...) không còn nằm ở "Chờ gửi" mà bị đánh dấu bỏ qua (migration 0022, chưa chạy trên SQL Server); đếm trạng thái theo từng kênh; thông báo cấu hình SMTP nói rõ cần đặt biến rồi chạy lại backend. Không phải lỗi: "chưa cấu hình SMTP" nghĩa là biến môi trường chưa có trong cửa sổ chạy backend.
- Thông báo email/SMS (migration 0021, chưa chạy trên SQL Server): thêm email, số điện thoại vào tài khoản (form quản lý người dùng); hàng đợi `ThongBao` chống gửi trùng; quét tự động học phí sắp hạn và quá hạn, lịch thi đã công bố, cảnh báo học vụ (gửi cả cố vấn); email qua SMTP (`GuiEmail`, cấu hình bằng biến môi trường); tiến trình nền `GuiThongBaoWorker` mặc định tắt (`ESSOFT_THONG_BAO_TU_DONG=1`); màn **Thông báo** cho Quản trị viên và Phòng đào tạo. SMS chưa có nhà cung cấp (thêm một lớp `INguoiGui` khi chọn, Q19). Dữ liệu giả có email `.test`.
- Thanh toán trực tuyến, luồng dùng chung cho mọi cổng (migration 0020, chưa chạy trên SQL Server): tạo giao dịch, nhận kết quả (IPN) có kiểm tra chữ ký, khớp số tiền, không ghi hai lần, trạng thái `CAN_XU_LY` khi cổng đã thu tiền mà phiếu không còn nợ, đóng giao dịch quá 15 phút, tab **Giao dịch online** cho Phòng tài chính. Có cổng giả lập (chỉ Development, cần `ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT`). Chưa có bộ nối VNPay/MoMo vì chưa chọn cổng và chưa có tài khoản thử (Q16, Q17). Thêm test `GiaLapTests`.
- Tài chính (migration 0019, chưa chạy trên SQL Server): đơn giá tín chỉ theo ngành và khóa, miễn giảm theo phần trăm, lập phiếu học phí cho cả học kỳ, ghi thanh toán thủ công (chặn vượt số còn nợ và trùng mã giao dịch), công nợ và trạng thái (quá hạn...). Sinh viên xem học phí của mình trong **Tài chính - Học phí**. Quyền `TAI_CHINH_SUA` cho Phòng tài chính. Chưa có thanh toán trực tuyến. Quy tắc tạm ở `docs/OPEN_QUESTIONS.md` (Q15, Q16). Dữ liệu giả `10_tai_chinh.sql` đã có nội dung.
- Khảo thí (migration 0018, chưa chạy trên SQL Server): lịch thi cuối kỳ cho từng lớp, ca thi, phòng thi, tự chia thí sinh vào phòng và đánh số báo danh, công bố cho sinh viên và giảng viên. Quyền `KHAO_THI_SUA` (xếp lịch) và `KHAO_THI` (xem, cấp thêm cho sinh viên, giảng viên, Phòng đào tạo, Khoa, Bộ môn). Quy tắc tạm ghi ở `docs/OPEN_QUESTIONS.md` (Q14). Dữ liệu giả có thêm `12_khao_thi.sql`.
- Sửa lỗi dashboard bị quá thời gian chờ (`Execution Timeout Expired` ở `TongQuan_select`): migration 0017 thêm `fn_hoc_vu_nhom` và viết lại `TongQuan_select`, `HocVu_canh_bao` để tính một lần cho cả nhóm sinh viên thay vì gọi `fn_hoc_vu` từng sinh viên. Chưa chạy trên SQL Server; nếu vẫn chậm, đo bằng `SET STATISTICS TIME ON; EXEC dbo.TongQuan_select NULL, 1`.
- Dashboard admin dùng số liệu thật: `api/tong-quan` (migration 0016, chưa chạy trên SQL Server), chọn học kỳ, lọc theo phạm vi khoa. Thẻ, biểu đồ đăng ký theo khóa, tỷ lệ đạt, bảng theo khoa, xu hướng 6 học kỳ, học phần trượt cao, hoạt động gần đây (chỉ khi có quyền `NHAT_KY`). Xóa `mock/tongQuan.ts`.
- Đổi so với ảnh thiết kế: "Đã tốt nghiệp" thay cho "Tốt nghiệp đúng hạn", bỏ mũi tên tăng giảm, không có dự báo AI (ghi ở `docs/FE_DESIGN_SYSTEM.md`).
- `BaseController`: `OK` và `OKAsync` nhận `object? data` (theo bản bạn đã sửa), tránh cảnh báo nullable.
- Điểm trung bình học kỳ và tích lũy (hệ 4), xếp loại học lực, cảnh báo học vụ (migration 0015, chưa chạy trên SQL Server): `fn_hoc_vu`, `api/hoc-vu`, màn **Cảnh báo học vụ** cho Phòng đào tạo, Khoa, Cố vấn; sinh viên xem bảng điểm TB trong **Kết quả học tập**.
- Ngưỡng cảnh báo là mặc định từ quy chế cũ, lưu ở `sys_cau_hinh_hoc_vu`, cần trường xác nhận (Q12, Q13). Quy chế mới là TT 56/2026/TT-BGDĐT (trước đó ghi nhầm TT 08/2021 là hiện hành).
- Dữ liệu giả `06`: khoảng 1/8 sinh viên học yếu để có người bị cảnh báo; cần `--xoa-truoc` để sinh lại.
- Dữ liệu giả: `Database/Tools/sinh-du-lieu-gia/` (15 file `00`–`13`, `99`) và `Database/Tools/README.md`. Sinh 3 khoa, 8 bộ môn, 8 ngành, 24 học phần, 24 lớp hành chính/480 sinh viên (6 ngành cho mỗi khóa K17–K20), lớp học phần, lịch, đăng ký, điểm; mật khẩu demo `Essoft@Demo2026`. File 07, 09, 10, 11 giữ chỗ. Chưa chạy thử trên SQL Server.
- Hồ sơ sinh viên, lớp hành chính, cố vấn học tập (migration 0014, chưa chạy trên SQL Server). Cố vấn gán theo lớp hành chính. Chưa làm: nhập hàng loạt, ngày sinh/liên hệ, đổi cố vấn cho từng sinh viên, điểm trung bình tích lũy, cảnh báo học vụ.
- Thẻ Lịch học/Phòng học ở màn thời khóa biểu; nhập, gửi duyệt, phê duyệt và xem điểm (migration 0013, chưa chạy trên SQL Server). Chưa làm: điểm trung bình học kỳ/tích lũy, phúc khảo, mở lại điểm đã duyệt, nhập điểm hàng loạt từ Excel.
- Thời khóa biểu, phòng học, chặn trùng phòng/giảng viên/sinh viên (migration 0012, chưa chạy trên SQL Server). Chưa làm: lịch theo tuần cụ thể, giờ thực của từng tiết, đổi giảng viên của lớp có kiểm tra trùng lịch.
- Đợt đăng ký, đăng ký và hủy lớp (migration 0011, chưa chạy trên SQL Server). Chưa làm: học phần tiên quyết, chương trình đào tạo, trùng lịch, danh sách sinh viên của lớp.
- Ngành, Học phần, Lớp học phần; quyền xem, sửa, duyệt, xuất (migration 0010, chưa chạy trên SQL Server). Chưa làm: xóa, tìm kiếm, phân trang, lớp hành chính, chương trình đào tạo.
- Phân quyền theo chức năng, menu lấy từ database, tạo vai trò (migration 0009, chưa chạy trên SQL Server).
- Danh mục Khoa, Bộ môn, gán đơn vị, xem nhật ký, menu theo vai trò (migration 0008, chưa chạy trên SQL Server). Chưa làm: lớp, vai trò mới, phân quyền theo chức năng.
- Quản lý tài khoản (ESS-02.02): nhiều vai trò, khóa/mở, đặt lại mật khẩu, nhật ký; thêm `docs/QUYEN_VA_PHAM_VI.md`.
- Chưa chạy migration 0007 trên SQL Server.
- Đăng nhập bằng cookie (ESS-02.01): bảng `TaiKhoan`, `api/auth`, trang đăng nhập. Giả định Q01: tài khoản riêng.
- Chưa chạy: build/test với NuGet thật và SQL Server.
- Thêm `AGENTS.md`, `CLAUDE.md`; viết lại `README.md`.
- Thêm 9 tài liệu trong `docs/`; đổi tên hiển thị thành Essoft.
- Chép 9 file tham khảo vào `docs/database/`.
- Dựng khung dự án, dashboard admin, bảng `sys_vai_tro` với 10 tác nhân.
