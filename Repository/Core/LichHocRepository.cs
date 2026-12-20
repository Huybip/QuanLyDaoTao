using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class LichHocRepository : BaseRepository, ILichHocRepository
{
    public LichHocRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private static DynamicParameters Tk(int tk)
    {
        var p = new DynamicParameters();
        p.Add("@tk", tk);
        return p;
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    public Task<IEnumerable<Phong>> PhongAsync() => _dbConnection.SelectAsync<Phong>("Phong_select_all");
    public Task<IEnumerable<LichDong>> LichAsync(int tk) => _dbConnection.SelectAsync<LichDong>("Lich_select_all", Tk(tk));
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _dbConnection.SelectAsync<LuaChon>("Lich_lua_chon", Tk(tk));

    public Task<int> LuuPhongAsync(Phong ph, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@id", ph.id);
        p.Add("@ma", ph.ma.Trim());
        p.Add("@ten", ph.ten.Trim());
        p.Add("@suc_chua", ph.suc_chua);
        p.Add("@nguoi", nguoi);
        return Chay("Phong_luu", p);
    }

    public Task<int> LuuAsync(LuuLich l, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", l.id);
        p.Add("@lop", l.lop_id);
        p.Add("@thu", l.thu);
        p.Add("@tb", l.tiet_bat_dau);
        p.Add("@n", l.so_tiet);
        p.Add("@phong", l.phong_id);
        return Chay("Lich_luu", p);
    }

    public Task<int> XoaAsync(int id, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        return Chay("Lich_delete", p);
    }
}
