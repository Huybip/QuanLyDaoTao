# Design system frontend

Nguồn: ảnh dashboard admin và `src/index.css`.

## Màu
| Dùng cho | Mã |
|---|---|
| Nền trang | `#f2f5fd` |
| Chữ | `#14244a` |
| Sidebar / mục đang chọn | `#17264a` / `#2a52a8` |
| Viền | `#e3e8f4` |
| Xanh dương, xanh lá, cam, tím | `#2f6bdd`, `#1f9d6b`, `#d98a1f`, `#7450cf` |
| Tăng / giảm | `#178a5a` / `#d33` |

## Bố cục
- Font Segoe UI, 14px; tiêu đề trang 22px, tiêu đề khối 16px.
- Sidebar 235px; bo góc khối 8px; khoảng cách 12–16px.
- Dưới 1100px các khối xếp một cột; dưới 800px lúc mở trang sidebar ẩn.
- Bảng rộng cuộn ngang trong khối.

## Thành phần
Thẻ số liệu (`.the`), khối (`.khoi`), bảng, biểu đồ ECharts, icon Octicons.

## Đổi so với ảnh thiết kế
Thẻ "Tốt nghiệp đúng hạn" thành "Đã tốt nghiệp" (số lượng); bỏ mũi tên tăng giảm; biểu đồ tròn chỉ có Đạt và Không đạt; đường xu hướng thứ hai là tỷ lệ sinh viên bị cảnh báo; khối "Cảnh báo & Dự báo (AI)" thành "Cảnh báo học vụ" (không có dự báo AI). Lý do: chưa có dữ liệu cho các số liệu gốc.

## Khác so với ảnh, chưa làm
Đường xu hướng trong thẻ số liệu, bộ lọc trên từng khối, menu con, số thông báo, avatar, hình trợ lý và nút trò chuyện.

## Quy tắc
Màu hiện viết trực tiếp trong CSS và trang; khi có màn hình thứ hai thì chuyển thành biến CSS.
