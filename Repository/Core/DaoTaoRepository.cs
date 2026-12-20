using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class DaoTaoRepository : BaseRepository, IDaoTaoRepository
{
    public DaoTaoRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private static DynamicParameters P(string loai, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@loai", loai);
        p.Add("@tk", tk);
        return p;
    }

    public Task<IEnumerable<DaoTaoDong>> LayAsync(string loai, int tk) => _dbConnection.SelectAsync<DaoTaoDong>("DaoTao_select_all", P(loai, tk));
    public Task<IEnumerable<LuaChon>> LuaChonAsync(string loai, int tk) => _dbConnection.SelectAsync<LuaChon>("DaoTao_lua_chon", P(loai, tk));

    public Task<int> LuuAsync(string loai, LuuDaoTao d, int tk)
    {
        var p = P(loai, tk);
        p.Add("@id", d.id);
        p.Add("@ma", d.ma.Trim());
        p.Add("@ten", string.IsNullOrWhiteSpace(d.ten) ? null : d.ten.Trim());
        p.Add("@cha_id", d.cha_id);
        p.Add("@so", d.so);
        p.Add("@hoc_ky", string.IsNullOrWhiteSpace(d.hoc_ky) ? null : d.hoc_ky.Trim());
        p.Add("@giang_vien_id", d.giang_vien_id);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("DaoTao_luu", p, "@kq");
    }

    public Task<int> DuyetAsync(int id, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@id", id);
        p.Add("@tk", tk);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("HocPhan_duyet", p, "@kq");
    }
}
