using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class HocVuRepository : BaseRepository, IHocVuRepository
{
    public HocVuRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<IEnumerable<HocVuDong>> CuaToiAsync(int tk)
    {
        var p = new DynamicParameters();
        p.Add("@tk", tk);
        return _dbConnection.SelectAsync<HocVuDong>("HocVu_cua_toi", p);
    }

    public Task<IEnumerable<HocVuDong>> CanhBaoAsync(string? hocKy, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@hoc_ky", string.IsNullOrWhiteSpace(hocKy) ? null : hocKy.Trim());
        p.Add("@tk", tk);
        return _dbConnection.SelectAsync<HocVuDong>("HocVu_canh_bao", p);
    }

    public Task<IEnumerable<string>> HocKyAsync() => _dbConnection.SelectAsync<string>("HocVu_hoc_ky");

    public Task<IEnumerable<BangDiemDong>> BangDiemAsync(int tk)
    {
        var p = new DynamicParameters();
        p.Add("@tk", tk);
        return _dbConnection.SelectAsync<BangDiemDong>("HocVu_bang_diem", p);
    }
}
