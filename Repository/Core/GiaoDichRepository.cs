using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class GiaoDichRepository : BaseRepository, IGiaoDichRepository
{
    public GiaoDichRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    public Task<GiaoDichMoi?> TaoAsync(int phieu, int sv, string nhaCungCap)
    {
        var p = new DynamicParameters();
        p.Add("@phieu", phieu);
        p.Add("@sv", sv);
        p.Add("@nha_cung_cap", nhaCungCap);
        return _dbConnection.SelectFirstOrDefaultAsync<GiaoDichMoi>("GiaoDich_tao", p);
    }

    public Task<GiaoDichChiTiet?> LayAsync(string ma)
    {
        var p = new DynamicParameters();
        p.Add("@ma", ma);
        return _dbConnection.SelectFirstOrDefaultAsync<GiaoDichChiTiet>("GiaoDich_select_by_ma", p);
    }

    public Task<int> XacNhanAsync(string ma, long soTien, bool thanhCong, string maNcc)
    {
        var p = new DynamicParameters();
        p.Add("@ma", ma);
        p.Add("@so_tien", soTien);
        p.Add("@thanh_cong", thanhCong);
        p.Add("@ma_ncc", maNcc);
        return Chay("GiaoDich_xac_nhan", p);
    }

    public Task<IEnumerable<GiaoDichOnlineDong>> DanhSachAsync(string? trangThai)
    {
        var p = new DynamicParameters();
        p.Add("@trang_thai", string.IsNullOrWhiteSpace(trangThai) ? null : trangThai.Trim());
        return _dbConnection.SelectAsync<GiaoDichOnlineDong>("GiaoDich_select_all", p);
    }

    public Task<int> HetHanAsync() => Chay("GiaoDich_het_han", new DynamicParameters());
}
