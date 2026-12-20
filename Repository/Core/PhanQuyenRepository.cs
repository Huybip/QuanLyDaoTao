using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class PhanQuyenRepository : BaseRepository, IPhanQuyenRepository
{
    public PhanQuyenRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<IEnumerable<ChucNang>> CuaToiAsync(int taiKhoanId)
    {
        var p = new DynamicParameters();
        p.Add("@tai_khoan_id", taiKhoanId);
        return _dbConnection.SelectAsync<ChucNang>("Quyen_cua_toi", p);
    }

    public Task<IEnumerable<ChucNang>> ChucNangAsync() => _dbConnection.SelectAsync<ChucNang>("sys_chuc_nang_select_all");
    public Task<IEnumerable<Quyen>> QuyenAsync() => _dbConnection.SelectAsync<Quyen>("sys_quyen_select_all");

    public Task<int> LuuAsync(LuuQuyen q, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@vai_tro", q.vai_tro);
        p.Add("@ds", string.Join(',', q.chuc_nang));
        p.Add("@nguoi", nguoi);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("sys_quyen_luu", p, "@kq");
    }

    public Task<int> ThemVaiTroAsync(VaiTroMoi v, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@ma", v.ma);
        p.Add("@ten", v.ten.Trim());
        p.Add("@nguoi", nguoi);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("sys_vai_tro_insert", p, "@kq");
    }
}
