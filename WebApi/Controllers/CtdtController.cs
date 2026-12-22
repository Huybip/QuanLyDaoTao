using System.Security.Claims;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/ctdt")]
public class CtdtController : BaseController
{
    public CtdtController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private ContentResult KetQua(int kq) => kq switch
    {
        > 0 => OK(),
        -3 => BadRequest("Không thêm được: sẽ tạo vòng lặp tiên quyết hoặc giá trị không hợp lệ."),
        _ => BadRequest("Không thực hiện được: ngoài phạm vi của bạn, học phần chưa được duyệt hoặc dữ liệu không hợp lệ.")
    };

    [HttpGet("lua-chon")]
    [Quyen("CTDT")]
    public async Task<ContentResult> LuaChon() => OK(await _serviceWrapper.Core.Ctdt.LuaChonAsync(Toi));

    [HttpGet("nganh/{nganh:int}")]
    [Quyen("CTDT")]
    public async Task<ContentResult> ChuongTrinh(int nganh) => OK(await _serviceWrapper.Core.Ctdt.ChuongTrinhAsync(nganh, Toi));

    [HttpPost]
    [Quyen("CTDT_SUA")]
    public async Task<ContentResult> Luu(LuuCtdt c) => KetQua(await _serviceWrapper.Core.Ctdt.LuuAsync(c, Toi));

    [HttpDelete("nganh/{nganh:int}/hoc-phan/{hocPhan:int}")]
    [Quyen("CTDT_SUA")]
    public async Task<ContentResult> Xoa(int nganh, int hocPhan) => KetQua(await _serviceWrapper.Core.Ctdt.XoaAsync(nganh, hocPhan, Toi));

    [HttpPost("tu-chon")]
    [Quyen("CTDT_SUA")]
    public async Task<ContentResult> TuChon(LuuTuChon t) => KetQua(await _serviceWrapper.Core.Ctdt.TuChonAsync(t, Toi));

    [HttpGet("tien-quyet")]
    [Quyen("CTDT")]
    public async Task<ContentResult> TienQuyet() => OK(await _serviceWrapper.Core.Ctdt.TienQuyetAsync());

    [HttpPost("tien-quyet")]
    [Quyen("CTDT_SUA")]
    public async Task<ContentResult> LuuTienQuyet(LuuTienQuyet t) => KetQua(await _serviceWrapper.Core.Ctdt.LuuTienQuyetAsync(t, Toi));

    [HttpDelete("tien-quyet/{hocPhan:int}/{tienQuyet:int}")]
    [Quyen("CTDT_SUA")]
    public async Task<ContentResult> XoaTienQuyet(int hocPhan, int tienQuyet) => KetQua(await _serviceWrapper.Core.Ctdt.XoaTienQuyetAsync(hocPhan, tienQuyet, Toi));

    // Tiến độ của chính mình
    [HttpGet("tien-do")]
    [Quyen("TIEN_DO")]
    public async Task<ContentResult> TienDo() => OK(await _serviceWrapper.Core.Ctdt.TienDoAsync(null, Toi));

    // Tiến độ của một sinh viên trong phạm vi (Khoa theo ngành, Cố vấn theo lớp phụ trách, Phòng đào tạo toàn trường)
    [HttpGet("tien-do/{maSv}")]
    [Quyen("CTDT")]
    public async Task<ContentResult> TienDoSinhVien(string maSv) => OK(await _serviceWrapper.Core.Ctdt.TienDoAsync(maSv, Toi));
}
