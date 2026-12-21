using Service.Utils;

namespace Service.Tests;

public class CsvAnToanTests
{
    [Fact]
    public void Chan_cong_thuc_dau_nhay_kep_va_so_theo_dau_cham()
    {
        Assert.Equal("\"'=1+1\",\"A \"\"B\"\"\",\"7.5\"", CsvAnToan.Dong("=1+1", "A \"B\"", 7.5m));
    }
}
