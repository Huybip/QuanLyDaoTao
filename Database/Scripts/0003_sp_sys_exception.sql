-- Tham số insert khớp các property của class Model.Table.sys_exception (trừ PK id, nhận qua RETURN)
CREATE OR ALTER PROCEDURE dbo.sys_exception_insert
    @exception_message NVARCHAR(MAX)  = NULL,
    @user_name         NVARCHAR(256)  = NULL,
    @url               NVARCHAR(2048) = NULL,
    @created_time      DATETIME2      = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.sys_exception (exception_message, user_name, url, created_time)
    VALUES (@exception_message, @user_name, @url,
            CASE WHEN @created_time IS NULL OR @created_time < '19000101' THEN SYSDATETIME() ELSE @created_time END);

    RETURN CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE OR ALTER PROCEDURE dbo.sys_exception_select_all
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, exception_message, user_name, url, created_time
    FROM dbo.sys_exception
    ORDER BY id DESC;
END
GO
