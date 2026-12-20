using Database;
using Microsoft.Data.SqlClient;

namespace Repository.IntegrationTests;

/// <summary>
///     Fact chỉ chạy khi DB test hợp lệ theo Q47, ngược lại Skip toàn bộ test tích hợp kèm lý do.
/// </summary>
public sealed class DbFactAttribute : FactAttribute
{
    public const string ConnectionEnvName = "TEST_DB_CONNECTION";

    public DbFactAttribute()
    {
        if (DieuKienDbTest.LyDoSkip is { } lyDo) Skip = lyDo;
    }
}

/// <summary>
///     Điều kiện chạy test tích hợp (Q47), tính một lần cho cả lần chạy test:
///     - server trong <see cref="DbFactAttribute.ConnectionEnvName" /> là máy local → được tạo DB test nếu chưa có;
///     - server khác → KHÔNG tạo/xóa DB; chỉ chạy khi tên DB kết thúc bằng <c>_test</c> và DB đã tồn tại;
///     - còn lại → Skip. Lý do Skip không chứa connection string.
/// </summary>
public static class DieuKienDbTest
{
    private static readonly Lazy<string?> LyDo = new(TinhLyDoSkip);

    public static string? ConnectionString => Environment.GetEnvironmentVariable(DbFactAttribute.ConnectionEnvName);

    /// <summary>Null = được chạy test tích hợp.</summary>
    public static string? LyDoSkip => LyDo.Value;

    public static bool DuocTaoDb => KiemTraServerLocal.LaServerLocal(ConnectionString);

    private static string? TinhLyDoSkip()
    {
        var connectionString = ConnectionString;
        if (string.IsNullOrWhiteSpace(connectionString))
            return $"Chưa đặt biến môi trường {DbFactAttribute.ConnectionEnvName}.";

        string tenDb;
        try
        {
            tenDb = new SqlConnectionStringBuilder(connectionString).InitialCatalog;
        }
        catch (Exception ex) when (ex is ArgumentException or FormatException or KeyNotFoundException)
        {
            return $"{DbFactAttribute.ConnectionEnvName} không hợp lệ.";
        }

        if (string.IsNullOrWhiteSpace(tenDb))
            return $"{DbFactAttribute.ConnectionEnvName} không có tên DB.";

        if (KiemTraServerLocal.LaServerLocal(connectionString)) return null;

        if (!tenDb.Trim().EndsWith("_test", StringComparison.OrdinalIgnoreCase))
            return "Server test không phải máy local: tên DB test phải kết thúc bằng _test (Q47). Bỏ qua test tích hợp.";

        try
        {
            // Kết nối thẳng vào DB test (không qua master): DB chưa tồn tại thì lỗi đăng nhập/mở DB.
            using var connection = new SqlConnection(connectionString);
            connection.Open();
            return null;
        }
        catch (SqlException ex)
        {
            return $"Server test không phải máy local và không mở được DB test (mã {ex.Number}); không tạo DB (Q47). Bỏ qua test tích hợp.";
        }
    }
}
