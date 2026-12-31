using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json.Linq;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/bao-cao")]
public class BaoCaoController : BaseController
{
    public BaoCaoController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    [HttpGet]
    [Quyen("BAO_CAO")]
    public async Task<ContentResult> Lay(string? hoc_ky)
    {
        var json = await _serviceWrapper.Core.BaoCao.LayAsync(hoc_ky, int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!));
        return OK(string.IsNullOrEmpty(json) ? null : JToken.Parse(json));
    }
}
