-- Bảng ghi lỗi hệ thống (exception middleware ghi vào qua ExceptionService)
IF OBJECT_ID(N'dbo.sys_exception', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.sys_exception
    (
        id                INT IDENTITY (1, 1) NOT NULL CONSTRAINT PK_sys_exception PRIMARY KEY,
        exception_message NVARCHAR(MAX)       NULL,
        user_name         NVARCHAR(256)       NULL,
        url               NVARCHAR(2048)      NULL,
        created_time      DATETIME2           NOT NULL CONSTRAINT DF_sys_exception_created_time DEFAULT SYSDATETIME()
    );
END
