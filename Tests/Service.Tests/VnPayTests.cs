using System.Net;
using Service.ThanhToan;

namespace Service.Tests;

public class VnPayTests
{
    private const string BiMat = "khoa-bi-mat-vnpay-thu-nghiem-co-32-ky-tu";

    [Fact]
    public void Tao_url_ky_tham_so_va_tu_choi_khi_du_lieu_bi_sua()
    {
        var thamSo = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["vnp_Amount"] = "50000000",
            ["vnp_OrderInfo"] = "Hoc phi + tieng Viet",
            ["vnp_SecureHashType"] = "HmacSHA512",
            ["vnp_TxnRef"] = "ESS260101ABC"
        };

        var url = VnPay.TaoUrl("https://sandbox.vnpayment.vn/paymentv2/vpcpay.html", thamSo, BiMat);
        var giaTri = new Uri(url).Query.TrimStart('?')
            .Split('&', StringSplitOptions.RemoveEmptyEntries)
            .Select(x => x.Split('=', 2))
            .ToDictionary(x => WebUtility.UrlDecode(x[0]), x => WebUtility.UrlDecode(x[1]), StringComparer.Ordinal);

        Assert.True(VnPay.ChuKyHopLe(giaTri, BiMat));
        giaTri["vnp_Amount"] = "50000001";
        Assert.False(VnPay.ChuKyHopLe(giaTri, BiMat));
    }

    [Theory]
    [InlineData("50000000", 500000, true)]
    [InlineData("50000001", 500000, false)]
    [InlineData("50000000", 500000.5, false)]
    [InlineData("-50000000", 500000, false)]
    public void Kiem_tra_tien_vnd(string soTienVnPay, decimal soTienVnd, bool hopLe)
    {
        Assert.Equal(hopLe, VnPay.SoTienHopLe(soTienVnPay, soTienVnd));
    }
}
