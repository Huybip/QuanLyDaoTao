using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class DiemService : BaseService, IDiemService
{
    public DiemService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<DiemLop>> LopAsync(int tk) => _repositoryWrapper.Core.Diem.LopAsync(tk);
    public Task<IEnumerable<DiemDong>> ChiTietAsync(int lop, int tk) => _repositoryWrapper.Core.Diem.ChiTietAsync(lop, tk);
    public Task<IEnumerable<DiemDong>> CuaToiAsync(int tk) => _repositoryWrapper.Core.Diem.CuaToiAsync(tk);
    public Task<int> LuuAsync(int lop, IEnumerable<DiemNhap> ds, int tk) => _repositoryWrapper.Core.Diem.LuuAsync(lop, ds, tk);
    public Task<int> CauHinhAsync(int lop, TrongSo t, int tk) => _repositoryWrapper.Core.Diem.CauHinhAsync(lop, t, tk);
    public Task<int> GuiDuyetAsync(int lop, int tk) => _repositoryWrapper.Core.Diem.GuiDuyetAsync(lop, tk);
    public Task<int> DuyetAsync(int lop, bool dongY, int tk) => _repositoryWrapper.Core.Diem.DuyetAsync(lop, dongY, tk);
}
