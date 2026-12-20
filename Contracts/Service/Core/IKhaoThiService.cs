using Model.Table;

namespace Contract.Service.Core;

public interface IKhaoThiService
{
    Task<IEnumerable<LichThiDong>> LichAsync(int tk, bool quanLy);
    Task<IEnumerable<ThiSinhDong>> ThiSinhAsync(int id, int tk, bool quanLy);
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<int> LuuAsync(LuuLichThi l, int tk);
    Task<int> XepPhongAsync(int id, IEnumerable<int> phongIds, int tk);
    Task<int> CongBoAsync(int id, bool congBo, int tk);
    Task<int> XoaAsync(int id, int tk);
}
