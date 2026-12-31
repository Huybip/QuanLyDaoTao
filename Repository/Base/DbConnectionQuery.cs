using System.Data;
using Contract.Repository.Base;
using Dapper;
using Microsoft.Data.SqlClient;
using Model.Static;

namespace Repository.Base;

/// <summary>
///     Singleton. Mỗi lệnh mở 1 SqlConnection mới và dispose ngay sau khi xong (connection pooling do SqlClient lo).
/// </summary>
public class DbConnectionQuery : IDbConnectionQuery
{
    public async Task<bool> ExecuteAsync(string StoreProcedureName, DynamicParameters param,
        string ConnectionName = "DefaultConnection")
    {
        await using var connection = CreateConnection(ConnectionName);
        await connection.ExecuteAsync(StoreProcedureName, param, commandType: CommandType.StoredProcedure);
        return true;
    }

    public async Task<int> ExecuteScalarAsync(string StoreProcedureName, DynamicParameters param,
        string returnValueParamName, string ConnectionName = "DefaultConnection")
    {
        await using var connection = CreateConnection(ConnectionName);
        await connection.ExecuteAsync(StoreProcedureName, param, commandType: CommandType.StoredProcedure);
        // RETURN của SQL Server luôn là INT; đọc dạng object rồi convert để không lỗi cast khi DbType khai báo khác.
        var value = param.Get<object?>(returnValueParamName);
        return value == null || value == DBNull.Value ? 0 : Convert.ToInt32(value);
    }

    public Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, string ConnectionName = "DefaultConnection")
    {
        return SelectAsync<T>(StoreProcedureName, null, ConnectionName);
    }

    public async Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, DynamicParameters? param,
        string ConnectionName = "DefaultConnection")
    {
        await using var connection = CreateConnection(ConnectionName);
        return await connection.QueryAsync<T>(StoreProcedureName, param, commandType: CommandType.StoredProcedure);
    }

    public async Task<IEnumerable<T>> SelectAsync<T>(string StoreProcedureName, DynamicParameters? param,
        int commandTimeoutSeconds, string ConnectionName = "DefaultConnection")
    {
        if (commandTimeoutSeconds <= 0) throw new ArgumentOutOfRangeException(nameof(commandTimeoutSeconds));

        await using var connection = CreateConnection(ConnectionName);
        return await connection.QueryAsync<T>(StoreProcedureName, param, commandType: CommandType.StoredProcedure,
            commandTimeout: commandTimeoutSeconds);
    }

    public Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName,
        string ConnectionName = "DefaultConnection")
    {
        return SelectFirstOrDefaultAsync<T>(StoreProcedureName, null, ConnectionName);
    }

    public async Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName, DynamicParameters? param,
        string ConnectionName = "DefaultConnection")
    {
        await using var connection = CreateConnection(ConnectionName);
        return await connection.QueryFirstOrDefaultAsync<T>(StoreProcedureName, param,
            commandType: CommandType.StoredProcedure);
    }

    public async Task<T?> SelectFirstOrDefaultAsync<T>(string StoreProcedureName, DynamicParameters? param,
        int commandTimeoutSeconds, string ConnectionName = "DefaultConnection")
    {
        if (commandTimeoutSeconds <= 0) throw new ArgumentOutOfRangeException(nameof(commandTimeoutSeconds));

        await using var connection = CreateConnection(ConnectionName);
        return await connection.QueryFirstOrDefaultAsync<T>(StoreProcedureName, param,
            commandType: CommandType.StoredProcedure, commandTimeout: commandTimeoutSeconds);
    }

    private static SqlConnection CreateConnection(string ConnectionName)
    {
        if (!AppSettings.DbConnections.TryGetValue(ConnectionName, out var connectionString) ||
            string.IsNullOrWhiteSpace(connectionString))
            throw new InvalidOperationException($"Chưa cấu hình connection string '{ConnectionName}'.");
        return new SqlConnection(connectionString);
    }
}
