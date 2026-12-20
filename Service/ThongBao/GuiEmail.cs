using System.Net;
using System.Net.Mail;
using System.Text;
using Contract.Service.Core;
using Model.Table;

namespace Service.ThongBao;

/// <summary>
/// Gửi email qua SMTP. Cấu hình bằng biến môi trường: ESSOFT_SMTP_HOST, ESSOFT_SMTP_FROM (bắt buộc),
/// ESSOFT_SMTP_PORT (mặc định 587), ESSOFT_SMTP_SSL (mặc định bật, đặt false để tắt), ESSOFT_SMTP_USER, ESSOFT_SMTP_PASSWORD.
/// </summary>
public sealed class GuiEmail : INguoiGui
{
    private static string? Env(string ten) => Environment.GetEnvironmentVariable(ten);

    public string Kenh => "EMAIL";

    public bool DaCauHinh => !string.IsNullOrWhiteSpace(Env("ESSOFT_SMTP_HOST")) && !string.IsNullOrWhiteSpace(Env("ESSOFT_SMTP_FROM"));

    public async Task GuiAsync(ThongBaoGui tb, CancellationToken ct)
    {
        var port = int.TryParse(Env("ESSOFT_SMTP_PORT"), out var p) ? p : 587;
        using var client = new SmtpClient(Env("ESSOFT_SMTP_HOST"), port)
        {
            EnableSsl = !string.Equals(Env("ESSOFT_SMTP_SSL"), "false", StringComparison.OrdinalIgnoreCase),
            DeliveryMethod = SmtpDeliveryMethod.Network
        };
        var user = Env("ESSOFT_SMTP_USER");
        if (!string.IsNullOrEmpty(user)) client.Credentials = new NetworkCredential(user, Env("ESSOFT_SMTP_PASSWORD"));

        // MailAddress ném FormatException nếu địa chỉ sai; tiêu đề không được chứa xuống dòng
        using var mail = new MailMessage(new MailAddress(Env("ESSOFT_SMTP_FROM")!), new MailAddress(tb.dia_chi))
        {
            Subject = tb.tieu_de.Replace('\r', ' ').Replace('\n', ' '),
            Body = tb.noi_dung,
            SubjectEncoding = Encoding.UTF8,
            BodyEncoding = Encoding.UTF8
        };
        await client.SendMailAsync(mail, ct);
    }
}

public static class NguoiGuiMacDinh
{
    /// <summary>SMS chưa có nhà cung cấp nên chưa có người gửi SMS: thông báo SMS nằm trong hàng đợi cho đến khi có.</summary>
    public static IReadOnlyList<INguoiGui> Tao() => new INguoiGui[] { new GuiEmail() };
}
