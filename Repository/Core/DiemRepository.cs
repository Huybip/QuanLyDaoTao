using System.Data;
using System.Text.Json;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class DiemRepository : BaseRepository, IDiemRepository
{
    public DiemRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private static DynamicParameters P(int tk, int? lop = null)
    {
        var p = new DynamicParameters();
        p.Add("@tk", tk);
        if (lop != null) p.Add("@lop", lop);
        return p;
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    public Task<IEnumerable<DiemLop>> LopAsync(int tk) => _dbConnection.SelectAsync<DiemLop>("Diem_lop_select_all", P(tk));
    public Task<IEnumerable<DiemDong>> ChiTietAsync(int lop, int tk) => _dbConnection.SelectAsync<DiemDong>("Diem_lop_chi_tiet", P(tk, lop));
    public Task<IEnumerable<DiemDong>> CuaToiAsync(int tk) => _dbConnection.SelectAsync<DiemDong>("Diem_cua_toi", P(tk));

    public Task<int> LuuAsync(int lop, IEnumerable<DiemNhap> ds, int tk)
    {
        var p = P(tk, lop);
        p.Add("@ds", JsonSerializer.Serialize(ds));
        return Chay("Diem_luu", p);
    }

    public Task<int> CauHinhAsync(int lop, TrongSo t, int tk)
    {
        var p = P(tk, lop);
        p.Add("@cc", t.cc);
        p.Add("@gk", t.gk);
        p.Add("@ck", t.ck);
        return Chay("Diem_cau_hinh", p);
    }

    public Task<int> GuiDuyetAsync(int lop, int tk) => Chay("Diem_gui_duyet", P(tk, lop));

    public Task<int> DuyetAsync(int lop, bool dongY, int tk)
    {
        var p = P(tk, lop);
        p.Add("@dong_y", dongY);
        return Chay("Diem_duyet", p);
    }
}
