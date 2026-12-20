using Model.Table;
using Service.Core;

namespace Service.Tests;

public class TaiKhoanServiceTests
{
    private static TaiKhoan Tk(bool khoa = false) => new() { mat_khau_hash = TaiKhoanService.Bam("MatKhau-Dung-123"), dang_khoa = khoa };

    [Fact]
    public void Chi_hop_le_khi_dung_mat_khau_va_khong_bi_khoa()
    {
        Assert.True(TaiKhoanService.HopLe(Tk(), "MatKhau-Dung-123"));
        Assert.False(TaiKhoanService.HopLe(Tk(), "sai"));
        Assert.False(TaiKhoanService.HopLe(Tk(true), "MatKhau-Dung-123"));
        Assert.False(TaiKhoanService.HopLe(null, "MatKhau-Dung-123"));
    }

    [Theory]
    [InlineData(0, null, false)]
    [InlineData(5, null, true)]
    [InlineData(5, "ngan", false)]
    [InlineData(0, "MatKhau-Dung-123", true)]
    public void Kiem_tra_mat_khau_khi_luu(int id, string? matKhau, bool hopLe) =>
        Assert.Equal(hopLe, TaiKhoanService.KiemTraMatKhau(id, matKhau) == null);
}
