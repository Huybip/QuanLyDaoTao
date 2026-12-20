using Contract.Repository.Base;
using Contract.Repository.Core;
using Model.Response.System;
using Repository.Base;

namespace Repository.Core;

public class SystemRepository : BaseRepository, ISystemRepository
{
    public SystemRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<DbHealthCheckResult?> HealthCheckAsync()
    {
        return _dbConnection.SelectFirstOrDefaultAsync<DbHealthCheckResult>("sys_health_check");
    }
}
