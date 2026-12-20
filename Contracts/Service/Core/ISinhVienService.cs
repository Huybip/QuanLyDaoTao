using Model.Table;

namespace Contract.Service.Core;

public interface ISinhVienService
{
    Task<IEnumerable<LopHc>> LopAsync(int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<int> LuuLopAsync(LuuLopHc l, int tk);
    Task<IEnumerable<SinhVienDong>> DanhSachAsync(string tuKhoa, int tk);
    Task<SinhVienDong?> CuaToiAsync(int tk);
    Task<int> LuuAsync(LuuSinhVien s, int tk);
}
