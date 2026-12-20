using Contract.Repository.Base;

namespace Repository.Base;

public class BaseRepository : IBaseRepository
{
    protected IDbConnectionQuery _dbConnection;

    public BaseRepository(IDbConnectionQuery dbConnection)
    {
        _dbConnection = dbConnection;
    }
}
