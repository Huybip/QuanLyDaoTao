using Contract.Service;
using Microsoft.AspNetCore.Mvc;

namespace WebApi.Controllers;

[Route("api/system")]
public class SystemController : BaseController
{
    private readonly IWebHostEnvironment _environment;

    public SystemController(IServiceWrapper serviceWrapper, IWebHostEnvironment environment) : base(serviceWrapper)
    {
        _environment = environment;
    }

    /// <summary>Trạng thái hệ thống. Luôn trả 200; DB lỗi thì data.db = "error".</summary>
    [Microsoft.AspNetCore.Authorization.AllowAnonymous]
    [HttpGet("health")]
    public async Task<ContentResult> Health()
    {
        return OK(await _serviceWrapper.Core.System.GetHealthAsync());
    }

    /// <summary>Chỉ dùng ở Development để kiểm tra exception middleware ghi vào sys_exception.</summary>
    [Microsoft.AspNetCore.Authorization.AllowAnonymous]
    [HttpGet("throw")]
    public IActionResult Throw()
    {
        if (!_environment.IsDevelopment()) return NotFound();
        throw new InvalidOperationException("Test exception middleware (GET api/system/throw).");
    }
}
