using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class TotNghiepService : BaseService, ITotNghiepService
{
    public TotNghiepService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<XetTotNghiepDong>> XetAsync(string tuKhoa, int tk) => _repositoryWrapper.Core.TotNghiep.XetAsync(tuKhoa.Trim(), tk);
    public Task<IEnumerable<TotNghiepDong>> DaCongNhanAsync(int tk) => _repositoryWrapper.Core.TotNghiep.DaCongNhanAsync(tk);
    public Task<KetQuaCongNhan?> CongNhanAsync(CongNhanTotNghiep c, int tk) => _repositoryWrapper.Core.TotNghiep.CongNhanAsync(c, tk);
    public Task<int> LuuChuanDauRaAsync(LuuChuanDauRa c, int tk) => _repositoryWrapper.Core.TotNghiep.LuuChuanDauRaAsync(c, tk);
    public Task<IEnumerable<YeuCauNganh>> YeuCauAsync(int tk) => _repositoryWrapper.Core.TotNghiep.YeuCauAsync(tk);
    public Task<int> LuuYeuCauAsync(LuuYeuCauNganh y, int tk) => _repositoryWrapper.Core.TotNghiep.LuuYeuCauAsync(y, tk);
}
