using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/tai-chinh")]
public class TaiChinhController : BaseController
{
    public TaiChinhController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Sinh viên chỉ xem được phiếu của chính mình
    [HttpGet("cua-toi")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.TaiChinh.CuaToiAsync(Toi));

    [HttpGet("hoc-ky")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> HocKy() => OK(await _serviceWrapper.Core.TaiChinh.HocKyAsync());

    [HttpGet("phieu")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> Phieu(string? hoc_ky, string? search_key) => OK(await _serviceWrapper.Core.TaiChinh.PhieuAsync(hoc_ky, search_key ?? ""));

    [HttpPost("lap")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> Lap(LapHocPhi l)
    {
        var kq = await _serviceWrapper.Core.TaiChinh.LapAsync(l, Toi);
        return kq is null || kq.so_moi < 0 ? BadRequest("Hệ thống đang bận, hãy thử lại.") : OK(kq);
    }

    [HttpPost("phieu/{id:int}/thanh-toan")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> ThanhToan(int id, ThanhToanMoi t) => await _serviceWrapper.Core.TaiChinh.ThanhToanAsync(id, t, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Mã giao dịch này đã được ghi."),
        -3 => BadRequest("Số tiền lớn hơn số còn nợ."),
        _ => BadRequest("Không tìm thấy phiếu hoặc dữ liệu không hợp lệ.")
    };

    [HttpGet("don-gia")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> DonGia() => OK(await _serviceWrapper.Core.TaiChinh.DonGiaAsync());

    [HttpPost("don-gia")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> LuuDonGia(LuuDonGia d) => await _serviceWrapper.Core.TaiChinh.LuuDonGiaAsync(d, Toi) switch
    {
        > 0 => OK(),
        -1 => BadRequest("Đã có đơn giá cho cùng ngành và khóa."),
        _ => BadRequest("Đơn giá, ngành hoặc khóa không hợp lệ.")
    };

    [HttpGet("mien-giam")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> MienGiam() => OK(await _serviceWrapper.Core.TaiChinh.MienGiamAsync());

    [HttpPost("mien-giam")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> LuuMienGiam(LuuMienGiam m) =>
        await _serviceWrapper.Core.TaiChinh.LuuMienGiamAsync(m, Toi) > 0 ? OK() : BadRequest("Không tìm thấy sinh viên với mã này.");

    [HttpDelete("mien-giam/{id:int}")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> XoaMienGiam(int id) =>
        await _serviceWrapper.Core.TaiChinh.XoaMienGiamAsync(id, Toi) > 0 ? OK() : BadRequest("Không xóa được khoản miễn giảm này.");

    // Sinh viên xem mình có đang bị chặn không (không có dòng nếu không bị chặn)
    [HttpGet("chan-cua-toi")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> ChanCuaToi() => OK(await _serviceWrapper.Core.TaiChinh.ChanCuaToiAsync(Toi));

    [HttpGet("cong-no-bi-chan")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> BiChan() => OK(await _serviceWrapper.Core.TaiChinh.BiChanAsync());

    [HttpGet("mien-tru")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> MienTru() => OK(await _serviceWrapper.Core.TaiChinh.MienTruAsync());

    [HttpPost("mien-tru")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> LuuMienTru(LuuMienTru m) => await _serviceWrapper.Core.TaiChinh.LuuMienTruAsync(m, Toi) switch
    {
        > 0 => OK(),
        -3 => BadRequest("Ngày miễn trừ phải từ hôm nay và không quá 180 ngày."),
        _ => BadRequest("Không tìm thấy sinh viên với mã này.")
    };

    [HttpDelete("mien-tru/{id:int}")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> XoaMienTru(int id) =>
        await _serviceWrapper.Core.TaiChinh.XoaMienTruAsync(id, Toi) > 0 ? OK() : BadRequest("Không xóa được khoản miễn trừ này.");

    // Nợ học phí: xem danh sách trước, người có quyền bấm hủy sau; hủy là đánh dấu nên khôi phục được
    [HttpGet("huy-do-no")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> XemHuyDoNo(string? hoc_ky) => OK(await _serviceWrapper.Core.TaiChinh.XemHuyDoNoAsync(hoc_ky ?? ""));

    [HttpPost("huy-do-no")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> HuyDoNo(HuyDoNo h) => await _serviceWrapper.Core.TaiChinh.HuyDoNoAsync(h, Toi) switch
    {
        > 0 => OK(),
        0 => BadRequest("Không có lớp nào cần hủy."),
        -3 => BadRequest("Đợt đăng ký của học kỳ này còn mở."),
        _ => BadRequest("Hệ thống đang bận, hãy thử lại.")
    };

    [HttpPost("huy-do-no/khoi-phuc")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> KhoiPhucDoNo(KhoiPhucDoNo k) =>
        await _serviceWrapper.Core.TaiChinh.KhoiPhucDoNoAsync(k, Toi) > 0 ? OK() : BadRequest("Không có lớp nào để khôi phục.");

    [HttpGet("lua-chon")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.TaiChinh.LuaChonAsync());
}
