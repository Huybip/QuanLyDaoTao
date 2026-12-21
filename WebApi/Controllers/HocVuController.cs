using System.Security.Claims;
using Contract.Service;
using System.Text;
using Microsoft.AspNetCore.Mvc;
using Service.Utils;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/hoc-vu")]
public class HocVuController : BaseController
{
    public HocVuController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Chỉ tính trên điểm đã được phê duyệt công bố; sinh viên chỉ xem được của chính mình
    [HttpGet("cua-toi")]
    [Quyen("KET_QUA")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.HocVu.CuaToiAsync(Toi));

    [HttpGet("hoc-ky")]
    [Quyen("CANH_BAO")]
    public async Task<ContentResult> HocKy() => OK(await _serviceWrapper.Core.HocVu.HocKyAsync());

    [HttpGet("canh-bao")]
    [Quyen("CANH_BAO")]
    public async Task<ContentResult> CanhBao(string? hoc_ky) => OK(await _serviceWrapper.Core.HocVu.CanhBaoAsync(hoc_ky, Toi));

    // Bảng điểm cá nhân (CSV). Bị chặn khi còn nợ học phí quá hạn và chưa được miễn trừ; mỗi lần tải được ghi nhật ký.
    [HttpGet("bang-diem")]
    [Quyen("KET_QUA")]
    public async Task<IActionResult> BangDiem()
    {
        var chan = await _serviceWrapper.Core.TaiChinh.ChanCuaToiAsync(Toi);
        if (chan is { chan_bang_diem: true })
            return BadRequest($"Bạn còn nợ học phí quá hạn {chan.so_ngay_qua_han} ngày nên chưa tải được bảng điểm. Hãy đóng học phí hoặc liên hệ Phòng Tài chính.");

        var sv = await _serviceWrapper.Core.SinhVien.CuaToiAsync(Toi);
        var tom = (await _serviceWrapper.Core.HocVu.CuaToiAsync(Toi)).FirstOrDefault();
        var dong = (await _serviceWrapper.Core.HocVu.BangDiemAsync(Toi)).ToList();

        var sb = new StringBuilder();
        sb.AppendLine(CsvAnToan.Dong("Mã sinh viên", sv?.ma_sv, "Họ tên", sv?.ho_ten, "Lớp", sv?.ma_lop, "Ngành", sv?.ten_nganh));
        sb.AppendLine(CsvAnToan.Dong("Học kỳ", "Mã học phần", "Học phần", "Tín chỉ", "Điểm tổng kết (hệ 10)", "Điểm chữ", "Điểm hệ 4"));
        foreach (var d in dong) sb.AppendLine(CsvAnToan.Dong(d.hoc_ky, d.ma, d.ten, d.so_tin_chi, d.tong_ket, d.chu, d.he4));
        sb.AppendLine(CsvAnToan.Dong("Điểm TB tích lũy (hệ 4)", tom?.gpa_tl, "Tín chỉ tích lũy", tom?.tc_tl, "Xếp loại", tom?.xep_loai_tl));
        return File(Encoding.UTF8.GetPreamble().Concat(Encoding.UTF8.GetBytes(sb.ToString())).ToArray(), "text/csv", "bang-diem.csv");
    }
}
