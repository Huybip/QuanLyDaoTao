using Contract.Repository.Base;
using Dapper;

namespace Repository.Base;

public class ReadRepository<T> : BaseRepository, IReadRepository<T>
{
    private readonly string _primaryKey;

    public ReadRepository(IDbConnectionQuery dbConnection, string primaryKey = "id") : base(dbConnection)
    {
        _primaryKey = primaryKey;
    }

    public Task<IEnumerable<T>> SelectAllAsync()
    {
        var tableName = typeof(T).Name;
        return _dbConnection.SelectAsync<T>($"{tableName}_select_all");
    }

    public Task<T?> SelectByIdAsync(int id)
    {
        var tableName = typeof(T).Name;
        var param = new DynamicParameters();
        param.Add($"@{_primaryKey}", id);
        return _dbConnection.SelectFirstOrDefaultAsync<T>($"{tableName}_select_by_id", param);
    }

    public Task<IEnumerable<T>> SelectChangedAsync(DateTime fromTime)
    {
        var tableName = typeof(T).Name;
        var param = new DynamicParameters();
        param.Add("@fromTime", fromTime);
        return _dbConnection.SelectAsync<T>($"{tableName}_select_changed", param);
    }
}
