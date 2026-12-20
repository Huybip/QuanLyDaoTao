using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/phan-quyen")]
public class PhanQuyenController : BaseController
{
    public PhanQuyenController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("cua-toi")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.PhanQuyen.CuaToiAsync(Toi));

    [HttpGet]
    [Quyen("PHAN_QUYEN")]
    public async Task<ContentResult> MaTran() => OK(new
    {
        vai_tro = await _serviceWrapper.Core.TaiKhoan.LayVaiTroAsync(),
        chuc_nang = await _serviceWrapper.Core.PhanQuyen.ChucNangAsync(),
        quyen = await _serviceWrapper.Core.PhanQuyen.QuyenAsync()
    });

    [HttpPost]
    [Quyen("PHAN_QUYEN")]
    public async Task<ContentResult> Luu(LuuQuyen q) =>
        await _serviceWrapper.Core.PhanQuyen.LuuAsync(q, Toi) > 0 ? OK() : BadRequest("Vai trò không hợp lệ.");

    [HttpPost("vai-tro")]
    [Quyen("PHAN_QUYEN")]
    public async Task<ContentResult> ThemVaiTro(VaiTroMoi v) =>
        await _serviceWrapper.Core.PhanQuyen.ThemVaiTroAsync(v, Toi) > 0 ? OK() : BadRequest("Mã vai trò đã tồn tại.");
}
