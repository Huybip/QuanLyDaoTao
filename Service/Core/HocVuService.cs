using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class HocVuService : BaseService, IHocVuService
{
    public HocVuService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<HocVuDong>> CuaToiAsync(int tk) => _repositoryWrapper.Core.HocVu.CuaToiAsync(tk);
    public Task<IEnumerable<HocVuDong>> CanhBaoAsync(string? hocKy, int tk) => _repositoryWrapper.Core.HocVu.CanhBaoAsync(hocKy, tk);
    public Task<IEnumerable<string>> HocKyAsync() => _repositoryWrapper.Core.HocVu.HocKyAsync();
    public Task<IEnumerable<BangDiemDong>> BangDiemAsync(int tk) => _repositoryWrapper.Core.HocVu.BangDiemAsync(tk);
}
