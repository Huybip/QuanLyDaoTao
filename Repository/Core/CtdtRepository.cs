using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class CtdtRepository : BaseRepository, ICtdtRepository
{
    public CtdtRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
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

    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _dbConnection.SelectAsync<LuaChon>("CTDT_lua_chon", Tk(tk));
    public Task<IEnumerable<TienQuyetDong>> TienQuyetAsync() => _dbConnection.SelectAsync<TienQuyetDong>("TienQuyet_select_all");

    public Task<IEnumerable<CtdtDong>> ChuongTrinhAsync(int nganh, int khoaHoc, int tk)
    {
        var p = Tk(tk);
        p.Add("@khoa_hoc", khoaHoc);
        p.Add("@nganh", nganh);
        return _dbConnection.SelectAsync<CtdtDong>("CTDT_select", p);
    }

    public Task<int> LuuAsync(LuuCtdt c, int tk)
    {
        var p = Tk(tk);
        p.Add("@nganh", c.nganh_id);
        p.Add("@hoc_phan", c.hoc_phan_id);
        p.Add("@loai", c.loai);
        p.Add("@hoc_ky", c.hoc_ky_goi_y);
        p.Add("@khoa_hoc", c.khoa_hoc);
        p.Add("@nhom", c.nhom_id);
        return Chay("CTDT_luu", p);
    }

    public Task<int> XoaAsync(int nganh, int khoaHoc, int hocPhan, int tk)
    {
        var p = Tk(tk);
        p.Add("@khoa_hoc", khoaHoc);
        p.Add("@nganh", nganh);
        p.Add("@hoc_phan", hocPhan);
        return Chay("CTDT_xoa", p);
    }

    public Task<int> TuChonAsync(LuuTuChon t, int tk)
    {
        var p = Tk(tk);
        p.Add("@nganh", t.nganh_id);
        p.Add("@tin_chi", t.tin_chi);
        return Chay("CTDT_tu_chon_luu", p);
    }

    public Task<int> LuuTienQuyetAsync(LuuTienQuyet t, int tk)
    {
        var p = Tk(tk);
        p.Add("@hoc_phan", t.hoc_phan_id);
        p.Add("@tien_quyet", t.tien_quyet_id);
        p.Add("@loai", t.loai);
        return Chay("TienQuyet_luu", p);
    }

    public Task<int> XoaTienQuyetAsync(int hocPhan, int tienQuyet, int tk)
    {
        var p = Tk(tk);
        p.Add("@hoc_phan", hocPhan);
        p.Add("@tien_quyet", tienQuyet);
        return Chay("TienQuyet_xoa", p);
    }

    public Task<IEnumerable<TienDoDong>> TienDoAsync(string? maSv, int tk)
    {
        var p = Tk(tk);
        p.Add("@ma_sv", string.IsNullOrWhiteSpace(maSv) ? null : maSv.Trim());
        return _dbConnection.SelectAsync<TienDoDong>("CTDT_tien_do", p);
    }

    public Task<IEnumerable<NhomTuChon>> NhomAsync(int nganh, int khoaHoc, int tk)
    {
        var p = Tk(tk);
        p.Add("@nganh", nganh);
        p.Add("@khoa_hoc", khoaHoc);
        return _dbConnection.SelectAsync<NhomTuChon>("NhomTuChon_select", p);
    }

    public Task<int> LuuNhomAsync(NhomTuChon n, int tk)
    {
        var p = Tk(tk);
        p.Add("@nganh", n.nganh_id);
        p.Add("@khoa_hoc", n.khoa_hoc);
        p.Add("@ten", n.ten.Trim());
        p.Add("@so_mon", n.so_mon_toi_thieu);
        p.Add("@tin_chi", n.tin_chi_toi_thieu);
        return Chay("NhomTuChon_luu", p);
    }

    public Task<int> XoaNhomAsync(int id, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        return Chay("NhomTuChon_xoa", p);
    }

    public Task<int> SaoChepAsync(SaoChepCtdt s, int tk)
    {
        var p = Tk(tk);
        p.Add("@nganh", s.nganh_id);
        p.Add("@tu_khoa", s.tu_khoa);
        p.Add("@den_khoa", s.den_khoa);
        return Chay("CTDT_sao_chep", p);
    }
}
