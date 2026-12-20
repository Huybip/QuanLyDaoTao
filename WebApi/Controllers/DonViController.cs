using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model.Table;

namespace WebApi.Controllers;

[Route("api/don-vi")]
public class DonViController : BaseController
{
    public DonViController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Phạm vi được lọc trong SP theo người đăng nhập
    [HttpGet]
    [WebApi.Filters.Quyen("DON_VI")]
    public async Task<ContentResult> DanhSach() => OK(await _serviceWrapper.Core.DonVi.LayAsync(Toi));

    [HttpPost]
    [WebApi.Filters.Quyen("DON_VI_SUA")]
    public async Task<ContentResult> Them(DonVi d) => await _serviceWrapper.Core.DonVi.ThemAsync(d, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Mã đơn vị đã tồn tại."),
        _ => BadRequest("Khoa trực thuộc không hợp lệ.")
    };

    [HttpPost("gan")]
    [WebApi.Filters.Quyen("DON_VI_SUA")]
    public async Task<ContentResult> Gan(GanDonVi g)
    {
        await _serviceWrapper.Core.DonVi.GanAsync(g, Toi);
        return OK();
    }

    [HttpGet("/api/nhat-ky")]
    [WebApi.Filters.Quyen("NHAT_KY")]
    public async Task<ContentResult> NhatKy() => OK(await _serviceWrapper.Core.DonVi.LayNhatKyAsync());
}
