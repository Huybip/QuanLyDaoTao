using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Service.ThongBao;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/thong-bao")]
public class ThongBaoController : BaseController
{
    public ThongBaoController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    [HttpGet]
    [Quyen("THONG_BAO")]
    public async Task<ContentResult> DanhSach(string? trang_thai, string? kenh) => OK(await _serviceWrapper.Core.ThongBao.DanhSachAsync(trang_thai, kenh));

    [HttpGet("trang-thai")]
    [Quyen("THONG_BAO")]
    public async Task<ContentResult> TrangThai() => OK(new
    {
        email_cau_hinh = NguoiGuiMacDinh.Tao().Any(g => g.Kenh == "EMAIL" && g.DaCauHinh),
        sms_cau_hinh = false,
        tu_dong = Environment.GetEnvironmentVariable("ESSOFT_THONG_BAO_TU_DONG") == "1",
        dem = await _serviceWrapper.Core.ThongBao.DemAsync()
    });

    // Quét tạo thông báo mới vào hàng đợi (không gửi). 0 nếu một lần quét khác đang chạy.
    [HttpPost("quet")]
    [Quyen("THONG_BAO_SUA")]
    public async Task<ContentResult> Quet() => OK(new { so_moi = await _serviceWrapper.Core.ThongBao.TaoTuDongAsync() });

    // Gửi ngay một lô các kênh đã cấu hình
    [HttpPost("gui-ngay")]
    [Quyen("THONG_BAO_SUA")]
    public async Task<ContentResult> GuiNgay(CancellationToken ct) =>
        OK(new { so_da_xu_ly = await _serviceWrapper.Core.ThongBao.GuiChoAsync(50, NguoiGuiMacDinh.Tao(), ct) });

    [HttpPost("{id:long}/gui-lai")]
    [Quyen("THONG_BAO_SUA")]
    public async Task<ContentResult> GuiLai(long id) =>
        await _serviceWrapper.Core.ThongBao.GuiLaiAsync(id, int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!)) > 0 ? OK() : BadRequest("Chỉ gửi lại được thông báo lỗi hoặc bị bỏ qua.");
}
