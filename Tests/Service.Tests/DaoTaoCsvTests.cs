using Model.Table;
using Service.Core;

namespace Service.Tests;

public class DaoTaoCsvTests
{
    [Fact]
    public void Chan_cong_thuc_excel_va_thoat_dau_nhay()
    {
        var csv = DaoTaoService.Csv(new[] { new DaoTaoDong { ma = "=1+1", ten = "A \"B\"" } });
        Assert.Contains("\"'=1+1\",\"A \"\"B\"\"\"", csv);
    }
}
