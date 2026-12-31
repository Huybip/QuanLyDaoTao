using Dapper;

namespace Contract.Repository.Base;

/// <summary>
///     Bọc Dapper, chỉ thực thi Stored Procedure. Connection lấy theo tên trong AppSettings.DbConnections.
/// </summary>
public interface IDbConnectionQuery
{
    Task<bool> ExecuteAsync(string StoreProcedureName, DynamicParameters param,
        string ConnectionName = "DefaultConnection");

    /// <summary>
    ///     Thực thi SP và trả về giá trị RETURN của SP (thường là PK vừa insert: RETURN SCOPE_IDENTITY()).
    /// </summary>
    Task<int> ExecuteScalarAsync(string StoreProcedureName, DynamicParameters param, string returnValueParamName,
        string ConnectionName = "DefaultConnection");

    Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, string ConnectionName = "DefaultConnection");

    Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, DynamicParameters? param,
        string ConnectionName = "DefaultConnection");

    Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, DynamicParameters? param,
        int commandTimeoutSeconds, string ConnectionName = "DefaultConnection");

    Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName, string ConnectionName = "DefaultConnection");

    Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName, DynamicParameters? param,
        string ConnectionName = "DefaultConnection");

    Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName, DynamicParameters? param,
        int commandTimeoutSeconds, string ConnectionName = "DefaultConnection");
}
