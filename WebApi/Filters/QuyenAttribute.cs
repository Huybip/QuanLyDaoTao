using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace WebApi.Filters;

/// <summary>Chặn API nếu người đăng nhập không được cấp chức năng này (đọc từ DB mỗi request).</summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
public sealed class QuyenAttribute : Attribute, IAsyncAuthorizationFilter
{
    private readonly string _ma;

    public QuyenAttribute(string ma) => _ma = ma;

    public async Task OnAuthorizationAsync(AuthorizationFilterContext context)
    {
        if (!int.TryParse(context.HttpContext.User.FindFirstValue(ClaimTypes.NameIdentifier), out var id))
        {
            context.Result = new UnauthorizedResult();
            return;
        }

        var service = context.HttpContext.RequestServices.GetRequiredService<IServiceWrapper>();
        var quyen = await service.Core.PhanQuyen.CuaToiAsync(id);
        if (quyen.All(q => q.ma != _ma)) context.Result = new StatusCodeResult(403);
    }
}
