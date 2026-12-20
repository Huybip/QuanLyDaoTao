using Database;

namespace Database.Tests;

/// <summary>
///     Nhận diện server local cho fixture test tích hợp (Q47). Chỉ đọc chuỗi, không kết nối.
/// </summary>
public class KiemTraServerLocalTests
{
    [Theory]
    [InlineData("localhost")]
    [InlineData("LOCALHOST")]
    [InlineData("localhost,1433")]
    [InlineData(@"localhost\SQLEXPRESS")]
    [InlineData(@"localhost\SQLEXPRESS,1433")]
    [InlineData("127.0.0.1")]
    [InlineData("127.0.0.1,14330")]
    [InlineData(".")]
    [InlineData(@".\SQLEXPRESS")]
    [InlineData(@"(localdb)\MSSQLLocalDB")]
    [InlineData(@"(LocalDB)\v11.0")]
    [InlineData("tcp:localhost,1433")]
    [InlineData("  localhost  ")]
    [InlineData("(local)")]
    [InlineData(@"(LOCAL)\SQLEXPRESS")]
    [InlineData("(local),1433")]
    public void DataSource_local(string dataSource)
    {
        Assert.True(KiemTraServerLocal.LaDataSourceLocal(dataSource));
    }

    [Theory]
    [InlineData("may-chu-chung")]
    [InlineData("may-chu-chung,1433")]
    [InlineData(@"may-chu-chung\SQL2019")]
    [InlineData("10.0.0.5")]
    [InlineData("localhost.congty.vn")]
    [InlineData("mylocalhost")]
    [InlineData("127.0.0.2")]
    [InlineData("")]
    [InlineData(null)]
    public void DataSource_khong_local(string? dataSource)
    {
        Assert.False(KiemTraServerLocal.LaDataSourceLocal(dataSource));
    }

    [Theory]
    [InlineData("Server=localhost;Database=Essoft_test;Trusted_Connection=True", true)]
    [InlineData("Data Source=(localdb)\\MSSQLLocalDB;Initial Catalog=Essoft_test", true)]
    [InlineData("Server=may-chu-chung;Database=Essoft_test;User Id=u;Password=p", false)]
    [InlineData("khong-phai-connection-string", false)]
    [InlineData("", false)]
    [InlineData(null, false)]
    public void ConnectionString(string? connectionString, bool mongDoi)
    {
        Assert.Equal(mongDoi, KiemTraServerLocal.LaServerLocal(connectionString));
    }
}
