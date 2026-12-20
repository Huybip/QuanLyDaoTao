using Contract.Repository.Base;
using Repository.Helper;

namespace Repository.Base;

public class UpdateRepository<T> : BaseRepository, IUpdateRepository<T>
{
    private readonly string _primaryKey;

    public UpdateRepository(IDbConnectionQuery dbConnection, string primaryKey = "id") : base(dbConnection)
    {
        _primaryKey = primaryKey;
    }

    public Task<bool> UpdateAsync(T obj)
    {
        var tableName = typeof(T).Name;
        ArgumentNullException.ThrowIfNull(obj);
        var param = DynamicParameterHelper.ConvertWithoutCreationParams(obj);
        return _dbConnection.ExecuteAsync($"{tableName}_update", param);
    }
}
