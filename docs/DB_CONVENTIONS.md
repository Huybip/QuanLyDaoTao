# Quy ước database

- SQL Server Express; dữ liệu tiếng Việt dùng `NVARCHAR`.
- Script: `Database/Scripts/NNNN_mo_ta.sql`, chạy theo tên file. Không sửa script đã merge.
- Bảng nghiệp vụ: tên tiếng Việt không dấu PascalCase; cột snake_case; bảng hệ thống tiền tố `sys_`.
- PK `id INT IDENTITY(1,1)` (bảng danh mục mã cố định như `sys_vai_tro` dùng `ma`).
- SP: `{TenBang}_insert|update|delete|deletes|select_all|select_by_id|select_changed`, viết bằng `CREATE OR ALTER`.
- Insert trả PK bằng `RETURN`.
- Bảng nghiệp vụ có 5 cột audit, khớp class `modify_infor`:

      is_deleted BIT DEFAULT 0,
      created_time DATETIME DEFAULT GETDATE(),
      created_user_id NVARCHAR(36),
      last_modified_times DATETIME DEFAULT GETDATE(),
      last_modified_user_id NVARCHAR(36)

- Xóa mềm; truy vấn lọc `ISNULL(is_deleted,0)=0`.
- Tiền dùng `DECIMAL(18,2)`, không dùng `FLOAT`.
- Ngoại lệ hiện có: `sys_exception` và `sys_vai_tro` không có cột audit.
