using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

public class SinhVienController : BaseController
{
    public SinhVienController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private ContentResult KetQua(int kq) => kq switch
    {
        > 0 => OK(),
        -1 => BadRequest("Mã đã tồn tại hoặc tài khoản này đã có hồ sơ."),
        _ => BadRequest("Dữ liệu không hợp lệ hoặc ngoài phạm vi của bạn.")
    };

    [HttpGet("api/lop-hanh-chinh")]
    [Quyen("SINH_VIEN")]
    public async Task<ContentResult> Lop() => OK(await _serviceWrapper.Core.SinhVien.LopAsync(Toi));

    [HttpPost("api/lop-hanh-chinh")]
    [Quyen("SINH_VIEN_SUA")]
    public async Task<ContentResult> LuuLop(LuuLopHc l) => KetQua(await _serviceWrapper.Core.SinhVien.LuuLopAsync(l, Toi));

    [HttpGet("api/sinh-vien/lua-chon")]
    [Quyen("SINH_VIEN_SUA")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.SinhVien.LuaChonAsync(Toi));

    [HttpGet("api/sinh-vien")]
    [Quyen("SINH_VIEN")]
    public async Task<ContentResult> DanhSach(string? search_key) => OK(await _serviceWrapper.Core.SinhVien.DanhSachAsync(search_key ?? "", Toi));

    [HttpPost("api/sinh-vien")]
    [Quyen("SINH_VIEN_SUA")]
    public async Task<ContentResult> Luu(LuuSinhVien s) => KetQua(await _serviceWrapper.Core.SinhVien.LuuAsync(s, Toi));

    // Sinh viên chỉ xem hồ sơ của chính mình
    [HttpGet("api/sinh-vien/cua-toi")]
    [Quyen("HO_SO")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.SinhVien.CuaToiAsync(Toi));
}
