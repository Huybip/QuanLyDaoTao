using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

public class GiangVienController : BaseController
{
    public GiangVienController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("api/giang-vien")]
    [Quyen("GIANG_VIEN")]
    public async Task<ContentResult> DanhSach(string? search_key, string? hoc_ky) => OK(await _serviceWrapper.Core.GiangVien.DanhSachAsync(search_key ?? "", hoc_ky, Toi));

    [HttpGet("api/giang-vien/lua-chon")]
    [Quyen("GIANG_VIEN_SUA")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.GiangVien.LuaChonAsync(Toi));

    [HttpPost("api/giang-vien")]
    [Quyen("GIANG_VIEN_SUA")]
    public async Task<ContentResult> Luu(LuuGiangVien g) => await _serviceWrapper.Core.GiangVien.LuuAsync(g, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Mã đã tồn tại hoặc tài khoản này đã có hồ sơ."),
        _ => BadRequest("Dữ liệu không hợp lệ hoặc ngoài phạm vi của bạn.")
    };

    // Giảng viên chỉ xem hồ sơ của chính mình
    [HttpGet("api/giang-vien/cua-toi")]
    [Quyen("HO_SO")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.GiangVien.CuaToiAsync(Toi));
}
