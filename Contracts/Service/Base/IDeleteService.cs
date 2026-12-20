namespace Contract.Service.Base;

public interface IDeleteService<T> : IBaseService
{
    Task<bool> DeleteAsync(int id);
    Task<bool> DeleteManyAsync(List<int> ids);
}