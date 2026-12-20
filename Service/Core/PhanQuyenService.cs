using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class PhanQuyenService : BaseService, IPhanQuyenService
{
    public PhanQuyenService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<ChucNang>> CuaToiAsync(int taiKhoanId) => _repositoryWrapper.Core.PhanQuyen.CuaToiAsync(taiKhoanId);
    public Task<IEnumerable<ChucNang>> ChucNangAsync() => _repositoryWrapper.Core.PhanQuyen.ChucNangAsync();
    public Task<IEnumerable<Quyen>> QuyenAsync() => _repositoryWrapper.Core.PhanQuyen.QuyenAsync();
    public Task<int> LuuAsync(LuuQuyen q, int nguoi) => _repositoryWrapper.Core.PhanQuyen.LuuAsync(q, nguoi);
    public Task<int> ThemVaiTroAsync(VaiTroMoi v, int nguoi) => _repositoryWrapper.Core.PhanQuyen.ThemVaiTroAsync(v, nguoi);
}
