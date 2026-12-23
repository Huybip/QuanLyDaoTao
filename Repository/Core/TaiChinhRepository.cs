using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class TaiChinhRepository : BaseRepository, ITaiChinhRepository
{
    public TaiChinhRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    private Task<int> Chay(string sp, DynamicParameters p)
    {
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync(sp, p, "@kq");
    }

    private static DynamicParameters P(string ten, object? giaTri)
    {
        var p = new DynamicParameters();
        p.Add(ten, giaTri);
        return p;
    }

    public Task<IEnumerable<PhieuHocPhiDong>> CuaToiAsync(int tk) => _dbConnection.SelectAsync<PhieuHocPhiDong>("HocPhi_cua_toi", P("@tk", tk));
    public Task<IEnumerable<string>> HocKyAsync() => _dbConnection.SelectAsync<string>("HocPhi_hoc_ky");
    public Task<IEnumerable<DonGiaDong>> DonGiaAsync() => _dbConnection.SelectAsync<DonGiaDong>("DonGia_select_all");
    public Task<IEnumerable<MienGiamDong>> MienGiamAsync() => _dbConnection.SelectAsync<MienGiamDong>("MienGiam_select_all");
    public Task<IEnumerable<LuaChon>> LuaChonAsync() => _dbConnection.SelectAsync<LuaChon>("TaiChinh_lua_chon");

    public Task<IEnumerable<PhieuHocPhiDong>> PhieuAsync(string? hocKy, string tuKhoa)
    {
        var p = P("@hoc_ky", string.IsNullOrWhiteSpace(hocKy) ? null : hocKy.Trim());
        p.Add("@search_key", tuKhoa);
        return _dbConnection.SelectAsync<PhieuHocPhiDong>("HocPhi_select_all", p);
    }

    public Task<KetQuaLap?> LapAsync(LapHocPhi l, int tk)
    {
        var p = P("@hoc_ky", l.hoc_ky.Trim());
        p.Add("@han_dong", l.han_dong?.Date, DbType.Date);
        p.Add("@tk", tk);
        return _dbConnection.SelectFirstOrDefaultAsync<KetQuaLap>("HocPhi_lap", p);
    }

    public Task<int> ThanhToanAsync(int phieu, ThanhToanMoi t, int tk)
    {
        var p = P("@phieu", phieu);
        p.Add("@so_tien", t.so_tien);
        p.Add("@hinh_thuc", t.hinh_thuc);
        p.Add("@ma_gd", t.ma_giao_dich);
        p.Add("@tk", tk);
        return Chay("HocPhi_thanh_toan", p);
    }

    public Task<int> LuuDonGiaAsync(LuuDonGia d, int tk)
    {
        var p = P("@id", d.id);
        p.Add("@nganh", d.nganh_id);
        p.Add("@khoa_hoc", d.khoa_hoc);
        p.Add("@don_gia", d.don_gia);
        p.Add("@tk", tk);
        return Chay("DonGia_luu", p);
    }

    public Task<int> LuuMienGiamAsync(LuuMienGiam m, int tk)
    {
        var p = P("@ma_sv", m.ma_sv.Trim());
        p.Add("@hoc_ky", string.IsNullOrWhiteSpace(m.hoc_ky) ? null : m.hoc_ky.Trim());
        p.Add("@phan_tram", m.phan_tram);
        p.Add("@loai", m.loai);
        p.Add("@ly_do", m.ly_do.Trim());
        p.Add("@tk", tk);
        return Chay("MienGiam_luu", p);
    }

    public Task<int> XoaMienGiamAsync(int id, int tk)
    {
        var p = P("@id", id);
        p.Add("@tk", tk);
        return Chay("MienGiam_delete", p);
    }

    public Task<ChanCongNo?> ChanCuaToiAsync(int tk) => _dbConnection.SelectFirstOrDefaultAsync<ChanCongNo>("CongNo_cua_toi", P("@tk", tk));
    public Task<IEnumerable<CongNoBiChan>> BiChanAsync() => _dbConnection.SelectAsync<CongNoBiChan>("CongNo_bi_chan_select_all");
    public Task<IEnumerable<MienTruDong>> MienTruAsync() => _dbConnection.SelectAsync<MienTruDong>("MienTru_select_all");

    public Task<int> LuuMienTruAsync(LuuMienTru m, int tk)
    {
        var p = P("@ma_sv", m.ma_sv.Trim());
        p.Add("@den_ngay", m.den_ngay.Date, DbType.Date);
        p.Add("@ly_do", m.ly_do.Trim());
        p.Add("@tk", tk);
        return Chay("MienTru_luu", p);
    }

    public Task<IEnumerable<HuyDoNoDong>> XemHuyDoNoAsync(string hocKy) => _dbConnection.SelectAsync<HuyDoNoDong>("HocPhi_huy_no_xem", P("@hoc_ky", hocKy));

    public Task<int> HuyDoNoAsync(HuyDoNo h, int tk)
    {
        var p = P("@hoc_ky", h.hoc_ky.Trim());
        p.Add("@tk", tk);
        return Chay("HocPhi_huy_no", p);
    }

    public Task<int> KhoiPhucDoNoAsync(KhoiPhucDoNo k, int tk)
    {
        var p = P("@hoc_ky", k.hoc_ky.Trim());
        p.Add("@ma_sv", k.ma_sv.Trim());
        p.Add("@tk", tk);
        return Chay("HocPhi_khoi_phuc", p);
    }

    public Task<int> XoaMienTruAsync(int id, int tk)
    {
        var p = P("@id", id);
        p.Add("@tk", tk);
        return Chay("MienTru_delete", p);
    }
}
