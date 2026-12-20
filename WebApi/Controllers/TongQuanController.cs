using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json.Linq;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/tong-quan")]
public class TongQuanController : BaseController
{
    public TongQuanController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    [HttpGet]
    [Quyen("TONG_QUAN")]
    public async Task<ContentResult> Lay(string? hoc_ky)
    {
        var json = await _serviceWrapper.Core.TongQuan.LayAsync(hoc_ky, int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!));
        return OK(string.IsNullOrEmpty(json) ? null : JToken.Parse(json));
    }
}
