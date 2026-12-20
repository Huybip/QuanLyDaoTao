using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class SinhVienService : BaseService, ISinhVienService
{
    public SinhVienService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<LopHc>> LopAsync(int tk) => _repositoryWrapper.Core.SinhVien.LopAsync(tk);
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.SinhVien.LuaChonAsync(tk);
    public Task<int> LuuLopAsync(LuuLopHc l, int tk) => _repositoryWrapper.Core.SinhVien.LuuLopAsync(l, tk);
    public Task<IEnumerable<SinhVienDong>> DanhSachAsync(string tuKhoa, int tk) => _repositoryWrapper.Core.SinhVien.DanhSachAsync(tuKhoa.Trim(), tk);
    public Task<SinhVienDong?> CuaToiAsync(int tk) => _repositoryWrapper.Core.SinhVien.CuaToiAsync(tk);
    public Task<int> LuuAsync(LuuSinhVien s, int tk) => _repositoryWrapper.Core.SinhVien.LuuAsync(s, tk);
}
