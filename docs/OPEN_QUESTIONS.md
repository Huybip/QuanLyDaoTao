# Câu hỏi mở

| Mã | Câu hỏi | Trạng thái |
|---|---|---|
| Q01 | Đăng nhập bằng tài khoản riêng hay SSO của trường? | Tạm làm tài khoản riêng, chờ xác nhận |
| Q02 | Quyền chi tiết và phạm vi dữ liệu của từng vai trò? | Đã có `QUYEN_VA_PHAM_VI.md` |
| Q11 | Admin không mặc nhiên có quyền nghiệp vụ: có được xem dashboard số liệu đào tạo không? | Chờ duyệt |
| Q03 | Duyệt danh sách chức năng và thứ tự làm? | Chờ duyệt |
| Q04 | Dùng database có sẵn của trường hay tạo mới? | Chờ duyệt |
| Q05 | Chọn cổng thanh toán nào? | Chờ duyệt |
| Q06 | Chọn nhà cung cấp email và SMS nào? | Chờ duyệt |
| Q07 | Công thức các chỉ số dashboard (cảnh báo, tốt nghiệp đúng hạn)? | Chờ duyệt |
| Q08 | Trợ lý AI và dự báo có thuộc đợt đầu không? | Chờ duyệt |
| Q09 | SQL Server Express giới hạn dung lượng mỗi database; có đủ cho môi trường thật không? | Chờ duyệt |
| Q10 | Có dùng Primer, router, redux-saga như mẫu không? | Chờ duyệt |
| Q12 | Ngưỡng cảnh báo học vụ của trường (đang dùng mặc định QĐ 43/2007 sửa bởi TT 57/2012: TB học kỳ dưới 0,80 kỳ đầu, 1,00 các kỳ sau; TB tích lũy dưới 1,20/1,40/1,60/1,80 theo năm; F tồn đọng quá 24 tín chỉ). Quy chế mới TT 56/2026/TT-BGDĐT giao trường quy định. | Chờ trường xác nhận |
| Q13 | Bảng quy đổi điểm chữ (A 8,5; B 7,0; C 5,5; D 4,0) lấy từ TT 08/2021; cần đối chiếu với TT 56/2026 và quy chế của trường. | Chờ trường xác nhận |
| Q14 | Quy tắc khảo thí đang dùng tạm, chờ trường xác nhận: mỗi lớp một lịch thi cuối kỳ; 4 ca (07:00, 09:30, 13:00, 15:30, mỗi ca 90 phút); thí sinh mỗi phòng tối đa 50% sức chứa; không xếp hai môn cùng ngày, ca cho một sinh viên; một phòng chỉ một lịch thi mỗi ngày, ca; số báo danh theo mã sinh viên; công bố khi mọi sinh viên đã có chỗ. Chưa có: giám thị, điều kiện dự thi, thi lại, phúc khảo. | Chờ trường xác nhận |
| Q15 | Quy tắc học phí đang dùng tạm, chờ trường xác nhận: học phí = tổng tín chỉ đăng ký x đơn giá, trừ miễn giảm (cộng các khoản, tối đa 100%); đơn giá theo ngành và khóa, mặc định 500.000 đ (giá mẫu); chưa tính học phí lớp học lại riêng, phụ phí hay lệ phí; hạn đóng đặt theo học kỳ; quá hạn chỉ hiển thị, chưa có phạt hay khóa đăng ký. | Chờ trường xác nhận |
| Q16 | Chọn cổng thanh toán (VNPay, MoMo...) và cho tài khoản thử nghiệm (mã đơn vị, khóa bí mật) để viết bộ nối thật. Luồng chung và cổng giả lập đã có. | Chờ chọn |
| Q17 | Quy tắc thanh toán trực tuyến đang dùng tạm: mỗi lần trả toàn bộ số còn nợ của một phiếu; giao dịch hết hạn sau 15 phút; chưa có hoàn tiền và đối soát với sao kê của cổng. | Chờ trường xác nhận |
| Q18 | Thông báo: loại nào gửi email, SMS (đang đặt ở `sys_cau_hinh_thong_bao`: học phí quá hạn và lịch thi gửi cả SMS, còn lại chỉ email); nhắc học phí trước hạn 3 ngày; sinh viên có quyền từ chối nhận không; nội dung mẫu. | Chờ trường xác nhận |
| Q19 | Chọn nhà cung cấp SMS (brandname) và máy chủ email (SMTP) của trường. Khi có, thêm một lớp `INguoiGui`. | Chờ chọn |
| Q20 | Quy tắc chặn khi nợ học phí đang dùng tạm, chờ trường xác nhận: chặn khi có phiếu còn nợ từ 100.000 đ và quá hạn từ 7 ngày; chặn đăng ký tín chỉ mới (vẫn hủy được) và tải bảng điểm CSV (xem điểm trên hệ thống không bị chặn); ngoại lệ do Phòng tài chính cấp, tối đa 180 ngày, có nhật ký. Chưa có bảng điểm chính thức có dấu, chưa chặn xét tốt nghiệp. | Chờ trường xác nhận |
| Q21 | Quy tắc tốt nghiệp đang dùng tạm, chờ trường xác nhận: mặc định 120 tín chỉ và 4 năm cho mọi ngành (cần nhập theo từng ngành); điểm TB tích lũy từ 2,00; không còn tín chỉ F; hết nợ học phí; chuẩn đầu ra ngoại ngữ và tin học do Phòng đào tạo tick tay (chưa có module chứng chỉ); xếp loại theo điểm TB tích lũy, hạ một bậc Xuất sắc/Giỏi nếu học lại quá 10% tín chỉ (theo TT 56/2026, cần đối chiếu); đúng hạn = số học kỳ có điểm không quá 2 lần số năm chuẩn. Chưa có: bắt buộc học phần cốt lõi, kỷ luật, chương trình đào tạo, in bằng. | Chờ trường xác nhận |
| Q22 | Chương trình đào tạo: hiện mỗi ngành chỉ có một chương trình đang áp dụng (chưa chia phiên bản theo khóa tuyển sinh); tự chọn chỉ tính theo tổng tín chỉ, chưa có nhóm tự chọn (chọn tối thiểu bao nhiêu trong nhóm nào); học phần thay thế, tương đương chưa có; tiên quyết tính theo điểm đã công bố từ D trở lên, chưa có điều kiện song hành. Cần chương trình đào tạo thật của trường để nhập. | Chờ trường cung cấp |
