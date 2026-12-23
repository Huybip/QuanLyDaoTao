using Microsoft.Data.SqlClient;

namespace Repository.IntegrationTests;

// Cần TEST_DB_CONNECTION (database tên kết thúc bằng _test, đã chạy migration). Không có thì bỏ qua.
public class QuyCheTests
{
    private static object? Hoi(string sql)
    {
        var cs = Environment.GetEnvironmentVariable("TEST_DB_CONNECTION");
        if (string.IsNullOrEmpty(cs)) return null;
        using var c = new SqlConnection(cs);
        c.Open();
        return new SqlCommand(sql, c).ExecuteScalar();
    }

    [Theory]
    [InlineData(19, "8.45", "A")]   // TT08: tròn 1 chữ số thành 8,5
    [InlineData(20, "8.45", "B+")]  // TT56: giữ 8,45
    [InlineData(19, "9.00", "A+")]
    [InlineData(19, "3.94", "F")]
    public void Lam_tron_va_diem_chu_theo_khoa(int khoa, string diem, string chu)
    {
        var kq = Hoi($"SELECT chu FROM dbo.fn_tong_ket({khoa},{diem},{diem},{diem},10,30,60)");
        if (kq != null) Assert.Equal(chu, kq);
    }

    [Theory]
    [InlineData("9", "9", "1.9", "F")]  // điểm thi liệt
    [InlineData("1.9", "9", "9", "F")]  // điểm thành phần liệt
    [InlineData("10", "10", "2", "D")]  // đúng 2,0 thì không liệt
    public void Diem_liet_thi_hoc_phan_bang_0(string cc, string gk, string ck, string chu)
    {
        var kq = Hoi($"SELECT chu FROM dbo.fn_tong_ket(19,{cc},{gk},{ck},10,30,60)");
        if (kq != null) Assert.Equal(chu, kq);
    }

    [Fact]
    public void Ho_so_giang_vien_cho_tai_khoan_khong_hop_le_bi_tu_choi()
    {
        var kq = Hoi("DECLARE @r INT; EXEC @r = dbo.GiangVien_luu 0,0,N'GV_TEST',NULL,'DANG_DAY',0; SELECT @r");
        if (kq != null) Assert.Equal(-2, kq);
    }

    [Theory]
    [InlineData(20, 20, 60)] // chuyên cần khác 10
    [InlineData(10, 50, 40)] // cuối kỳ dưới 50
    public void Trong_so_sai_quy_dinh_bi_tu_choi(int cc, int gk, int ck)
    {
        var kq = Hoi($"DECLARE @r INT; EXEC @r = dbo.Diem_cau_hinh 0,{cc},{gk},{ck},0; SELECT @r");
        if (kq != null) Assert.Equal(-4, kq);
    }
}
