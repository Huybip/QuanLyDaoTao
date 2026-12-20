using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/hoc-vu")]
public class HocVuController : BaseController
{
    public HocVuController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Chỉ tính trên điểm đã được phê duyệt công bố; sinh viên chỉ xem được của chính mình
    [HttpGet("cua-toi")]
    [Quyen("KET_QUA")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.HocVu.CuaToiAsync(Toi));

    [HttpGet("hoc-ky")]
    [Quyen("CANH_BAO")]
    public async Task<ContentResult> HocKy() => OK(await _serviceWrapper.Core.HocVu.HocKyAsync());

    [HttpGet("canh-bao")]
    [Quyen("CANH_BAO")]
    public async Task<ContentResult> CanhBao(string? hoc_ky) => OK(await _serviceWrapper.Core.HocVu.CanhBaoAsync(hoc_ky, Toi));
}
