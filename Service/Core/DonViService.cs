using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class DonViService : BaseService, IDonViService
{
    public DonViService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<DonVi>> LayAsync(int taiKhoanId) => _repositoryWrapper.Core.DonVi.LayAsync(taiKhoanId);
    public Task<int> ThemAsync(DonVi d, int nguoi) => _repositoryWrapper.Core.DonVi.ThemAsync(d, nguoi);
    public Task GanAsync(GanDonVi g, int nguoi) => _repositoryWrapper.Core.DonVi.GanAsync(g, nguoi);
    public Task<IEnumerable<NhatKy>> LayNhatKyAsync() => _repositoryWrapper.Core.DonVi.LayNhatKyAsync();
}
