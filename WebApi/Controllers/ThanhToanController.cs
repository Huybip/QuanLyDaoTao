using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using Service.ThanhToan;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/thanh-toan")]
public class ThanhToanController : BaseController
{
    private readonly IWebHostEnvironment _env;

    public ThanhToanController(IServiceWrapper serviceWrapper, IWebHostEnvironment env) : base(serviceWrapper)
    {
        _env = env;
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Cổng giả lập chỉ bật khi chạy Development và có bí mật; ngoài ra chưa có cổng nào
    private string? BiMatGiaLap => _env.IsDevelopment() ? GiaLap.BiMat : null;

    private ContentResult KetQua(int kq) => kq switch
    {
        1 => OK(),
        -3 => BadRequest("Số tiền không khớp với giao dịch."),
        -4 => BadRequest("Kết quả mâu thuẫn với kết quả đã nhận."),
        -9 => BadRequest("Chữ ký không hợp lệ."),
        _ => BadRequest("Không tìm thấy giao dịch.")
    };

    [HttpPost("tao")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> Tao(TaoGiaoDich t)
    {
        if (BiMatGiaLap is null) return BadRequest("Chưa cấu hình cổng thanh toán.");
        var gd = await _serviceWrapper.Core.GiaoDich.TaoAsync(t.phieu_id, Toi, "GIA_LAP");
        return gd is null ? BadRequest("Không tạo được giao dịch: phiếu không phải của bạn hoặc đã hết nợ.") : OK(new { gd.ma_giao_dich, gd.so_tien, gia_lap = true });
    }

    // Nút "cổng giả lập" của giao diện thử: server tự ký và gửi kết quả vào đúng đường xử lý của IPN
    [HttpPost("gia-lap/{ma}/{ket_qua}")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> GiaLapKetQua(string ma, string ket_qua)
    {
        var bm = BiMatGiaLap;
        if (bm is null || ket_qua is not ("thanh-cong" or "that-bai")) return BadRequest("Cổng giả lập chưa bật.");
        return KetQua(await _serviceWrapper.Core.GiaoDich.GiaLapAsync(ma, ket_qua == "thanh-cong", Toi, bm));
    }

    // Cổng gọi vào (không có phiên đăng nhập): bảo vệ bằng chữ ký, số tiền phải khớp, chạy lại không ghi hai lần
    [AllowAnonymous]
    [HttpPost("ipn/gia-lap")]
    public async Task<ContentResult> Ipn(IpnGiaLap ipn)
    {
        var bm = BiMatGiaLap;
        return bm is null ? BadRequest("Cổng giả lập chưa bật.") : KetQua(await _serviceWrapper.Core.GiaoDich.NhanIpnGiaLapAsync(ipn, bm));
    }

    [HttpGet("giao-dich")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> DanhSach(string? trang_thai) => OK(await _serviceWrapper.Core.GiaoDich.DanhSachAsync(trang_thai));

    [HttpPost("giao-dich/het-han")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> HetHan() => OK(new { so_giao_dich = await _serviceWrapper.Core.GiaoDich.HetHanAsync() });
}
