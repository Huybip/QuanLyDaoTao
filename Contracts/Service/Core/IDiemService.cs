using Model.Table;

namespace Contract.Service.Core;

public interface IDiemService
{
    Task<IEnumerable<DiemLop>> LopAsync(int tk);
    Task<IEnumerable<DiemDong>> ChiTietAsync(int lop, int tk);
    Task<IEnumerable<DiemDong>> CuaToiAsync(int tk);
    Task<int> LuuAsync(int lop, IEnumerable<DiemNhap> ds, int tk);
    Task<int> CauHinhAsync(int lop, TrongSo t, int tk);
    Task<int> GuiDuyetAsync(int lop, int tk);
    Task<int> DuyetAsync(int lop, bool dongY, int tk);
}
