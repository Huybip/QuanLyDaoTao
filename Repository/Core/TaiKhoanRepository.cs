using System.Data;
using Contract.Repository.Base;
using Contract.Repository.Core;
using Dapper;
using Model.Request;
using Model.Table;
using Repository.Base;

namespace Repository.Core;

public class TaiKhoanRepository : BaseRepository, ITaiKhoanRepository
{
    public TaiKhoanRepository(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public Task<TaiKhoan?> LayTheoTenAsync(string tenDangNhap)
    {
        var p = new DynamicParameters();
        p.Add("@ten_dang_nhap", tenDangNhap);
        return _dbConnection.SelectFirstOrDefaultAsync<TaiKhoan>("TaiKhoan_select_by_ten", p);
    }

    public Task GhiDangNhapAsync(int id, bool thanhCong)
    {
        var p = new DynamicParameters();
        p.Add("@id", id);
        p.Add("@thanh_cong", thanhCong);
        return _dbConnection.ExecuteAsync("TaiKhoan_ghi_dang_nhap", p);
    }

    public Task TaoQuanTriAsync(string matKhauHash)
    {
        var p = new DynamicParameters();
        p.Add("@mat_khau_hash", matKhauHash);
        return _dbConnection.ExecuteAsync("TaiKhoan_tao_quan_tri", p);
    }

    public async Task<bool> PhienHopLeAsync(int id, int phienBan)
    {
        var p = new DynamicParameters();
        p.Add("@id", id);
        p.Add("@phien_ban", phienBan);
        return await _dbConnection.SelectFirstOrDefaultAsync<TaiKhoan>("TaiKhoan_kiem_tra_phien", p) != null;
    }

    public Task<IEnumerable<VaiTro>> LayVaiTroAsync() =>
        _dbConnection.SelectAsync<VaiTro>("sys_vai_tro_select_gan_duoc");

    public Task<IEnumerable<TaiKhoan>> LayDanhSachAsync(string tuKhoa, int trang, int kichThuoc)
    {
        var p = new DynamicParameters();
        p.Add("@search_key", tuKhoa);
        p.Add("@page_index", trang);
        p.Add("@page_size", kichThuoc);
        return _dbConnection.SelectAsync<TaiKhoan>("TaiKhoan_select_all", p);
    }

    public Task<int> LuuAsync(LuuTaiKhoanRequest yc, string? matKhauHash, int nguoiThucHien)
    {
        var p = new DynamicParameters();
        p.Add("@id", yc.id);
        p.Add("@ten_dang_nhap", yc.ten_dang_nhap.Trim());
        p.Add("@ho_ten", yc.ho_ten.Trim());
        p.Add("@mat_khau_hash", matKhauHash);
        p.Add("@vai_tro", string.Join(',', yc.vai_tro));
        p.Add("@bi_khoa", yc.bi_khoa);
        p.Add("@email", yc.email?.Trim());
        p.Add("@so_dien_thoai", yc.so_dien_thoai?.Trim());
        p.Add("@nguoi_thuc_hien", nguoiThucHien);
        p.Add("@kq", dbType: DbType.Int32, direction: ParameterDirection.ReturnValue);
        return _dbConnection.ExecuteScalarAsync("TaiKhoan_luu", p, "@kq");
    }
}
