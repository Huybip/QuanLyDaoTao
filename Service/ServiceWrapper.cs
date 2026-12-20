using Contract.Service;
using Contract.Service.Cache;
using Contract.Service.Core;
using Microsoft.AspNetCore.Http;
using Service.Core;

namespace Service;

public class ServiceWrapper : IServiceWrapper
{
    private readonly IHttpContextAccessor _httpContextAccessor;
    private readonly IServiceProvider _serviceProvider;
    private ICoreServiceWrapper? _coreServiceWrapper;

    public ServiceWrapper(IServiceProvider serviceProvider, IHttpContextAccessor httpContextAccessor,
        ICacheService cacheService, ICacheKeyService cacheKeyService)
    {
        _serviceProvider = serviceProvider;
        _httpContextAccessor = httpContextAccessor;
        Cache = cacheService;
        CacheKey = cacheKeyService;
    }

    IHttpContextAccessor IServiceWrapper.HttpContextAccessor => _httpContextAccessor;

    public ICoreServiceWrapper Core => _coreServiceWrapper ??= new CoreServiceWrapper(_serviceProvider);

    public ICacheService Cache { get; }

    public ICacheKeyService CacheKey { get; }
}
