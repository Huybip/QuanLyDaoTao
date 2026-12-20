# Essoft – Hệ thống quản lý đào tạo

Đang ở giai đoạn khung: dashboard admin dùng số liệu giả, đã có đăng nhập.

## Yêu cầu
- .NET SDK 8
- Node.js 20.19 trở lên (hoặc 22.12 trở lên)
- SQL Server Express

## Chạy trên Windows (PowerShell, tại thư mục gốc)
Tin cậy chứng chỉ HTTPS (một lần):

    dotnet dev-certs https --trust

Tạo database và chạy migration:

    $env:DB_CONNECTION="Server=.\SQLEXPRESS;Database=Essoft;Trusted_Connection=True;TrustServerCertificate=True"
    $env:DB_TEN_MONG_DOI="Essoft"
    dotnet run --project Database -- --tao-db

Tạo tài khoản `admin` lần đầu (đặt trước khi chạy backend, tối thiểu 12 ký tự):

    $env:ESSOFT_ADMIN_PASSWORD="<mật khẩu của bạn>"

Backend (https://localhost:5001):

    copy WebApi\appsettings.Development.example.json WebApi\appsettings.Development.json
    dotnet run --project WebApi

Frontend (http://localhost:5173), mở cửa sổ khác:

    cd WebApi\ClientApp
    npm install
    npm run dev

Kiểm tra backend: mở https://localhost:5001/api/system/health

## Dữ liệu giả để chạy thử
Sau khi chạy migration, trên database còn trống ở các bảng nghiệp vụ:

    dotnet run --project Database -- --sinh-du-lieu-gia
    dotnet run --project Database -- --kiem-tra-du-lieu-gia

Tài khoản demo và quy tắc: `Database/Tools/README.md`.

## Thanh toán trực tuyến (cổng giả lập để thử)
Chỉ bật khi chạy ở môi trường Development và có bí mật từ 32 ký tự (đặt trước khi chạy backend):

    $env:ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT='<chuỗi ngẫu nhiên từ 32 ký tự>'

Không đặt thì sinh viên không có nút thanh toán trực tuyến hoạt động. Cổng thật (VNPay, MoMo...) cần viết thêm bộ nối, xem `docs/FE_HOP_DONG_API.md`.

## Thông báo email (tùy chọn)
Thông báo luôn được đưa vào hàng đợi (màn **Thông báo** của Quản trị viên). Để gửi email thật, đặt trước khi chạy backend:

    $env:ESSOFT_SMTP_HOST='smtp.example.com'; $env:ESSOFT_SMTP_FROM='no-reply@truong.edu.vn'
    $env:ESSOFT_SMTP_USER='...'; $env:ESSOFT_SMTP_PASSWORD='...'   # nếu máy chủ yêu cầu; thêm ESSOFT_SMTP_PORT, ESSOFT_SMTP_SSL=false khi cần
    $env:ESSOFT_THONG_BAO_TU_DONG='1'                              # tự quét và gửi; bỏ dòng này thì chỉ gửi khi bấm nút trong màn Thông báo

SMS chưa có nhà cung cấp nên thông báo SMS nằm trong hàng đợi. Dữ liệu giả dùng email `.test` nên không gửi nhầm cho người thật.

## Test
    dotnet test Essoft.sln

Test tích hợp chỉ chạy khi có biến `TEST_DB_CONNECTION` trỏ tới database có tên kết thúc bằng `_test`.

## Build production
    cd WebApi\ClientApp
    npm run build
    cd ..\..
    dotnet publish WebApi -c Release -o out

## Cấu trúc
    Common, Contracts, Model, Repository, Service   các tầng backend
    WebApi/              API
    WebApi/ClientApp/    giao diện React
    Database/            migration (Scripts/)
    Tests/               test backend

Quy tắc làm việc: `AGENTS.md`. Bối cảnh và trạng thái: `CLAUDE.md`.

Tài liệu: thư mục `docs/`.
