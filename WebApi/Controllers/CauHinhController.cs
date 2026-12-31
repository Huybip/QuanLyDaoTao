using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/cau-hinh")]
[Quyen("CAU_HINH")]
public class CauHinhController : BaseController
{
    public CauHinhController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("khoa-hoc")]
    public async Task<ContentResult> KhoaHoc() => OK(await _serviceWrapper.Core.CauHinh.KhoaHocAsync());

    [HttpGet("hoc-vu")]
    public async Task<ContentResult> HocVu([FromQuery] int khoa_hoc)
    {
        if (khoa_hoc is < 1 or > 99) return BadRequest("Khóa học không hợp lệ.");
        return OK(await _serviceWrapper.Core.CauHinh.HocVuAsync(khoa_hoc));
    }

    [HttpPut("hoc-vu")]
    public async Task<ContentResult> LuuHocVu(LuuCauHinhHocVu cauHinh) => await _serviceWrapper.Core.CauHinh.LuuHocVuAsync(cauHinh, Toi) switch
    {
        1 => OK(),
        _ => BadRequest("Giá trị cấu hình không hợp lệ.")
    };

    [HttpDelete("hoc-vu/{khoaHoc:int}/{ma}")]
    public async Task<ContentResult> XoaHocVu(int khoaHoc, string ma) =>
        await _serviceWrapper.Core.CauHinh.XoaHocVuAsync(khoaHoc, ma, Toi) > 0
            ? OK()
            : BadRequest("Không tìm thấy cấu hình ghi đè để khôi phục giá trị mặc định.");
}
