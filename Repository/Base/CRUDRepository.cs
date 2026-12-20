using Contract.Repository.Base;

namespace Repository.Base;

/// <summary>
///     CRUD chuẩn theo quy ước: tên class Table = tên bảng = tiền tố stored procedure.
/// </summary>
public class CRUDRepository<T> : BaseRepository, ICRUDRepository<T>
{
    private readonly ICreateRepository<T> _createRepository;
    private readonly IDeleteRepository<T> _deleteRepository;
    private readonly IReadRepository<T> _readRepository;
    private readonly IUpdateRepository<T> _updateRepository;
    protected readonly string _primaryKey;

    public CRUDRepository(IDbConnectionQuery dbConnection, string primaryKey = "id") : base(dbConnection)
    {
        _primaryKey = primaryKey;
        _createRepository = new CreateRepository<T>(dbConnection, primaryKey);
        _readRepository = new ReadRepository<T>(dbConnection, primaryKey);
        _updateRepository = new UpdateRepository<T>(dbConnection, primaryKey);
        _deleteRepository = new DeleteRepository<T>(dbConnection, primaryKey);
    }

    public virtual Task<bool> DeleteAsync(int id, string userId)
    {
        return _deleteRepository.DeleteAsync(id, userId);
    }

    public virtual Task<bool> DeleteManyAsync(List<int> ids, string userId)
    {
        return _deleteRepository.DeleteManyAsync(ids, userId);
    }

    public virtual Task<int> InsertAsync(T obj)
    {
        return _createRepository.InsertAsync(obj);
    }

    public virtual Task<IEnumerable<T>> SelectAllAsync()
    {
        return _readRepository.SelectAllAsync();
    }

    public virtual Task<T?> SelectByIdAsync(int id)
    {
        return _readRepository.SelectByIdAsync(id);
    }

    public virtual Task<IEnumerable<T>> SelectChangedAsync(DateTime fromTime)
    {
        return _readRepository.SelectChangedAsync(fromTime);
    }

    public virtual Task<bool> UpdateAsync(T obj)
    {
        return _updateRepository.UpdateAsync(obj);
    }
}
