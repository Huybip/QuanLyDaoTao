using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/khao-thi")]
public class KhaoThiController : BaseController
{
    public KhaoThiController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private async Task<bool> QuanLy() => (await _serviceWrapper.Core.PhanQuyen.CuaToiAsync(Toi)).Any(q => q.ma == "KHAO_THI_SUA");

    private ContentResult KetQua(int kq) => kq switch
    {
        > 0 => OK(),
        -1 => BadRequest("Có sinh viên của lớp này đã có môn thi khác cùng ngày và ca."),
        -3 => BadRequest("Không đủ chỗ ngồi trong các phòng đã chọn, hoặc lớp chưa xếp đủ thí sinh cho phòng thi."),
        -4 => BadRequest("Lịch thi đã công bố. Hãy hủy công bố trước khi sửa."),
        -6 => BadRequest("Lớp này đã có lịch thi."),
        -7 => BadRequest("Hệ thống đang bận, hãy thử lại."),
        -9 => BadRequest("Lịch thi phải công bố trước ngày thi ít nhất 7 ngày (lớp có sinh viên khóa theo TT56: 28 ngày)."),
        -8 => BadRequest("Có phòng đã được dùng cho lịch thi khác cùng ngày và ca."),
        _ => BadRequest("Dữ liệu không hợp lệ hoặc ngoài phạm vi của bạn.")
    };

    // Người có quyền xếp lịch thấy cả lịch nháp; người khác chỉ thấy lịch đã công bố của lớp mình học, dạy hoặc phụ trách
    [HttpGet("lich")]
    [Quyen("KHAO_THI")]
    public async Task<ContentResult> Lich() => OK(await _serviceWrapper.Core.KhaoThi.LichAsync(Toi, await QuanLy()));

    [HttpGet("lich/{id:int}/thi-sinh")]
    [Quyen("KHAO_THI")]
    public async Task<ContentResult> ThiSinh(int id) => OK(await _serviceWrapper.Core.KhaoThi.ThiSinhAsync(id, Toi, await QuanLy()));

    [HttpGet("lua-chon")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.KhaoThi.LuaChonAsync(Toi));

    [HttpPost("lich")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> Luu(LuuLichThi l) => KetQua(await _serviceWrapper.Core.KhaoThi.LuuAsync(l, Toi));

    [HttpPost("lich/{id:int}/xep-phong")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> XepPhong(int id, XepPhongThi x) => KetQua(await _serviceWrapper.Core.KhaoThi.XepPhongAsync(id, x.phong_ids, Toi));

    [HttpPost("lich/{id:int}/cong-bo")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> CongBo(int id) => KetQua(await _serviceWrapper.Core.KhaoThi.CongBoAsync(id, true, Toi));

    [HttpPost("lich/{id:int}/huy-cong-bo")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> HuyCongBo(int id) => KetQua(await _serviceWrapper.Core.KhaoThi.CongBoAsync(id, false, Toi));

    [HttpDelete("lich/{id:int}")]
    [Quyen("KHAO_THI_SUA")]
    public async Task<ContentResult> Xoa(int id) => KetQua(await _serviceWrapper.Core.KhaoThi.XoaAsync(id, Toi));
}
