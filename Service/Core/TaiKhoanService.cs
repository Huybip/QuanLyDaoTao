using Contract.Service.Core;
using Microsoft.AspNetCore.Identity;
using Model.Request;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class TaiKhoanService : BaseService, ITaiKhoanService
{
    private static readonly PasswordHasher<string> Hasher = new();

    // Băm giả để tên không tồn tại cũng tốn thời gian như tên có thật
    private static readonly string HashGia = Hasher.HashPassword("", Guid.NewGuid().ToString());

    public TaiKhoanService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public static bool HopLe(TaiKhoan? tk, string matKhau)
    {
        var dung = Hasher.VerifyHashedPassword("", tk?.mat_khau_hash ?? HashGia, matKhau) != PasswordVerificationResult.Failed;
        return dung && tk is { dang_khoa: false };
    }

    public static string Bam(string matKhau) => Hasher.HashPassword("", matKhau);

    public async Task<TaiKhoan?> DangNhapAsync(string tenDangNhap, string matKhau)
    {
        var repo = _repositoryWrapper.Core.TaiKhoan;
        var tk = await repo.LayTheoTenAsync(tenDangNhap.Trim());
        var hopLe = HopLe(tk, matKhau);
        if (tk is { dang_khoa: false }) await repo.GhiDangNhapAsync(tk.id, hopLe);
        return hopLe ? tk : null;
    }

    public Task TaoQuanTriAsync(string matKhau)
    {
        if (matKhau.Length < 12) throw new ArgumentException("Mật khẩu quản trị cần ít nhất 12 ký tự.");
        return _repositoryWrapper.Core.TaiKhoan.TaoQuanTriAsync(Bam(matKhau));
    }

    public static string? KiemTraMatKhau(int id, string? matKhau)
    {
        if (string.IsNullOrEmpty(matKhau)) return id == 0 ? "Tài khoản mới cần mật khẩu." : null;
        return matKhau.Length < 12 ? "Mật khẩu cần ít nhất 12 ký tự." : null;
    }

    public Task<bool> PhienHopLeAsync(int id, int phienBan) => _repositoryWrapper.Core.TaiKhoan.PhienHopLeAsync(id, phienBan);

    public Task<IEnumerable<VaiTro>> LayVaiTroAsync() => _repositoryWrapper.Core.TaiKhoan.LayVaiTroAsync();

    public Task<IEnumerable<TaiKhoan>> LayDanhSachAsync(string? tuKhoa, int trang, int kichThuoc) =>
        _repositoryWrapper.Core.TaiKhoan.LayDanhSachAsync(tuKhoa?.Trim() ?? "", Math.Max(0, trang), Math.Clamp(kichThuoc, 1, 100));

    // Trả null nếu lưu được, ngược lại là thông báo lỗi
    public async Task<string?> LuuAsync(LuuTaiKhoanRequest yc, int nguoiThucHien)
    {
        var loi = KiemTraMatKhau(yc.id, yc.mat_khau);
        if (loi != null) return loi;
        var hash = string.IsNullOrEmpty(yc.mat_khau) ? null : Bam(yc.mat_khau);
        return await _repositoryWrapper.Core.TaiKhoan.LuuAsync(yc, hash, nguoiThucHien) switch
        {
            > 0 => null,
            -1 => "Tên đăng nhập đã tồn tại.",
            -2 => "Cần chọn ít nhất một vai trò hợp lệ.",
            -3 => "Không thể tự khóa hoặc tự bỏ quyền quản trị của mình.",
            -4 => "Tài khoản không tồn tại.",
            _ => "Không lưu được tài khoản."
        };
    }
}
