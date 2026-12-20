using System.Security.Cryptography;
using System.Text;

namespace Service.ThanhToan;

/// <summary>
/// Cổng thanh toán giả lập chỉ để thử trên máy dev. Chữ ký HMAC-SHA256 của "ma|so_tien|ket_qua|ma_ncc".
/// Cổng thật (VNPay, MoMo...) thay bằng bộ nối riêng theo tài liệu của họ; phần ghi giao dịch trong database dùng chung.
/// Bí mật lấy từ biến môi trường ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT (từ 32 ký tự); không đặt thì cổng này tắt.
/// </summary>
public static class GiaLap
{
    public static string? BiMat =>
        Environment.GetEnvironmentVariable("ESSOFT_THANH_TOAN_GIA_LAP_BI_MAT") is { Length: >= 32 } s ? s : null;

    public static string Ky(string biMat, string ma, long soTien, string ketQua, string maNcc)
    {
        using var h = new HMACSHA256(Encoding.UTF8.GetBytes(biMat));
        return Convert.ToHexString(h.ComputeHash(Encoding.UTF8.GetBytes($"{ma}|{soTien}|{ketQua}|{maNcc}"))).ToLowerInvariant();
    }

    public static bool Dung(string biMat, string ma, long soTien, string ketQua, string maNcc, string chuKy)
    {
        var mong = Encoding.UTF8.GetBytes(Ky(biMat, ma, soTien, ketQua, maNcc));
        var thuc = Encoding.UTF8.GetBytes(chuKy.ToLowerInvariant());
        return CryptographicOperations.FixedTimeEquals(mong, thuc);
    }
}
