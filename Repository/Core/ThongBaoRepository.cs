using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class ThongBaoRepository : BaseRepository, IThongBaoRepository
{
    public ThongBaoRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    public Task<int> TaoTuDongAsync() => Chay("ThongBao_tao_tu_dong", new DynamicParameters());

    public Task<IEnumerable<ThongBaoGui>> LayChoGuiAsync(int so, string kenh)
    {
        var p = new DynamicParameters();
        p.Add("@so", so);
        p.Add("@kenh", kenh);
        return _dbConnection.SelectAsync<ThongBaoGui>("ThongBao_lay_cho_gui", p);
    }

    public Task KetQuaAsync(long id, bool thanhCong, bool boQua, string loi)
    {
        var p = new DynamicParameters();
        p.Add("@id", id);
        p.Add("@thanh_cong", thanhCong);
        p.Add("@bo_qua", boQua);
        p.Add("@loi", loi);
        return _dbConnection.ExecuteAsync("ThongBao_ket_qua", p);
    }

    public Task<IEnumerable<ThongBaoDong>> DanhSachAsync(string? trangThai, string? kenh)
    {
        var p = new DynamicParameters();
        p.Add("@trang_thai", string.IsNullOrWhiteSpace(trangThai) ? null : trangThai.Trim());
        p.Add("@kenh", string.IsNullOrWhiteSpace(kenh) ? null : kenh.Trim());
        return _dbConnection.SelectAsync<ThongBaoDong>("ThongBao_select_all", p);
    }

    public Task<IEnumerable<ThongBaoDem>> DemAsync() => _dbConnection.SelectAsync<ThongBaoDem>("ThongBao_dem");

    public Task<int> GuiLaiAsync(long id, int tk)
    {
        var p = new DynamicParameters();
        p.Add("@id", id);
        p.Add("@tk", tk);
        return Chay("ThongBao_gui_lai", p);
    }
}
