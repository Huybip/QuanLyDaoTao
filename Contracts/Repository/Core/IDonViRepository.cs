using Model.Table;

namespace Contract.Repository.Core;

public interface IDonViRepository
{
    Task<IEnumerable<DonVi>> LayAsync(int taiKhoanId);
    Task<int> ThemAsync(DonVi d, int nguoi);
    Task GanAsync(GanDonVi g, int nguoi);
    Task<IEnumerable<NhatKy>> LayNhatKyAsync();
}
