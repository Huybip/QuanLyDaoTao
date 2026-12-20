using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class KhaoThiService : BaseService, IKhaoThiService
{
    public KhaoThiService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<LichThiDong>> LichAsync(int tk, bool quanLy) => _repositoryWrapper.Core.KhaoThi.LichAsync(tk, quanLy);
    public Task<IEnumerable<ThiSinhDong>> ThiSinhAsync(int id, int tk, bool quanLy) => _repositoryWrapper.Core.KhaoThi.ThiSinhAsync(id, tk, quanLy);
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.KhaoThi.LuaChonAsync(tk);
    public Task<int> LuuAsync(LuuLichThi l, int tk) => _repositoryWrapper.Core.KhaoThi.LuuAsync(l, tk);
    public Task<int> XepPhongAsync(int id, IEnumerable<int> phongIds, int tk) => _repositoryWrapper.Core.KhaoThi.XepPhongAsync(id, phongIds, tk);
    public Task<int> CongBoAsync(int id, bool congBo, int tk) => _repositoryWrapper.Core.KhaoThi.CongBoAsync(id, congBo, tk);
    public Task<int> XoaAsync(int id, int tk) => _repositoryWrapper.Core.KhaoThi.XoaAsync(id, tk);
}
