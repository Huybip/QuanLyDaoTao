# AGENTS.md – Essoft

Quy tắc bắt buộc. Bối cảnh, trạng thái và CHANGELOG nằm ở `CLAUDE.md`.

## 1. Quy trình
- Đọc `AGENTS.md`, `CLAUDE.md` và code liên quan trước khi sửa.
- Đổi kiến trúc, thư viện, schema, phạm vi hoặc bảo mật: hỏi người phụ trách trước.
- Chỉ làm đúng yêu cầu. Dùng lại cái đã có trước khi viết mới.
- Trước khi báo xong: chạy các lệnh ở mục 6, ghi rõ lệnh nào chưa chạy được.
- Sửa file xong thì thêm một mục CHANGELOG ở đầu `CLAUDE.md`.

## 2. Backend (.NET 8)
- Phụ thuộc một chiều: `WebApi → Service → Repository → Contract → Model/Common`. WebApi tham chiếu Repository chỉ để đăng ký DI.
- Controller kế thừa `BaseController`, chỉ nhận `IServiceWrapper`. Service chỉ truy cập dữ liệu qua wrapper repository.
- Dapper + Stored Procedure. Không EF Core, không SQL inline trong C#.
- CRUD dùng các lớp base. Class trong `Model/Table` trùng tên bảng và tiền tố SP.
- Route `api/{tai-nguyen}`, kebab-case tiếng Việt không dấu. Danh sách phân trang phía server.
- Bật nullable.

## 3. Database (SQL Server Express)
- Thay đổi schema bằng script mới `Database/Scripts/NNNN_mo_ta.sql`. Không sửa script đã merge.
- SP dùng `CREATE OR ALTER`.
- Không commit, không in, không log connection string hay mật khẩu.
- Không dùng dữ liệu thật của sinh viên trong repo hay dữ liệu thử.

## 4. Frontend (React 18 + TypeScript)
- TypeScript strict, không `any`.
- Trang ở `pages/<ten-kebab>/TenPage.tsx`; menu ở `content/menu.ts`; thương hiệu ở `thuong-hieu/`; dữ liệu giả ở `mock/`.
- Khi nối API: gọi qua `api/`, trang không tự `fetch`.

## 5. Nghiệp vụ và bảo mật
- Quyền và phạm vi dữ liệu theo `docs/QUYEN_VA_PHAM_VI.md`. Một tài khoản có thể nhiều vai trò.
- API nghiệp vụ mới phải gắn `[Quyen("MA")]`; thêm mã vào `sys_chuc_nang` bằng migration và icon ở `content/menu.ts`.
- Thao tác quan trọng phải ghi `sys_nhat_ky`.
- Vai trò lấy từ bảng `sys_vai_tro`. Không tự thêm hoặc đổi mã vai trò.
- Phân quyền và lọc phạm vi dữ liệu thực hiện ở backend/SP, không tin phía FE.
- `CONG_THANH_TOAN` và `EMAIL_SMS` là hệ thống ngoài, không có tài khoản đăng nhập. Chưa có đặc tả thì không tích hợp.
- Gợi ý và dự báo AI chỉ để tham khảo, không tự ra quyết định học vụ.

## 6. Kiểm chứng
    dotnet build Essoft.sln -c Release
    dotnet test Essoft.sln
    cd WebApi/ClientApp && npm run build
