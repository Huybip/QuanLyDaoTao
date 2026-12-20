using Contract.Repository.Base;
using Contract.Repository.Core;

namespace Contract.Repository;

public interface IRepositoryWrapper : IBaseRepository
{
    ICoreRepositoryWrapper Core { get; }
}
