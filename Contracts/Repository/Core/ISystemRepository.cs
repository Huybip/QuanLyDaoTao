using Contract.Repository.Base;
using Model.Response.System;

namespace Contract.Repository.Core;

public interface ISystemRepository : IBaseRepository
{
    Task<DbHealthCheckResult?> HealthCheckAsync();
}
