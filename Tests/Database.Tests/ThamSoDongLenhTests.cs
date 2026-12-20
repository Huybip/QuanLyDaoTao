using Database;

namespace Database.Tests;

public class ThamSoDongLenhTests
{
    [Fact]
    public void Khong_tham_so_la_migration_khong_tao_db()
    {
        var t = ThamSoDongLenh.PhanTich([]);
        Assert.Null(t.Loi);
        Assert.Equal(CheDoChay.Migration, t.CheDo);
        Assert.False(t.TaoDb);
        Assert.Null(t.ConnectionString);
    }

    [Fact]
    public void Tao_db_khi_migration()
    {
        var t = ThamSoDongLenh.PhanTich(["--tao-db"]);
        Assert.Null(t.Loi);
        Assert.True(t.TaoDb);
    }

    [Fact]
    public void Sinh_du_lieu_gia_hat_giong_mac_dinh_2026()
    {
        var t = ThamSoDongLenh.PhanTich(["--sinh-du-lieu-gia"]);
        Assert.Null(t.Loi);
        Assert.Equal(CheDoChay.SinhDuLieuGia, t.CheDo);
        Assert.Equal(2026, t.HatGiong);
        Assert.False(t.XoaTruoc);
    }

    [Fact]
    public void Sinh_du_lieu_gia_xoa_truoc_va_hat_giong()
    {
        var t = ThamSoDongLenh.PhanTich(["--sinh-du-lieu-gia", "--xoa-truoc", "--hat-giong", "7"]);
        Assert.Null(t.Loi);
        Assert.True(t.XoaTruoc);
        Assert.Equal(7, t.HatGiong);
    }

    [Fact]
    public void Khong_phan_biet_hoa_thuong_va_thu_tu()
    {
        var t = ThamSoDongLenh.PhanTich(["--HAT-GIONG", "0", "--Xoa-Truoc", "--SINH-DU-LIEU-GIA"]);
        Assert.Null(t.Loi);
        Assert.Equal(CheDoChay.SinhDuLieuGia, t.CheDo);
        Assert.Equal(0, t.HatGiong);
    }

    [Fact]
    public void Kiem_tra_du_lieu_gia()
    {
        var t = ThamSoDongLenh.PhanTich(["--kiem-tra-du-lieu-gia"]);
        Assert.Null(t.Loi);
        Assert.Equal(CheDoChay.KiemTraDuLieuGia, t.CheDo);
    }

    [Theory]
    [InlineData("--xoa-truoc")]
    [InlineData("--hat-giong", "5")]
    [InlineData("--tao-db", "--sinh-du-lieu-gia")]
    [InlineData("--tao-db", "--kiem-tra-du-lieu-gia")]
    [InlineData("--sinh-du-lieu-gia", "--kiem-tra-du-lieu-gia")]
    [InlineData("--sinh-du-lieu-gia", "--hat-giong")]
    [InlineData("--sinh-du-lieu-gia", "--hat-giong", "abc")]
    [InlineData("--sinh-du-lieu-gia", "--hat-giong", "-1")]
    [InlineData("--khong-ton-tai")]
    [InlineData("chuoi-1", "chuoi-2")]
    public void Tham_so_sai_tra_loi(params string[] args)
    {
        Assert.NotNull(ThamSoDongLenh.PhanTich(args).Loi);
    }

    [Fact]
    public void Tham_so_khong_bat_dau_bang_gach_la_connection_string()
    {
        var t = ThamSoDongLenh.PhanTich(["Server=localhost;Database=X", "--sinh-du-lieu-gia"]);
        Assert.Null(t.Loi);
        Assert.Equal("Server=localhost;Database=X", t.ConnectionString);
    }

    [Fact]
    public void Tach_batch_theo_GO()
    {
        var batches = DuLieuGia.TachBatch("SELECT 1\nGO\n  go  \nSELECT 2\r\nGO\r\n").ToList();
        Assert.Equal(2, batches.Count);
    }
}
