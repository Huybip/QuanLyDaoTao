using Common;
using Contract.Repository.Base;
using Dapper;

namespace Repository.Base;

public class DeleteRepository<T> : BaseRepository, IDeleteRepository<T>
{
    private readonly string _primaryKey;

    public DeleteRepository(IDbConnectionQuery dbConnection, string primaryKey = "id") : base(dbConnection)
    {
        _primaryKey = primaryKey;
    }

    /// <summary>Gọi SP {table}_delete (soft delete) với @{pk}, @user_id.</summary>
    public Task<bool> DeleteAsync(int id, string userId)
    {
        var tableName = typeof(T).Name;
        var param = new DynamicParameters();
        param.Add($"@{_primaryKey}", id);
        param.Add("@user_id", userId);
        return _dbConnection.ExecuteAsync($"{tableName}_delete", param);
    }

    /// <summary>Gọi SP {table}_deletes với @ids kiểu dbo.Ids, @user_id.</summary>
    public Task<bool> DeleteManyAsync(List<int> ids, string userId)
    {
        var tableName = typeof(T).Name;
        var param = new DynamicParameters();
        param.Add("@ids", ids.ConvertToTableValuedParameter());
        param.Add("@user_id", userId);
        return _dbConnection.ExecuteAsync($"{tableName}_deletes", param);
    }
}
