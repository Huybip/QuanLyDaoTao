using System.Globalization;

namespace Service.Utils;

/// <summary>Ghi dòng CSV an toàn: ô bắt đầu bằng = + - @ được thêm dấu nháy để Excel không chạy như công thức.</summary>
public static class CsvAnToan
{
    public static string Dong(params object?[] o) => string.Join(',', o.Select(Cell));

    private static string Cell(object? v)
    {
        var s = v is IFormattable f ? f.ToString(null, CultureInfo.InvariantCulture) : v?.ToString() ?? "";
        if (s.Length > 0 && "=+-@\t\r".Contains(s[0])) s = "'" + s;
        return $"\"{s.Replace("\"", "\"\"")}\"";
    }
}
