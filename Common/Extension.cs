using System.Data;
using static Dapper.SqlMapper;

namespace Common;

public static class Extension
{
    public static string ConvertToString(this object? input)
    {
        return input?.ToString() ?? string.Empty;
    }

    public static object? GetPropValue(this object? src, string propName)
    {
        return src?.GetType().GetProperty(propName)?.GetValue(src, null);
    }

    public static void SetPropValue(this object? src, string propName, object? value)
    {
        var property = src?.GetType().GetProperty(propName);
        if (property != null && property.CanWrite)
            property.SetValue(src, value);
        else
            throw new ArgumentException($"Property '{propName}' not found or not writeable.");
    }

    public static DataTable ConvertToDataTable(this IEnumerable<int> data)
    {
        var table = new DataTable();
        table.Columns.Add("id", typeof(int));
        foreach (var item in data) table.Rows.Add(item);
        return table;
    }

    /// <summary>
    ///     Chuyển danh sách id sang table-valued parameter kiểu dbo.Ids (dùng cho các SP {table}_deletes)
    /// </summary>
    public static ICustomQueryParameter ConvertToTableValuedParameter(this IEnumerable<int> source,
        string typeName = "dbo.Ids")
    {
        return source.ConvertToDataTable().AsTableValuedParameter(typeName);
    }
}
