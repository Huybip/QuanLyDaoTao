using System.Security.Claims;
using System.Text;
using Contract.Service;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using Service.Core;

namespace WebApi.Controllers;

[Route("api/dao-tao/{loai:regex(^(nganh|hoc-phan|lop)$)}")]
public class DaoTaoController : BaseController
{
    public DaoTaoController(IServiceWrapper serviceWrapper) : base(serviceWrapper)
    {
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static string Ma(string loai) => loai switch { "nganh" => "DAO_TAO", "hoc-phan" => "HOC_PHAN", _ => "LOP_HP" };

    private async Task<bool> Co(params string[] ma)
    {
        var quyen = (await _serviceWrapper.Core.PhanQuyen.CuaToiAsync(Toi)).Select(q => q.ma).ToHashSet();
        return ma.All(quyen.Contains);
    }

    [HttpGet]
    public async Task<IActionResult> DanhSach(string loai) =>
        await Co(Ma(loai)) ? OK(await _serviceWrapper.Core.DaoTao.LayAsync(loai, Toi)) : StatusCode(403);

    [HttpGet("lua-chon")]
    public async Task<IActionResult> LuaChon(string loai) =>
        await Co(Ma(loai), Ma(loai) + "_SUA") ? OK(await _serviceWrapper.Core.DaoTao.LuaChonAsync(loai, Toi)) : StatusCode(403);

    [HttpPost]
    public async Task<IActionResult> Luu(string loai, LuuDaoTao d)
    {
        if (!await Co(Ma(loai), Ma(loai) + "_SUA")) return StatusCode(403);
        return await _serviceWrapper.Core.DaoTao.LuuAsync(loai, d, Toi) switch
        {
            > 0 => OK(),
            -1 => BadRequest("Mã đã tồn tại."),
            -3 => BadRequest("Học phần đã duyệt, cần quyền phê duyệt để sửa."),
            _ => BadRequest("Thiếu dữ liệu hoặc ngoài phạm vi của bạn.")
        };
    }

    [HttpPost("{id:int}/duyet")]
    public async Task<IActionResult> Duyet(string loai, int id)
    {
        if (loai != "hoc-phan" || !await Co("HOC_PHAN", "HOC_PHAN_DUYET")) return StatusCode(403);
        return await _serviceWrapper.Core.DaoTao.DuyetAsync(id, Toi) > 0 ? OK() : BadRequest("Không duyệt được học phần này.");
    }

    [HttpGet("xuat")]
    public async Task<IActionResult> Xuat(string loai)
    {
        if (!await Co(Ma(loai), "DAO_TAO_XUAT")) return StatusCode(403);
        var csv = DaoTaoService.Csv(await _serviceWrapper.Core.DaoTao.LayAsync(loai, Toi));
        return File(Encoding.UTF8.GetPreamble().Concat(Encoding.UTF8.GetBytes(csv)).ToArray(), "text/csv", $"{loai}.csv");
    }
}
