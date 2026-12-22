using Model.Table;

namespace Contract.Repository.Core;

public interface ICtdtRepository
{
    Task<IEnumerable<LuaChon>> LuaChonAsync(int tk);
    Task<IEnumerable<CtdtDong>> ChuongTrinhAsync(int nganh, int tk);
    Task<int> LuuAsync(LuuCtdt c, int tk);
    Task<int> XoaAsync(int nganh, int hocPhan, int tk);
    Task<int> TuChonAsync(LuuTuChon t, int tk);
    Task<IEnumerable<TienQuyetDong>> TienQuyetAsync();
    Task<int> LuuTienQuyetAsync(LuuTienQuyet t, int tk);
    Task<int> XoaTienQuyetAsync(int hocPhan, int tienQuyet, int tk);
    Task<IEnumerable<TienDoDong>> TienDoAsync(string? maSv, int tk);
}
