using Contract.Service.Cache;
using Contract.Service.Core;
using Microsoft.AspNetCore.Http;

namespace Contract.Service;

public interface IServiceWrapper
{
    ICoreServiceWrapper Core { get; }
    ICacheService Cache { get; }
    ICacheKeyService CacheKey { get; }
    IHttpContextAccessor HttpContextAccessor { get; }
}
