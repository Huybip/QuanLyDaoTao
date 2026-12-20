using Contract.Repository.Base;
using Contract.Service.Base;

namespace Service.Base;

/// <summary>
///     Service CRUD chuẩn. Lớp con gán _repositoryBase trong constructor, ví dụ:
///     <c>_repositoryBase = _repositoryWrapper.Core.Exception;</c>
/// </summary>
public class CRUDService<T> : BaseService, ICRUDService<T>
{
    private ICreateService<T>? _createService;
    private IDeleteService<T>? _deleteService;
    private IReadService<T>? _readService;
    protected ICRUDRepository<T> _repositoryBase = null!;
    private IUpdateService<T>? _updateService;

    public CRUDService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<bool> DeleteAsync(int id)
    {
        _deleteService ??= new DeleteService<T>(_serviceProvider, _repositoryBase);
        return _deleteService.DeleteAsync(id);
    }

    public Task<bool> DeleteManyAsync(List<int> ids)
    {
        _deleteService ??= new DeleteService<T>(_serviceProvider, _repositoryBase);
        return _deleteService.DeleteManyAsync(ids);
    }

    public Task<int> InsertAsync(T obj)
    {
        _createService ??= new CreateService<T>(_serviceProvider, _repositoryBase);
        return _createService.InsertAsync(obj);
    }

    public Task<IEnumerable<T>> SelectAllAsync()
    {
        _readService ??= new ReadService<T>(_serviceProvider, _repositoryBase);
        return _readService.SelectAllAsync();
    }

    public Task<T?> SelectByIdAsync(int id)
    {
        _readService ??= new ReadService<T>(_serviceProvider, _repositoryBase);
        return _readService.SelectByIdAsync(id);
    }

    public Task<bool> UpdateAsync(T obj)
    {
        _updateService ??= new UpdateService<T>(_serviceProvider, _repositoryBase);
        return _updateService.UpdateAsync(obj);
    }
}
