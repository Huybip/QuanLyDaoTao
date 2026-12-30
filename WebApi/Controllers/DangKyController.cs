using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/dang-ky")]
public class DangKyController : BaseController
{
    public DangKyController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    // Mã sinh viên luôn lấy từ phiên đăng nhập, không nhận từ client
    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    [Quyen("DANG_KY")]
    public async Task<ContentResult> DanhSach() => OK(await _serviceWrapper.Core.DangKy.LopAsync(Toi));

    [HttpPost("{lop:int}")]
    [Quyen("DANG_KY")]
    public async Task<ContentResult> DangKy(int lop) => await _serviceWrapper.Core.DangKy.DangKyAsync(Toi, lop) switch
    {
        1 => OK(),
        -1 => BadRequest("Lớp này không trong đợt đăng ký."),
        -2 => BadRequest("Lớp đã đủ sĩ số."),
        -3 => BadRequest("Bạn đã đăng ký học phần này trong học kỳ."),
        -4 => BadRequest("Vượt số tín chỉ tối đa của đợt."),
        -6 => BadRequest("Lớp này trùng giờ với một lớp bạn đã đăng ký."),
        -8 => BadRequest("Bạn chưa đạt học phần tiên quyết hoặc chưa học học phần phải học trước. Xem mục Tiến độ học tập."),
        -7 => BadRequest("Bạn còn nợ học phí quá hạn nên chưa đăng ký được. Hãy đóng học phí hoặc liên hệ Phòng Tài chính."),
        _ => BadRequest("Tài khoản không phải sinh viên.")
    };

    [HttpDelete("{lop:int}")]
    [Quyen("DANG_KY")]
    public async Task<ContentResult> Huy(int lop) =>
        await _serviceWrapper.Core.DangKy.HuyAsync(Toi, lop) == 1 ? OK() : BadRequest("Không hủy được: hết hạn đăng ký hoặc bạn chưa đăng ký lớp này.");

    [HttpGet("/api/dot-dang-ky")]
    [Quyen("DOT_DK")]
    public async Task<ContentResult> Dot() => OK(await _serviceWrapper.Core.DangKy.DotAsync());

    [HttpPost("/api/dot-dang-ky")]
    [Quyen("DOT_DK_SUA")]
    public async Task<ContentResult> LuuDot(DotDangKy d) => await _serviceWrapper.Core.DangKy.LuuDotAsync(d, Toi) switch
    {
        1 => OK(),
        -1 => BadRequest("Học kỳ này đã có đợt trùng thời gian."),
        _ => BadRequest("Thời gian hoặc số tín chỉ không hợp lệ.")
    };
}
