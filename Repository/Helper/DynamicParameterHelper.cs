using System.Data;
using System.Reflection;
using Dapper;
using Model.Base;

namespace Repository.Helper;

public class DynamicParameterHelper
{
    // Giá trị nhỏ nhất của kiểu DATETIME trong SQL Server.
    private static readonly DateTime SqlDateTimeMin = new(1753, 1, 1);

    public static void AddModifyInsertParameters(DynamicParameters param, modify_infor obj)
    {
        param.Add("is_deleted", obj.is_deleted);
        param.Add("created_user_id", obj.created_user_id);
        param.Add("created_time", ToSqlDateTime(obj.created_time), DbType.DateTime);
        param.Add("last_modified_user_id", obj.last_modified_user_id);
        param.Add("last_modified_times", ToSqlDateTime(obj.last_modified_times), DbType.DateTime);
    }

    public static void AddModifyUpdateParameters(DynamicParameters param, modify_infor obj)
    {
        param.Add("last_modified_user_id", obj.last_modified_user_id);
        param.Add("last_modified_times", ToSqlDateTime(obj.last_modified_times), DbType.DateTime);
    }

    /// <summary>
    ///     Convert object về danh sách các parameter để truyền vào stored procedure
    /// </summary>
    public static DynamicParameters ConvertAll(object obj)
    {
        var param = new DynamicParameters();
        foreach (var prop in obj.GetType().GetProperties()) AddParam(param, prop, prop.GetValue(obj));
        return param;
    }

    /// <summary>
    ///     Convert object về danh sách các parameter để truyền vào stored procedure - ngoại trừ các property trong
    ///     tham số withOutParams. Các param ngăn cách bằng dấu ","
    /// </summary>
    public static DynamicParameters ConvertWithOutParams(object obj, string withOutParams)
    {
        var excludedNames = withOutParams.Split(',', StringSplitOptions.TrimEntries);
        var param = new DynamicParameters();
        foreach (var prop in obj.GetType().GetProperties())
            if (!excludedNames.Contains(prop.Name))
                AddParam(param, prop, prop.GetValue(obj));

        return param;
    }

    public static DynamicParameters ConvertWithoutCreationParams(object obj,
        string withOutParams = "is_deleted,created_time,created_user_id")
    {
        return ConvertWithOutParams(obj, withOutParams);
    }

    /// <summary>
    ///     Convert object về danh sách các parameter để truyền vào stored procedure, trong đó property returnField
    ///     được khai báo là ReturnValue (nhận giá trị RETURN của SP, luôn là INT trong SQL Server).
    /// </summary>
    public static DynamicParameters ConvertWithReturnParam(object obj, string returnField = "id",
        string? withoutParams = null)
    {
        var param = new DynamicParameters();
        var withoutParamNames = withoutParams?.Split(',', StringSplitOptions.TrimEntries) ?? Array.Empty<string>();

        foreach (var prop in obj.GetType().GetProperties().Where(x => !withoutParamNames.Contains(x.Name)))
        {
            if (prop.Name == returnField)
                param.Add("@" + prop.Name, null, DbType.Int32, ParameterDirection.ReturnValue);
            else
                AddParam(param, prop, prop.GetValue(obj));
        }

        return param;
    }

    /// <summary>
    ///     DateTime được truyền dạng DATETIME (chuẩn cột thời gian, Q32). Giá trị ngoài miền DATETIME
    ///     (vd DateTime.MinValue của property chưa gán) được truyền NULL để SP dùng GETDATE().
    /// </summary>
    private static void AddParam(DynamicParameters param, PropertyInfo prop, object? value)
    {
        if (prop.PropertyType == typeof(DateTime) || prop.PropertyType == typeof(DateTime?))
            param.Add("@" + prop.Name, ToSqlDateTime((DateTime?)value), DbType.DateTime);
        else
            param.Add("@" + prop.Name, value);
    }

    private static DateTime? ToSqlDateTime(DateTime? value)
    {
        return value >= SqlDateTimeMin ? value : null;
    }
}
