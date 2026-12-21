using Model.Table;

namespace Contract.Service.Core;

public interface IHocVuService
{
    Task<IEnumerable<HocVuDong>> CuaToiAsync(int tk);
    Task<IEnumerable<HocVuDong>> CanhBaoAsync(string? hocKy, int tk);
    Task<IEnumerable<string>> HocKyAsync();
    Task<IEnumerable<BangDiemDong>> BangDiemAsync(int tk);
}
