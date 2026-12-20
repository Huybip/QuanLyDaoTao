using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class KhaoThiRepository : BaseRepository, IKhaoThiRepository
{
    public KhaoThiRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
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

    public Task<IEnumerable<LichThiDong>> LichAsync(int tk, bool quanLy)
    {
        var p = Tk(tk);
        p.Add("@quan_ly", quanLy);
        return _dbConnection.SelectAsync<LichThiDong>("LichThi_select_all", p);
    }

    public Task<IEnumerable<ThiSinhDong>> ThiSinhAsync(int id, int tk, bool quanLy)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        p.Add("@quan_ly", quanLy);
        return _dbConnection.SelectAsync<ThiSinhDong>("LichThi_thi_sinh", p);
    }

    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _dbConnection.SelectAsync<LuaChon>("LichThi_lua_chon", Tk(tk));

    public Task<int> LuuAsync(LuuLichThi l, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", l.id);
        p.Add("@lop", l.lop_id);
        p.Add("@ngay", l.ngay_thi.Date, DbType.Date);
        p.Add("@ca", l.ca_thi);
        p.Add("@hinh_thuc", l.hinh_thuc.Trim());
        return Chay("LichThi_luu", p);
    }

    public Task<int> XepPhongAsync(int id, IEnumerable<int> phongIds, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        p.Add("@phong", string.Join(',', phongIds.Distinct()));
        return Chay("LichThi_xep_phong", p);
    }

    public Task<int> CongBoAsync(int id, bool congBo, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        p.Add("@bo", congBo);
        return Chay("LichThi_cong_bo", p);
    }

    public Task<int> XoaAsync(int id, int tk)
    {
        var p = Tk(tk);
        p.Add("@id", id);
        return Chay("LichThi_delete", p);
    }
}
