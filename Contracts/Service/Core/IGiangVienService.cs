using Model.Table;

namespace Contract.Service.Core;

public interface IGiangVienService
{
    Task<IEnumerable<GiangVienDong>> DanhSachAsync(string tuKhoa, string? hocKy, int tk);
    Task<GiangVienDong?> CuaToiAsync(int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<int> LuuAsync(LuuGiangVien g, int tk);
}
