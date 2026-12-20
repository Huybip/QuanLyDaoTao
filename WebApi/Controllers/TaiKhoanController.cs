using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model.Request;

namespace WebApi.Controllers;

[Route("api/tai-khoan")]
[WebApi.Filters.Quyen("NGUOI_DUNG")]
public class TaiKhoanController : BaseController
{
    public TaiKhoanController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    [HttpGet]
    public async Task<ContentResult> DanhSach(string? search_key, int page_index = 0, int page_size = 20)
    {
        var ds = (await _serviceWrapper.Core.TaiKhoan.LayDanhSachAsync(search_key, page_index, page_size)).ToList();
        return OK(new
        {
            total_count = ds.FirstOrDefault()?.total_count ?? 0,
            data = ds.Select(t => new { t.id, t.ten_dang_nhap, t.ho_ten, t.bi_khoa, t.khoa_id, t.bo_mon_id, t.email, t.so_dien_thoai, vai_tro = t.vai_tro?.Split(',') ?? Array.Empty<string>() })
        });
    }

    [HttpGet("vai-tro")]
    public async Task<ContentResult> VaiTro() => OK(await _serviceWrapper.Core.TaiKhoan.LayVaiTroAsync());

    [HttpPost]
    public async Task<ContentResult> Luu(LuuTaiKhoanRequest yc)
    {
        var nguoi = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
        var loi = await _serviceWrapper.Core.TaiKhoan.LuuAsync(yc, nguoi);
        return loi == null ? OK() : BadRequest(loi);
    }
}
