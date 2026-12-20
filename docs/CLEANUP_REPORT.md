# Báo cáo dọn dẹp khi tạo Essoft từ dự án mẫu (2026-12-17)

## Giữ lại
Common, Contracts, Model, Repository, Service, WebApi (backend), Tests, Database (migration 0001–0004), `global.json`.

## Bỏ
- Migration nghiệp vụ cố vấn học tập 0005–0014 và các file SQL sinh dữ liệu giả.
- Toàn bộ frontend mẫu (thay bằng dashboard mới).
- Tài liệu `docs/` của mẫu (riêng `docs/database/` được chép lại để tham khảo).

## Đổi
Tên solution và database thành Essoft; thêm migration `0005_vai_tro.sql`.

## Còn sót, chưa dọn
- `Database/DuLieuGia.cs` và các tham số dữ liệu giả nay đã có file SQL (xem `Database/Tools/README.md`).
- Chú thích trong code còn nhắc mã quyết định của dự án mẫu (Q.., F..).
