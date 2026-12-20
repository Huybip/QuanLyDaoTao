-- Kiểu bảng dùng cho các SP {table}_deletes (tham số @ids)
IF TYPE_ID(N'dbo.Ids') IS NULL
    CREATE TYPE dbo.Ids AS TABLE (id INT NOT NULL PRIMARY KEY);
