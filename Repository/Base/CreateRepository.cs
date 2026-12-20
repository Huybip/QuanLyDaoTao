using Contract.Repository.Base;
using Repository.Helper;

namespace Repository.Base;

public class CreateRepository<T> : BaseRepository, ICreateRepository<T>
{
    private readonly string _primaryKey;

    public CreateRepository(IDbConnectionQuery dbConnection, string primaryKey = "id") : base(dbConnection)
    {
        _primaryKey = primaryKey;
    }

    /// <summary>
    ///     Gọi SP {table}_insert, trả về PK lấy từ RETURN SCOPE_IDENTITY() của SP.
    /// </summary>
    public Task<int> InsertAsync(T obj)
    {
        var tableName = typeof(T).Name;
        ArgumentNullException.ThrowIfNull(obj);
        var param = DynamicParameterHelper.ConvertWithReturnParam(obj, _primaryKey);
        return _dbConnection.ExecuteScalarAsync($"{tableName}_insert", param, _primaryKey);
    }
}
