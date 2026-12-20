using Model.Request;
using Model.Table;

namespace Contract.Service.Core;

public interface ITaiKhoanService
{
    Task<TaiKhoan?> DangNhapAsync(string tenDangNhap, string matKhau);
    Task TaoQuanTriAsync(string matKhau);
    Task<bool> PhienHopLeAsync(int id, int phienBan);
    Task<IEnumerable<VaiTro>> LayVaiTroAsync();
    Task<IEnumerable<TaiKhoan>> LayDanhSachAsync(string? tuKhoa, int trang, int kichThuoc);
    Task<string?> LuuAsync(LuuTaiKhoanRequest yc, int nguoiThucHien);
}
