using System.Security.Claims;
using Contract.Repository;
using Contract.Service;
using Contract.Service.Base;
using Microsoft.Extensions.DependencyInjection;

namespace Service.Base;

public class BaseService : IBaseService
{
    protected IRepositoryWrapper _repositoryWrapper;
    protected IServiceProvider _serviceProvider;
    protected IServiceWrapper _serviceWrapper;

    /// <summary>
    ///     Dùng thẳng IServiceProvider được inject (scope của request hoặc root nếu service là singleton),
    ///     không tự CreateScope() vì scope tạo ra sẽ không bao giờ được dispose.
    /// </summary>
    public BaseService(IServiceProvider serviceProvider)
    {
        //không được get thằng service nào mà nó lại kế thừa BaseService vì sẽ dẫn đến lỗi Stack Overflow
        _serviceProvider = serviceProvider;
        _serviceWrapper = serviceProvider.GetRequiredService<IServiceWrapper>();
        _repositoryWrapper = serviceProvider.GetRequiredService<IRepositoryWrapper>();
    }

    /// <summary>
    ///     Id người dùng hiện tại. Chưa có đăng nhập ở phase 0 nên trả về chuỗi rỗng nếu không có claim.
    /// </summary>
    public string GetCurrentUserId()
    {
        var user = _serviceWrapper.HttpContextAccessor.HttpContext?.User;
        return user?.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? string.Empty;
    }
}
