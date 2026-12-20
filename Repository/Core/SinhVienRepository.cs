using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class SinhVienRepository : BaseRepository, ISinhVienRepository
{
    public SinhVienRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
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

    public Task<IEnumerable<LopHc>> LopAsync(int tk) => _dbConnection.SelectAsync<LopHc>("LopHc_select_all", Tk(tk));
    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _dbConnection.SelectAsync<LuaChon>("SinhVien_lua_chon", Tk(tk));
    public Task<SinhVienDong?> CuaToiAsync(int tk) => _dbConnection.SelectFirstOrDefaultAsync<SinhVienDong>("SinhVien_cua_toi", Tk(tk));

    public Task<IEnumerable<SinhVienDong>> DanhSachAsync(string tuKhoa, int tk)
    {
        var p = Tk(tk);
        p.Add("@search_key", tuKhoa);
        return _dbConnection.SelectAsync<SinhVienDong>("SinhVien_select_all", p);
    }

    public Task<int> LuuLopAsync(LuuLopHc l, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", l.id);
        p.Add("@ma", l.ma.Trim());
        p.Add("@ten", l.ten.Trim());
        p.Add("@nganh", l.nganh_id);
        p.Add("@khoa_hoc", l.khoa_hoc);
        p.Add("@co_van", l.co_van_id);
        return Chay("LopHc_luu", p);
    }

    public Task<int> LuuAsync(LuuSinhVien s, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", s.id);
        p.Add("@tai_khoan", s.tai_khoan_id);
        p.Add("@ma_sv", s.ma_sv.Trim());
        p.Add("@lop", s.lop_id);
        p.Add("@trang_thai", s.trang_thai);
        return Chay("SinhVien_luu", p);
    }
}
