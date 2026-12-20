using Model.Table;

namespace Contract.Service.Core;

public interface IPhanQuyenService
{
    Task<IEnumerable<ChucNang>> CuaToiAsync(int taiKhoanId);
    Task<IEnumerable<ChucNang>> ChucNangAsync();
    Task<IEnumerable<Quyen>> QuyenAsync();
    Task<int> LuuAsync(LuuQuyen q, int nguoi);
    Task<int> ThemVaiTroAsync(VaiTroMoi v, int nguoi);
}
