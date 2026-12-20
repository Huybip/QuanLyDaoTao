using Model.Table;

namespace Contract.Repository.Core;

public interface IPhanQuyenRepository
{
    Task<IEnumerable<ChucNang>> CuaToiAsync(int taiKhoanId);
    Task<IEnumerable<ChucNang>> ChucNangAsync();
    Task<IEnumerable<Quyen>> QuyenAsync();
    Task<int> LuuAsync(LuuQuyen q, int nguoi);
    Task<int> ThemVaiTroAsync(VaiTroMoi v, int nguoi);
}
