using Model.Table;

namespace Contract.Repository.Core;

public interface IGiangVienRepository
{
    Task<IEnumerable<GiangVienDong>> DanhSachAsync(string tuKhoa, string? hocKy, int tk);
    Task<GiangVienDong?> CuaToiAsync(int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<int> LuuAsync(LuuGiangVien g, int tk);
}
