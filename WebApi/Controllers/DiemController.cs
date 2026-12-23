using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/diem")]
public class DiemController : BaseController
{
    public DiemController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private ContentResult KetQua(int kq) => kq switch
    {
        1 => OK(),
        -3 => BadRequest("Còn sinh viên chưa đủ ba điểm thành phần."),
        -4 => BadRequest("Điểm phải từ 0 đến 10; trọng số cộng đủ 100, chuyên cần 10%, cuối kỳ từ 50%."),
        _ => BadRequest("Bạn không có quyền với lớp này hoặc điểm đã gửi duyệt.")
    };

    [HttpGet("lop")]
    [Quyen("KET_QUA")]
    public async Task<ContentResult> Lop() => OK(await _serviceWrapper.Core.Diem.LopAsync(Toi));

    [HttpGet("lop/{lop:int}")]
    [Quyen("KET_QUA")]
    public async Task<ContentResult> ChiTiet(int lop) => OK(await _serviceWrapper.Core.Diem.ChiTietAsync(lop, Toi));

    // Chỉ trả điểm của chính mình, lớp đã được phê duyệt
    [HttpGet("cua-toi")]
    [Quyen("KET_QUA")]
    public async Task<ContentResult> CuaToi() => OK(await _serviceWrapper.Core.Diem.CuaToiAsync(Toi));

    [HttpPost("lop/{lop:int}")]
    [Quyen("DIEM_NHAP")]
    public async Task<ContentResult> Luu(int lop, List<DiemNhap> ds) => KetQua(await _serviceWrapper.Core.Diem.LuuAsync(lop, ds, Toi));

    [HttpPost("lop/{lop:int}/trong-so")]
    [Quyen("DIEM_NHAP")]
    public async Task<ContentResult> CauHinh(int lop, TrongSo t) => KetQua(await _serviceWrapper.Core.Diem.CauHinhAsync(lop, t, Toi));

    [HttpPost("lop/{lop:int}/gui-duyet")]
    [Quyen("DIEM_NHAP")]
    public async Task<ContentResult> GuiDuyet(int lop) => KetQua(await _serviceWrapper.Core.Diem.GuiDuyetAsync(lop, Toi));

    [HttpPost("lop/{lop:int}/duyet")]
    [Quyen("DIEM_DUYET")]
    public async Task<ContentResult> Duyet(int lop) => KetQua(await _serviceWrapper.Core.Diem.DuyetAsync(lop, true, Toi));

    [HttpPost("lop/{lop:int}/tra-lai")]
    [Quyen("DIEM_DUYET")]
    public async Task<ContentResult> TraLai(int lop) => KetQua(await _serviceWrapper.Core.Diem.DuyetAsync(lop, false, Toi));
}
