# Kiến trúc Essoft

## Tầng backend
    WebApi → Service → Repository → Contract → Model / Common

| Project | Vai trò |
|---|---|
| Model | Table, Request, Response, AppSettings |
| Common | Helper thuần |
| Contracts | Interface repository và service |
| Repository | Dapper + Stored Procedure |
| Service | Nghiệp vụ, cache |
| WebApi | Controller, filter, middleware; phục vụ SPA |
| Database | Migration DbUp |
| Tests | Unit và integration test |

## Luồng một request
Controller → `IServiceWrapper` → Service → `IRepositoryWrapper` → Repository → SP.
Lỗi chưa bắt được middleware ghi vào `sys_exception`.

## Thêm một chức năng
1. Ghi hợp đồng vào `FE_HOP_DONG_API.md`.
2. Migration mới: bảng và SP.
3. Model → interface → repository → service → controller; đăng ký vào wrapper.
4. Frontend: `model/` → `api/` → `pages/`; thêm test.

## Frontend
React 18, TypeScript, Vite, ECharts. Chưa có router và state management: menu chuyển trang bằng state trong `App.tsx`.

## Xác thực
Cookie HttpOnly, SameSite=Strict; mọi controller yêu cầu đăng nhập trừ endpoint có `AllowAnonymous`.

## Dữ liệu giả
`Database/Tools/sinh-du-lieu-gia/` (không phải migration), chạy bằng `--sinh-du-lieu-gia`; xem `Database/Tools/README.md`.

## Chưa có
Phân quyền theo vai trò ở API, tích hợp ngoài.
