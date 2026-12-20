using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class DonViRepository : BaseRepository, IDonViRepository
{
    public DonViRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<IEnumerable<DonVi>> LayAsync(int taiKhoanId)
    {
        var p = new DynamicParameters();
        p.Add("@tai_khoan_id", taiKhoanId);
        return _dbConnection.SelectAsync<DonVi>("DonVi_select_all", p);
    }

    public Task<int> ThemAsync(DonVi d, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@loai", d.loai);
        p.Add("@khoa_id", d.khoa_id);
        p.Add("@ma", d.ma.Trim());
        p.Add("@ten", d.ten.Trim());
        p.Add("@nguoi", nguoi);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("DonVi_insert", p, "@kq");
    }

    public Task GanAsync(GanDonVi g, int nguoi)
    {
        var p = new DynamicParameters();
        p.Add("@id", g.tai_khoan_id);
        p.Add("@khoa_id", g.khoa_id);
        p.Add("@bo_mon_id", g.bo_mon_id);
        p.Add("@nguoi", nguoi);
        return _dbConnection.ExecuteAsync("TaiKhoan_gan_don_vi", p);
    }

    public Task<IEnumerable<NhatKy>> LayNhatKyAsync() => _dbConnection.SelectAsync<NhatKy>("sys_nhat_ky_select_all");
}
