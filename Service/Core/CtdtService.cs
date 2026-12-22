using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class CtdtService : BaseService, ICtdtService
{
    public CtdtService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.Ctdt.LuaChonAsync(tk);
    public Task<IEnumerable<CtdtDong>> ChuongTrinhAsync(int nganh, int tk) => _repositoryWrapper.Core.Ctdt.ChuongTrinhAsync(nganh, tk);
    public Task<int> LuuAsync(LuuCtdt c, int tk) => _repositoryWrapper.Core.Ctdt.LuuAsync(c, tk);
    public Task<int> XoaAsync(int nganh, int hocPhan, int tk) => _repositoryWrapper.Core.Ctdt.XoaAsync(nganh, hocPhan, tk);
    public Task<int> TuChonAsync(LuuTuChon t, int tk) => _repositoryWrapper.Core.Ctdt.TuChonAsync(t, tk);
    public Task<IEnumerable<TienQuyetDong>> TienQuyetAsync() => _repositoryWrapper.Core.Ctdt.TienQuyetAsync();
    public Task<int> LuuTienQuyetAsync(LuuTienQuyet t, int tk) => _repositoryWrapper.Core.Ctdt.LuuTienQuyetAsync(t, tk);
    public Task<int> XoaTienQuyetAsync(int hocPhan, int tienQuyet, int tk) => _repositoryWrapper.Core.Ctdt.XoaTienQuyetAsync(hocPhan, tienQuyet, tk);
    public Task<IEnumerable<TienDoDong>> TienDoAsync(string? maSv, int tk) => _repositoryWrapper.Core.Ctdt.TienDoAsync(maSv, tk);
}
