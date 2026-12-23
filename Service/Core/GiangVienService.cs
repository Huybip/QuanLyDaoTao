using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class GiangVienService : BaseService, IGiangVienService
{
    public GiangVienService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<GiangVienDong>> DanhSachAsync(string tuKhoa, string? hocKy, int tk) => _repositoryWrapper.Core.GiangVien.DanhSachAsync(tuKhoa.Trim(), hocKy, tk);
    public Task<GiangVienDong?> CuaToiAsync(int tk) => _repositoryWrapper.Core.GiangVien.CuaToiAsync(tk);
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.GiangVien.LuaChonAsync(tk);
    public Task<int> LuuAsync(LuuGiangVien g, int tk) => _repositoryWrapper.Core.GiangVien.LuuAsync(g, tk);
}
