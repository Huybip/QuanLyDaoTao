using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class GiangVienRepository : BaseRepository, IGiangVienRepository
{
    public GiangVienRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private static DynamicParameters Tk(int tk)
    {
        var p = new DynamicParameters();
        p.Add("@tk", tk);
        return p;
    }

    public Task<GiangVienDong?> CuaToiAsync(int tk) => _dbConnection.SelectFirstOrDefaultAsync<GiangVienDong>("GiangVien_cua_toi", Tk(tk));
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _dbConnection.SelectAsync<LuaChon>("GiangVien_lua_chon", Tk(tk));

    public Task<IEnumerable<GiangVienDong>> DanhSachAsync(string tuKhoa, string? hocKy, int tk)
    {
        var p = Tk(tk);
        p.Add("@search_key", tuKhoa);
        p.Add("@hoc_ky", string.IsNullOrWhiteSpace(hocKy) ? null : hocKy.Trim());
        return _dbConnection.SelectAsync<GiangVienDong>("GiangVien_select_all", p);
    }

    public Task<int> LuuAsync(LuuGiangVien g, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", g.id);
        p.Add("@tai_khoan", g.tai_khoan_id);
        p.Add("@ma_gv", g.ma_gv.Trim());
        p.Add("@hoc_vi", g.hoc_vi?.Trim());
        p.Add("@trang_thai", g.trang_thai);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("GiangVien_luu", p, "@kq");
    }
}
