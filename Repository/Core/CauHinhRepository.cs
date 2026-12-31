using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class CauHinhRepository : BaseRepository, ICauHinhRepository
{
    public CauHinhRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    public Task<IEnumerable<int>> KhoaHocAsync() => _dbConnection.SelectAsync<int>("CauHinh_khoa_hoc");

    public Task<IEnumerable<CauHinhHocVuDong>> HocVuAsync(int khoaHoc)
    {
        var p = new DynamicParameters();
        p.Add("@khoa_hoc", khoaHoc);
        return _dbConnection.SelectAsync<CauHinhHocVuDong>("CauHinh_hoc_vu_select", p);
    }

    public Task<int> LuuHocVuAsync(LuuCauHinhHocVu cauHinh, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@khoa_hoc", cauHinh.khoa_hoc);
        p.Add("@ma", cauHinh.ma.Trim());
        p.Add("@gia_tri", cauHinh.gia_tri);
        p.Add("@tk", tk);
        return Chay("CauHinh_hoc_vu_luu", p);
    }

    public Task<int> XoaHocVuAsync(int khoaHoc, string ma, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@khoa_hoc", khoaHoc);
        p.Add("@ma", ma);
        p.Add("@tk", tk);
        return Chay("CauHinh_hoc_vu_xoa", p);
    }
}
