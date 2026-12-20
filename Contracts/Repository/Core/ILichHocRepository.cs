using Model.Table;

namespace Contract.Repository.Core;

public interface ILichHocRepository
{
    Task<IEnumerable<Phong>> PhongAsync();
    Task<int> LuuPhongAsync(Phong p, int nguoi);
    Task<IEnumerable<LichDong>> LichAsync(int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<int> LuuAsync(LuuLich l, int tk);
    Task<int> XoaAsync(int id, int tk);
}
