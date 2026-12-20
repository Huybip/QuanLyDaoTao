# Tích hợp hệ thống ngoài

Chưa code. Chưa chọn nhà cung cấp (Q05, Q06) nên chưa có endpoint, tham số hay cách ký cụ thể.

## Cổng thanh toán
Luồng dự kiến: tạo giao dịch ở backend → chuyển sang cổng → cổng gọi callback máy chủ → cập nhật học phí.

Bắt buộc:
- Số tiền tính ở backend, không lấy từ frontend.
- Kiểm tra chữ ký callback, số tiền và mã đơn.
- Callback lặp lại không được ghi nhận hai lần (mã giao dịch duy nhất).
- Trang quay về của trình duyệt không phải bằng chứng đã trả tiền.
- Đối soát định kỳ các giao dịch treo.

## Email/SMS
Luồng dự kiến: nghiệp vụ tạo yêu cầu gửi → tiến trình nền gửi → ghi kết quả.

Bắt buộc:
- Lỗi gửi không làm hỏng nghiệp vụ chính; thử lại có giới hạn.
- Không gửi mật khẩu hoặc dữ liệu nhạy cảm trong nội dung.
- Môi trường dev không gửi tới người thật.

## Cấu hình
Khóa bí mật đặt bằng biến môi trường, không commit, không ghi log.
