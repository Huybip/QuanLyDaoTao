using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

public class ThoiKhoaBieuController : BaseController
{
    public ThoiKhoaBieuController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Phạm vi: người xếp lịch thấy lớp trong phạm vi; giảng viên thấy lớp mình dạy; sinh viên thấy lớp mình đăng ký
    [HttpGet("api/thoi-khoa-bieu")]
    [Quyen("THOI_KHOA_BIEU")]
    public async Task<ContentResult> Lich() => OK(await _serviceWrapper.Core.LichHoc.LichAsync(Toi));

    [HttpGet("api/thoi-khoa-bieu/lua-chon")]
    [Quyen("THOI_KHOA_BIEU_SUA")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.LichHoc.LuaChonAsync(Toi));

    [HttpPost("api/thoi-khoa-bieu")]
    [Quyen("THOI_KHOA_BIEU_SUA")]
    public async Task<ContentResult> Luu(LuuLich l) => await _serviceWrapper.Core.LichHoc.LuuAsync(l, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Phòng đã có lớp khác vào giờ này."),
        -3 => BadRequest("Giảng viên đã có lớp khác vào giờ này."),
        -4 => BadRequest("Sinh viên đã đăng ký lớp này bị trùng lịch với lớp khác."),
        -5 => BadRequest("Sức chứa của phòng nhỏ hơn sĩ số tối đa của lớp."),
        -6 => BadRequest("Trùng với một buổi khác của chính lớp này."),
        -7 => BadRequest("Hệ thống đang bận, hãy thử lại."),
        _ => BadRequest("Dữ liệu không hợp lệ hoặc ngoài phạm vi của bạn.")
    };

    [HttpDelete("api/thoi-khoa-bieu/{id:int}")]
    [Quyen("THOI_KHOA_BIEU_SUA")]
    public async Task<ContentResult> Xoa(int id) =>
        await _serviceWrapper.Core.LichHoc.XoaAsync(id, Toi) > 0 ? OK() : BadRequest("Không xóa được buổi học này.");

    [HttpGet("api/phong-hoc")]
    [Quyen("THOI_KHOA_BIEU_SUA")]
    public async Task<ContentResult> Phong() => OK(await _serviceWrapper.Core.LichHoc.PhongAsync());

    [HttpPost("api/phong-hoc")]
    [Quyen("THOI_KHOA_BIEU_SUA")]
    public async Task<ContentResult> LuuPhong(Phong p) => await _serviceWrapper.Core.LichHoc.LuuPhongAsync(p, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Mã phòng đã tồn tại."),
        _ => BadRequest("Phòng không hợp lệ.")
    };
}
