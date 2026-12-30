using System.Globalization;
using System.Security.Claims;
using System.Text.Json;
using Contract.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model.Table;
using Service.ThanhToan;
using WebApi.Filters;

namespace WebApi.Controllers;

[Route("api/thanh-toan")]
public class ThanhToanController : BaseController
{
    private readonly IWebHostEnvironment _env;
    private readonly ILogger<ThanhToanController> _logger;

    public ThanhToanController(IServiceWrapper serviceWrapper, IWebHostEnvironment env, ILogger<ThanhToanController> logger) : base(serviceWrapper)
    {
        _env = env;
        _logger = logger;
    }

    private int Toi => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Cổng giả lập chỉ bật khi chạy Development và có bí mật; ngoài ra chưa có cổng nào
    private string? BiMatGiaLap => _env.IsDevelopment() ? GiaLap.BiMat : null;

    private ContentResult KetQua(int kq) => kq switch
    {
        1 => OK(),
        -3 => BadRequest("Số tiền không khớp với giao dịch."),
        -4 => BadRequest("Kết quả mâu thuẫn với kết quả đã nhận."),
        -9 => BadRequest("Chữ ký không hợp lệ."),
        _ => BadRequest("Không tìm thấy giao dịch.")
    };

    private IReadOnlyDictionary<string, string>? DocThamSoVnPay()
    {
        var thamSo = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var cap in Request.Query)
        {
            if (cap.Value.Count != 1 || !thamSo.TryAdd(cap.Key, cap.Value[0] ?? ""))
            {
                return null;
            }
        }

        return thamSo;
    }

    private static ContentResult IpnTraLoi(string ma, string thongDiep) => new()
    {
        ContentType = "application/json",
        StatusCode = StatusCodes.Status200OK,
        Content = JsonSerializer.Serialize(new { RspCode = ma, Message = thongDiep })
    };

    [HttpGet("phuong-thuc")]
    [Quyen("TAI_CHINH")]
    public ContentResult PhuongThuc() => OK(new
    {
        vnpay_kha_dung = VnPayCauHinh.DocTuMoiTruong() is not null,
        gia_lap_kha_dung = BiMatGiaLap is not null
    });

    [HttpPost("tao")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> Tao(TaoGiaoDich t)
    {
        if (BiMatGiaLap is null) return BadRequest("Chưa cấu hình cổng thanh toán.");
        var gd = await _serviceWrapper.Core.GiaoDich.TaoAsync(t.phieu_id, Toi, "GIA_LAP");
        return gd is null ? BadRequest("Không tạo được giao dịch: phiếu không phải của bạn hoặc đã hết nợ.") : OK(new { gd.ma_giao_dich, gd.so_tien, gia_lap = true });
    }

    [HttpPost("tao/vnpay")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> TaoVnPay(TaoGiaoDich t)
    {
        var cauHinh = VnPayCauHinh.DocTuMoiTruong();
        if (cauHinh is null) return BadRequest("VNPay chưa được cấu hình đầy đủ.");

        var gd = await _serviceWrapper.Core.GiaoDich.TaoAsync(t.phieu_id, Toi, "VNPAY");
        if (gd is null) return BadRequest("Không tạo được giao dịch: phiếu không phải của bạn hoặc đã hết nợ.");
        if (gd.so_tien <= 0 || gd.so_tien != decimal.Truncate(gd.so_tien) || gd.so_tien > long.MaxValue / 100m)
            return BadRequest("Số tiền giao dịch không hợp lệ để thanh toán qua VNPay.");

        var gioVietNam = DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(7));
        var thamSo = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["vnp_Version"] = "2.1.0",
            ["vnp_Command"] = "pay",
            ["vnp_TmnCode"] = cauHinh.MaThuongNhan,
            ["vnp_Amount"] = ((long)(gd.so_tien * 100m)).ToString(CultureInfo.InvariantCulture),
            ["vnp_CurrCode"] = "VND",
            ["vnp_TxnRef"] = gd.ma_giao_dich,
            ["vnp_OrderInfo"] = $"Thanh toan hoc phi {gd.ma_giao_dich}",
            ["vnp_OrderType"] = "other",
            ["vnp_Locale"] = "vn",
            ["vnp_ReturnUrl"] = cauHinh.UrlQuayLai,
            ["vnp_IpAddr"] = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1",
            ["vnp_CreateDate"] = gioVietNam.ToString("yyyyMMddHHmmss", CultureInfo.InvariantCulture),
            ["vnp_ExpireDate"] = gioVietNam.AddMinutes(15).ToString("yyyyMMddHHmmss", CultureInfo.InvariantCulture),
            ["vnp_SecureHashType"] = "HmacSHA512"
        };

        return OK(new { gd.ma_giao_dich, url = VnPay.TaoUrl(VnPayCauHinh.UrlSandbox, thamSo, cauHinh.BiMat) });
    }

    // Nút "cổng giả lập" của giao diện thử: server tự ký và gửi kết quả vào đúng đường xử lý của IPN
    [HttpPost("gia-lap/{ma}/{ket_qua}")]
    [Quyen("TAI_CHINH")]
    public async Task<ContentResult> GiaLapKetQua(string ma, string ket_qua)
    {
        var bm = BiMatGiaLap;
        if (bm is null || ket_qua is not ("thanh-cong" or "that-bai")) return BadRequest("Cổng giả lập chưa bật.");
        return KetQua(await _serviceWrapper.Core.GiaoDich.GiaLapAsync(ma, ket_qua == "thanh-cong", Toi, bm));
    }

    // Cổng gọi vào (không có phiên đăng nhập): bảo vệ bằng chữ ký, số tiền phải khớp, chạy lại không ghi hai lần
    [AllowAnonymous]
    [HttpPost("ipn/gia-lap")]
    public async Task<ContentResult> Ipn(IpnGiaLap ipn)
    {
        var bm = BiMatGiaLap;
        return bm is null ? BadRequest("Cổng giả lập chưa bật.") : KetQua(await _serviceWrapper.Core.GiaoDich.NhanIpnGiaLapAsync(ipn, bm));
    }

    [AllowAnonymous]
    [HttpGet("ipn/vnpay")]
    public async Task<ContentResult> IpnVnPay()
    {
        var cauHinh = VnPayCauHinh.DocTuMoiTruong();
        var thamSo = DocThamSoVnPay();
        if (cauHinh is null || thamSo is null) return IpnTraLoi("99", "Invalid request");
        if (!VnPay.ChuKyHopLe(thamSo, cauHinh.BiMat)) return IpnTraLoi("97", "Invalid signature");
        if (!thamSo.TryGetValue("vnp_TmnCode", out var maThuongNhan) || maThuongNhan != cauHinh.MaThuongNhan)
            return IpnTraLoi("99", "Invalid merchant");
        if (!thamSo.TryGetValue("vnp_TxnRef", out var maGiaoDich) ||
            string.IsNullOrWhiteSpace(maGiaoDich) ||
            maGiaoDich.Length > 40 ||
            !thamSo.TryGetValue("vnp_Amount", out var soTienVnPay) ||
            !thamSo.TryGetValue("vnp_CurrCode", out var maTienTe) ||
            !thamSo.TryGetValue("vnp_ResponseCode", out var maPhanHoi) ||
            !thamSo.TryGetValue("vnp_TransactionStatus", out var trangThai) ||
            !thamSo.TryGetValue("vnp_TransactionNo", out var maGiaoDichNcc))
        {
            return IpnTraLoi("99", "Invalid request");
        }
        if (maTienTe != "VND" ||
            maPhanHoi.Length != 2 ||
            trangThai.Length != 2 ||
            !maPhanHoi.All(char.IsAsciiDigit) ||
            !trangThai.All(char.IsAsciiDigit))
            return IpnTraLoi("99", "Invalid request");

        if (maPhanHoi == "07" || trangThai == "07")
        {
            _logger.LogWarning("VNPay reported a suspected transaction for {TransactionReference}; manual review is required.", maGiaoDich);
            return IpnTraLoi("99", "Transaction requires manual review");
        }

        if ((maPhanHoi == "00") != (trangThai == "00"))
        {
            _logger.LogWarning("VNPay returned an inconsistent outcome for {TransactionReference}: response {ResponseCode}, transaction status {TransactionStatus}.", maGiaoDich, maPhanHoi, trangThai);
            return IpnTraLoi("99", "Transaction outcome is not final");
        }

        var gd = await _serviceWrapper.Core.GiaoDich.LayAsync(maGiaoDich);
        if (gd is null) return IpnTraLoi("01", "Order not found");
        if (!VnPay.SoTienHopLe(soTienVnPay, gd.so_tien)) return IpnTraLoi("04", "Invalid amount");
        if (maGiaoDichNcc.Length > 60 || (maPhanHoi == "00" && trangThai == "00" && string.IsNullOrWhiteSpace(maGiaoDichNcc)))
            return IpnTraLoi("99", "Invalid transaction reference");

        var thanhCong = maPhanHoi == "00" && trangThai == "00";
        var ketQua = await _serviceWrapper.Core.GiaoDich.XacNhanAsync(maGiaoDich, (long)gd.so_tien, thanhCong, maGiaoDichNcc);
        return ketQua switch
        {
            1 => IpnTraLoi("00", "Confirm Success"),
            -2 => IpnTraLoi("01", "Order not found"),
            -3 => IpnTraLoi("04", "Invalid amount"),
            -4 => IpnTraLoi("02", "Order already confirmed"),
            _ => IpnTraLoi("99", "Unknown error")
        };
    }

    [AllowAnonymous]
    [HttpGet("vnpay/return")]
    public IActionResult ReturnVnPay()
    {
        var cauHinh = VnPayCauHinh.DocTuMoiTruong();
        var thamSo = DocThamSoVnPay();
        if (cauHinh is null || thamSo is null ||
            !VnPay.ChuKyHopLe(thamSo, cauHinh.BiMat) ||
            !thamSo.TryGetValue("vnp_TmnCode", out var maThuongNhan) ||
            maThuongNhan != cauHinh.MaThuongNhan)
        {
            return BadRequest("Không xác thực được kết quả trả về từ VNPay.");
        }

        return Redirect("/?thanh-toan=vnpay");
    }

    [HttpGet("giao-dich")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> DanhSach(string? trang_thai) => OK(await _serviceWrapper.Core.GiaoDich.DanhSachAsync(trang_thai));

    [HttpPost("giao-dich/het-han")]
    [Quyen("TAI_CHINH_SUA")]
    public async Task<ContentResult> HetHan() => OK(new { so_giao_dich = await _serviceWrapper.Core.GiaoDich.HetHanAsync() });
}
