using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/tot-nghiep")]
public class TotNghiepController : BaseController
{
    public TotNghiepController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("xet")]
    [Quyen("TOT_NGHIEP")]
    public async Task<ContentResult> Xet(string? search_key) => OK(await _serviceWrapper.Core.TotNghiep.XetAsync(search_key ?? "", Toi));

    [HttpGet("da-cong-nhan")]
    [Quyen("TOT_NGHIEP")]
    public async Task<ContentResult> DaCongNhan() => OK(await _serviceWrapper.Core.TotNghiep.DaCongNhanAsync(Toi));

    [HttpGet("yeu-cau")]
    [Quyen("TOT_NGHIEP")]
    public async Task<ContentResult> YeuCau() => OK(await _serviceWrapper.Core.TotNghiep.YeuCauAsync(Toi));

    [HttpPost("yeu-cau")]
    [Quyen("TOT_NGHIEP_SUA")]
    public async Task<ContentResult> LuuYeuCau(LuuYeuCauNganh y) =>
        await _serviceWrapper.Core.TotNghiep.LuuYeuCauAsync(y, Toi) > 0 ? OK() : BadRequest("Ngành không hợp lệ hoặc ngoài phạm vi của bạn.");

    [HttpPost("chuan-dau-ra")]
    [Quyen("TOT_NGHIEP_SUA")]
    public async Task<ContentResult> LuuChuanDauRa(LuuChuanDauRa c) =>
        await _serviceWrapper.Core.TotNghiep.LuuChuanDauRaAsync(c, Toi) > 0 ? OK() : BadRequest("Không tìm thấy sinh viên trong phạm vi của bạn.");

    // Điều kiện được xét lại ngay trong database; sinh viên không đủ điều kiện được đếm vào so_bo_qua
    [HttpPost("cong-nhan")]
    [Quyen("TOT_NGHIEP_SUA")]
    public async Task<ContentResult> CongNhan(CongNhanTotNghiep c)
    {
        var kq = await _serviceWrapper.Core.TotNghiep.CongNhanAsync(c, Toi);
        return kq is null || kq.so_cong_nhan < 0 ? BadRequest("Hệ thống đang bận, hãy thử lại.") : OK(kq);
    }
}
