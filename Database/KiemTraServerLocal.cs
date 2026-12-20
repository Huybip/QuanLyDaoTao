using Microsoft.Data.SqlClient;

namespace Database;

/// <summary>
///     Nhận diện server SQL là máy local (Q47): <c>localhost</c>, <c>127.0.0.1</c>, <c>.</c>, <c>(local)</c>,
///     <c>(localdb)\...</c>
///     (không phân biệt hoa thường; bỏ tiền tố giao thức <c>tcp:</c>/<c>np:</c>/<c>lpc:</c>, phần <c>,port</c> và
///     <c>\instance</c> khi so). Chỉ đọc connection string, không kết nối.
/// </summary>
public static class KiemTraServerLocal
{
    private static readonly string[] TienToGiaoThuc = ["tcp:", "np:", "lpc:"];
    private static readonly string[] MayLocal = ["localhost", "127.0.0.1", ".", "(local)"];

    /// <summary>
    ///     True nếu Data Source của connection string là máy local. Connection string không hợp lệ → false.
    /// </summary>
    public static bool LaServerLocal(string? connectionString)
    {
        if (string.IsNullOrWhiteSpace(connectionString)) return false;
        try
        {
            return LaDataSourceLocal(new SqlConnectionStringBuilder(connectionString).DataSource);
        }
        catch (Exception ex) when (ex is ArgumentException or FormatException or KeyNotFoundException)
        {
            return false;
        }
    }

    public static bool LaDataSourceLocal(string? dataSource)
    {
        if (string.IsNullOrWhiteSpace(dataSource)) return false;
        var ds = dataSource.Trim();

        foreach (var tienTo in TienToGiaoThuc)
            if (ds.StartsWith(tienTo, StringComparison.OrdinalIgnoreCase))
            {
                ds = ds[tienTo.Length..].Trim();
                break;
            }

        if (ds.StartsWith(@"(localdb)\", StringComparison.OrdinalIgnoreCase)) return true;

        var may = ds.Split(',')[0].Split('\\')[0].Trim();
        return MayLocal.Any(x => string.Equals(x, may, StringComparison.OrdinalIgnoreCase));
    }
}
