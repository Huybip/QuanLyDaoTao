using System.Globalization;
using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace Service.ThanhToan;

public sealed record VnPayCauHinh(string MaThuongNhan, string BiMat, string UrlQuayLai)
{
    public const string UrlSandbox = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html";

    public static VnPayCauHinh? DocTuMoiTruong()
    {
        var maThuongNhan = Environment.GetEnvironmentVariable("ESSOFT_VNPAY_TMN_CODE")?.Trim();
        var biMat = Environment.GetEnvironmentVariable("ESSOFT_VNPAY_HASH_SECRET");
        var urlQuayLai = Environment.GetEnvironmentVariable("ESSOFT_VNPAY_RETURN_URL")?.Trim();

        if (string.IsNullOrWhiteSpace(maThuongNhan) ||
            string.IsNullOrWhiteSpace(biMat) ||
            biMat.Length < 32 ||
            !Uri.TryCreate(urlQuayLai, UriKind.Absolute, out var uri) ||
            uri.Scheme != Uri.UriSchemeHttps ||
            !string.IsNullOrEmpty(uri.UserInfo))
        {
            return null;
        }

        return new VnPayCauHinh(maThuongNhan, biMat, urlQuayLai!);
    }
}

public static class VnPay
{
    public static string TaoUrl(string urlCong, IReadOnlyDictionary<string, string> thamSo, string biMat)
    {
        var chuoiKy = TaoChuoiKy(thamSo);
        using var hmac = new HMACSHA512(Encoding.UTF8.GetBytes(biMat));
        var chuKy = Convert.ToHexString(hmac.ComputeHash(Encoding.UTF8.GetBytes(chuoiKy)));
        var query = string.Join("&", thamSo
            .OrderBy(x => x.Key, StringComparer.Ordinal)
            .Select(x => $"{WebUtility.UrlEncode(x.Key)}={WebUtility.UrlEncode(x.Value)}"));

        return $"{urlCong}?{query}&vnp_SecureHash={chuKy}";
    }

    public static bool ChuKyHopLe(IReadOnlyDictionary<string, string> thamSo, string biMat)
    {
        if (!thamSo.TryGetValue("vnp_SecureHash", out var chuKy) || chuKy.Length != 128)
        {
            return false;
        }

        byte[] chuKyNhan;
        try
        {
            chuKyNhan = Convert.FromHexString(chuKy);
        }
        catch (FormatException)
        {
            return false;
        }

        using var hmac = new HMACSHA512(Encoding.UTF8.GetBytes(biMat));
        var chuKyMong = hmac.ComputeHash(Encoding.UTF8.GetBytes(TaoChuoiKy(thamSo)));
        return CryptographicOperations.FixedTimeEquals(chuKyMong, chuKyNhan);
    }

    public static bool SoTienHopLe(string? soTienVnPay, decimal soTienVnd)
    {
        return soTienVnd > 0 &&
            soTienVnd == decimal.Truncate(soTienVnd) &&
            soTienVnd <= long.MaxValue / 100m &&
            long.TryParse(soTienVnPay, NumberStyles.None, CultureInfo.InvariantCulture, out var soTien) &&
            soTien == (long)(soTienVnd * 100m);
    }

    private static string TaoChuoiKy(IReadOnlyDictionary<string, string> thamSo)
    {
        return string.Join("&", thamSo
            .Where(x => x.Key is not ("vnp_SecureHash" or "vnp_SecureHashType"))
            .OrderBy(x => x.Key, StringComparer.Ordinal)
            .Select(x => $"{WebUtility.UrlEncode(x.Key)}={WebUtility.UrlEncode(x.Value)}"));
    }
}
