using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class TotNghiepRepository : BaseRepository, ITotNghiepRepository
{
    public TotNghiepRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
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

    public Task<IEnumerable<XetTotNghiepDong>> XetAsync(string tuKhoa, int tk)
    {
        var p = Tk(tk);
        p.Add("@search_key", tuKhoa);
        return _dbConnection.SelectAsync<XetTotNghiepDong>("TotNghiep_xet", p, 120);
    }

    public Task<IEnumerable<TotNghiepDong>> DaCongNhanAsync(int tk) => _dbConnection.SelectAsync<TotNghiepDong>("TotNghiep_select_all", Tk(tk));
    public Task<IEnumerable<YeuCauNganh>> YeuCauAsync(int tk) => _dbConnection.SelectAsync<YeuCauNganh>("Nganh_yeu_cau_select_all", Tk(tk));

    public Task<KetQuaCongNhan?> CongNhanAsync(CongNhanTotNghiep c, int tk)
    {
        var p = Tk(tk);
        p.Add("@ds", string.Join(',', c.sinh_vien_ids.Distinct()));
        p.Add("@so_quyet_dinh", c.so_quyet_dinh.Trim());
        p.Add("@ngay", c.ngay.Date, DbType.Date);
        return _dbConnection.SelectFirstOrDefaultAsync<KetQuaCongNhan>("TotNghiep_cong_nhan", p);
    }

    public Task<int> LuuChuanDauRaAsync(LuuChuanDauRa c, int tk)
    {
        var p = Tk(tk);
        p.Add("@ma_sv", c.ma_sv.Trim());
        p.Add("@ngoai_ngu", c.ngoai_ngu);
        p.Add("@tin_hoc", c.tin_hoc);
        p.Add("@ghi_chu", c.ghi_chu?.Trim());
        return Chay("ChuanDauRa_luu", p);
    }

    public Task<int> LuuYeuCauAsync(LuuYeuCauNganh y, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", y.id);
        p.Add("@tin_chi", y.tin_chi_toi_thieu);
        p.Add("@so_nam", y.so_nam_chuan);
        return Chay("Nganh_yeu_cau_luu", p);
    }
}
