using Model.Table;

namespace Contract.Service.Core;

public interface IDangKyService
{
    Task<IEnumerable<DotDangKy>> DotAsync();
    Task<int> LuuDotAsync(DotDangKy d, int nguoi);
    Task<IEnumerable<LopDangKy>> LopAsync(int sv);
    Task<int> DangKyAsync(int sv, int lop);
    Task<int> HuyAsync(int sv, int lop);
}
