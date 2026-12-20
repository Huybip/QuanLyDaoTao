using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class LichHocService : BaseService, ILichHocService
{
    public LichHocService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<Phong>> PhongAsync() => _repositoryWrapper.Core.LichHoc.PhongAsync();
    public Task<int> LuuPhongAsync(Phong p, int nguoi) => _repositoryWrapper.Core.LichHoc.LuuPhongAsync(p, nguoi);
    public Task<IEnumerable<LichDong>> LichAsync(int tk) => _repositoryWrapper.Core.LichHoc.LichAsync(tk);
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.LichHoc.LuaChonAsync(tk);
    public Task<int> LuuAsync(LuuLich l, int tk) => _repositoryWrapper.Core.LichHoc.LuuAsync(l, tk);
    public Task<int> XoaAsync(int id, int tk) => _repositoryWrapper.Core.LichHoc.XoaAsync(id, tk);
}
