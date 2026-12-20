using Model.Request;
using Model.Table;

namespace Contract.Repository.Core;

public interface ITaiKhoanRepository
{
    Task<TaiKhoan?> LayTheoTenAsync(string tenDangNhap);
    Task GhiDangNhapAsync(int id, bool thanhCong);
    Task TaoQuanTriAsync(string matKhauHash);
    Task<bool> PhienHopLeAsync(int id, int phienBan);
    Task<IEnumerable<VaiTro>> LayVaiTroAsync();
    Task<IEnumerable<TaiKhoan>> LayDanhSachAsync(string tuKhoa, int trang, int kichThuoc);
    Task<int> LuuAsync(LuuTaiKhoanRequest yc, string? matKhauHash, int nguoiThucHien);
}
