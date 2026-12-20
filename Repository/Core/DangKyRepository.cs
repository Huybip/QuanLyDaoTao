using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class DangKyRepository : BaseRepository, IDangKyRepository
{
    public DangKyRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<IEnumerable<DotDangKy>> DotAsync() => _dbConnection.SelectAsync<DotDangKy>("DotDk_select_all");

    public Task<int> LuuDotAsync(DotDangKy d, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@id", d.id);
        p.Add("@hoc_ky", d.hoc_ky.Trim());
        p.Add("@tu_ngay", d.tu_ngay);
        p.Add("@den_ngay", d.den_ngay);
        p.Add("@tin_chi_toi_da", d.tin_chi_toi_da);
        p.Add("@nguoi", nguoi);
        return Chay("DotDk_luu", p);
    }

    public Task<IEnumerable<LopDangKy>> LopAsync(int sv)
    {
        var p = new DynamicParameters();
        p.Add("@sv", sv);
        return _dbConnection.SelectAsync<LopDangKy>("DangKy_select_all", p);
    }

    public Task<int> DangKyAsync(int sv, int lop) => Chay("DangKy_insert", SvLop(sv, lop));
    public Task<int> HuyAsync(int sv, int lop) => Chay("DangKy_delete", SvLop(sv, lop));

    private static DynamicParameters SvLop(int sv, int lop)
    {
        var p = new DynamicParameters();
        p.Add("@sv", sv);
        p.Add("@lop", lop);
        return p;
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }
}
