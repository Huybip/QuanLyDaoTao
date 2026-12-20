using Contract.Repository;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Repository.Base;
using Repository.Core;

namespace Repository;

public class RepositoryWrapper : BaseRepository, IRepositoryWrapper
{
    private ICoreRepositoryWrapper? _coreRepositoryWrapper;

    public RepositoryWrapper(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public ICoreRepositoryWrapper Core => _coreRepositoryWrapper ??= new CoreRepositoryWrapper(_dbConnection);
}
