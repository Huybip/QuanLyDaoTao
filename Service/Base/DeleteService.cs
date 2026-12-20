using Contract.Repository.Base;
using Contract.Service.Base;

namespace Service.Base;

public class DeleteService<T> : BaseService, IDeleteService<T>
{
    protected IDeleteRepository<T> _deleteRepository;

    public DeleteService(IServiceProvider serviceProvider, IDeleteRepository<T> deleteRepository) : base(
        serviceProvider)
    {
        _deleteRepository = deleteRepository;
    }

    public Task<bool> DeleteAsync(int id)
    {
        var userId = GetCurrentUserId();
        return _deleteRepository.DeleteAsync(id, userId);
    }

    public Task<bool> DeleteManyAsync(List<int> ids)
    {
        var userId = GetCurrentUserId();
        return _deleteRepository.DeleteManyAsync(ids, userId);
    }
}