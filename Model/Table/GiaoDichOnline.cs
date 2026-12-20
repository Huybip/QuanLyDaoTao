using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class GiaoDichMoi
{
    public string ma_giao_dich { get; set; } = "";
    public decimal so_tien { get; set; }
}

public class GiaoDichChiTiet
{
    public int sinh_vien_id { get; set; }
    public decimal so_tien { get; set; }
    public string trang_thai { get; set; } = "";
}

public class GiaoDichOnlineDong
{
    public int id { get; set; }
    public string ma_giao_dich { get; set; } = "";
    public string? ma_sv { get; set; }
    public string? ho_ten { get; set; }
    public string hoc_ky { get; set; } = "";
    public decimal so_tien { get; set; }
    public string nha_cung_cap { get; set; } = "";
    public string trang_thai { get; set; } = "";
    public string? ma_giao_dich_ncc { get; set; }
    public DateTime created_time { get; set; }
    public DateTime? hoan_tat_time { get; set; }
}

public class TaoGiaoDich
{
    public int phieu_id { get; set; }
}

/// <summary>Kết quả cổng giả lập gửi về (giống IPN của cổng thật): ket_qua là OK hoặc LOI, sig là HMAC-SHA256.</summary>
public class IpnGiaLap
{
    [Required, StringLength(40)] public string ma { get; set; } = "";
    public long so_tien { get; set; }
    [Required, RegularExpression("OK|LOI")] public string ket_qua { get; set; } = "";
    [Required, StringLength(60)] public string ma_ncc { get; set; } = "";
    [Required, StringLength(128)] public string sig { get; set; } = "";
}
