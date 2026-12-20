using Model.Table;

namespace Contract.Service.Core;

public interface IDonViService
{
    Task<IEnumerable<DonVi>> LayAsync(int taiKhoanId);
    Task<int> ThemAsync(DonVi d, int nguoi);
    Task GanAsync(GanDonVi g, int nguoi);
    Task<IEnumerable<NhatKy>> LayNhatKyAsync();
}
