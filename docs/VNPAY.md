# Tích hợp VNPay

Essoft hiện tạo yêu cầu thanh toán qua **VNPay Sandbox**. VNPay gửi kết quả máy chủ-máy chủ tới IPN; trang trả về của trình duyệt chỉ đưa người dùng về màn học phí và không được dùng làm bằng chứng đã thanh toán.

## Cấu hình

Lấy mã đơn vị và khóa bí mật từ tài khoản merchant VNPay Sandbox. Đặt các biến môi trường sau trong cùng môi trường chạy WebApi:

```powershell
$env:ESSOFT_VNPAY_TMN_CODE="mã đơn vị"
$env:ESSOFT_VNPAY_HASH_SECRET="khóa bí mật"
$env:ESSOFT_VNPAY_RETURN_URL="https://<ten-mien-cong-khai>/api/thanh-toan/vnpay/return"
dotnet run --project WebApi
```

Không ghi khóa bí mật vào mã nguồn, cấu hình được commit, nhật ký hoặc gửi trong chat. URL trả về phải dùng HTTPS và trỏ tới ứng dụng đang chạy.

Trong trang quản trị merchant, cấu hình IPN URL là:

```text
https://<ten-mien-cong-khai>/api/thanh-toan/ipn/vnpay
```

IPN cần truy cập được từ máy chủ VNPay; `localhost` không dùng được nếu không có tunnel HTTPS công khai. WebApi chỉ sử dụng endpoint thanh toán Sandbox `https://sandbox.vnpayment.vn/paymentv2/vpcpay.html`; giao dịch production chưa được bật.

Nếu thiếu cấu hình, giao diện không hiển thị nút VNPay. Cổng giả lập vẫn chỉ hoạt động trong môi trường Development khi có `ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT`.

## Vòng đời và giới hạn hiện tại

- Mỗi yêu cầu tạo hoặc tái sử dụng giao dịch VNPay đang chờ của phiếu; thời hạn là 15 phút theo luồng giao dịch hiện có.
- IPN GET xác thực HMAC-SHA512, mã merchant, loại tiền VND và số tiền trước khi gọi thủ tục xác nhận dùng chung. Gửi lại cùng kết quả không ghi thanh toán lần hai.
- Return URL chỉ xác thực chữ ký rồi chuyển người dùng về ứng dụng. Trang học phí tải lại dữ liệu từ backend; nó không tin trạng thái trên URL.
- Mã VNPay `07` là giao dịch bị nghi ngờ dù có thể đã trừ tiền. Essoft không tự ghi nhận hoặc đánh dấu thất bại trường hợp này; giao dịch cần được kiểm tra thủ công trên merchant portal. Chưa có quy trình hoàn tiền/đối soát theo Q17.
- Trước khi chuyển production cần tài khoản merchant, cấu hình endpoint production, kiểm thử IPN công khai và xác nhận các quy tắc thanh toán của trường.

Tài liệu VNPay: [PAY - Thanh toán](https://sandbox.vnpayment.vn/apis/docs/thanh-toan-pay/pay.html), [Bảng mã lỗi](https://sandbox.vnpayment.vn/apis/docs/bang-ma-loi/).
