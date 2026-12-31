using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Repository.Base;

namespace Repository.Core;

public class TongQuanRepository : BaseRepository, ITongQuanRepository
{
    private const int DashboardCommandTimeoutSeconds = 120;

    public TongQuanRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<string?> LayAsync(string? hocKy, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@hoc_ky", string.IsNullOrWhiteSpace(hocKy) ? null : hocKy.Trim());
        p.Add("@tk", tk);
        return _dbConnection.SelectFirstOrDefaultAsync<string>("TongQuan_select", p, DashboardCommandTimeoutSeconds);
    }
}
