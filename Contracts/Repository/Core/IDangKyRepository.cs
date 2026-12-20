using Model.Table;

namespace Contract.Repository.Core;

public interface IDangKyRepository
{
    Task<IEnumerable<DotDangKy>> DotAsync();
    Task<int> LuuDotAsync(DotDangKy d, int nguoi);
    Task<IEnumerable<LopDangKy>> LopAsync(int sv);
    Task<int> DangKyAsync(int sv, int lop);
    Task<int> HuyAsync(int sv, int lop);
}
