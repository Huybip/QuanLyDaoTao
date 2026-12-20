using Model.Table;

namespace Contract.Repository.Core;

public interface IDaoTaoRepository
{
    Task<IEnumerable<DaoTaoDong>> LayAsync(string loai, int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync(string loai, int tk);
    Task<int> LuuAsync(string loai, LuuDaoTao d, int tk);
    Task<int> DuyetAsync(int id, int tk);
}
