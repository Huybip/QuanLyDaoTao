using Database;

namespace Database.Tests;

/// <summary>
///     Rào chắn tên DB (Q46): kiểm tra thuần, không mở kết nối nào. Connection string dưới đây là giả.
/// </summary>
public class KiemTraTenDbTests
{
    private const string TenMongDoi = "DB_Mau_Kiem_Tra";
    private const string ChuoiDung = "Server=localhost;Database=DB_Mau_Kiem_Tra;Trusted_Connection=True";

    [Fact]
    public void TruocKhiKetNoi_dat_khi_ten_khop()
    {
        Assert.True(KiemTraTenDb.TruocKhiKetNoi(ChuoiDung, TenMongDoi).HopLe);
    }

    [Theory]
    [InlineData("db_mau_kiem_tra")]
    [InlineData("DB_MAU_KIEM_TRA")]
    [InlineData("  DB_Mau_Kiem_Tra  ")]
    public void TruocKhiKetNoi_so_khong_phan_biet_hoa_thuong(string tenMongDoi)
    {
        Assert.True(KiemTraTenDb.TruocKhiKetNoi(ChuoiDung, tenMongDoi).HopLe);
    }

    [Fact]
    public void TruocKhiKetNoi_doc_ten_tu_khoa_Initial_Catalog()
    {
        const string chuoi = "Data Source=localhost;Initial Catalog=DB_Mau_Kiem_Tra;Integrated Security=True";
        Assert.True(KiemTraTenDb.TruocKhiKetNoi(chuoi, TenMongDoi).HopLe);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void TruocKhiKetNoi_loi_khi_thieu_bien_ten_mong_doi(string? tenMongDoi)
    {
        var kq = KiemTraTenDb.TruocKhiKetNoi(ChuoiDung, tenMongDoi);
        Assert.False(kq.HopLe);
        Assert.Contains(KiemTraTenDb.BienMoiTruongTenMongDoi, kq.ThongBao);
    }

    [Fact]
    public void TruocKhiKetNoi_loi_khi_ten_khac()
    {
        const string chuoi = "Server=localhost;Database=DB_Khac;Trusted_Connection=True";
        Assert.False(KiemTraTenDb.TruocKhiKetNoi(chuoi, TenMongDoi).HopLe);
    }

    [Fact]
    public void TruocKhiKetNoi_loi_khi_chuoi_khong_co_ten_db()
    {
        const string chuoi = "Server=localhost;Trusted_Connection=True";
        Assert.False(KiemTraTenDb.TruocKhiKetNoi(chuoi, TenMongDoi).HopLe);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("khong-phai-connection-string")]
    [InlineData("Server=localhost;TuKhoaLa=1")]
    public void TruocKhiKetNoi_loi_khi_chuoi_rong_hoac_sai(string? chuoi)
    {
        Assert.False(KiemTraTenDb.TruocKhiKetNoi(chuoi, TenMongDoi).HopLe);
    }

    [Fact]
    public void Thong_bao_loi_khong_chua_connection_string()
    {
        const string chuoi = "Server=may-chu-bi-mat;Database=DB_Khac;User Id=u;Password=mat-khau-gia";
        var kq = KiemTraTenDb.TruocKhiKetNoi(chuoi, TenMongDoi);
        Assert.False(kq.HopLe);
        Assert.DoesNotContain("may-chu-bi-mat", kq.ThongBao);
        Assert.DoesNotContain("mat-khau-gia", kq.ThongBao);
        Assert.DoesNotContain("DB_Khac", kq.ThongBao);
    }

    [Theory]
    [InlineData("DB_Mau_Kiem_Tra", true)]
    [InlineData("db_mau_kiem_tra", true)]
    [InlineData("DB_Khac", false)]
    [InlineData(null, false)]
    [InlineData("", false)]
    public void SauKhiKetNoi_so_DB_NAME(string? tenThucTe, bool mongDoi)
    {
        Assert.Equal(mongDoi, KiemTraTenDb.SauKhiKetNoi(tenThucTe, TenMongDoi).HopLe);
    }
}
