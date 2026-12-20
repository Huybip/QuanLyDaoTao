using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class LichThiDong
{
    public int id { get; set; }
    public int lop_id { get; set; }
    public string ma_lop { get; set; } = "";
    public string ten { get; set; } = "";
    public string hoc_ky { get; set; } = "";
    public DateTime ngay_thi { get; set; }
    public int ca_thi { get; set; }
    public string gio_bat_dau { get; set; } = "";
    public int thoi_luong_phut { get; set; }
    public string hinh_thuc { get; set; } = "";
    public string trang_thai { get; set; } = "";
    public int si_so { get; set; }
    public int so_phong { get; set; }
    public int so_xep { get; set; }
    public string? phong { get; set; }
    public string? phong_cua_toi { get; set; }
    public int? so_bao_danh { get; set; }
}

public class ThiSinhDong
{
    public int so_bao_danh { get; set; }
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string phong { get; set; } = "";
}

public class LuuLichThi
{
    public int id { get; set; }
    public int lop_id { get; set; }
    public DateTime ngay_thi { get; set; }
    [Range(1, 20)] public int ca_thi { get; set; }
    [Required, StringLength(50)] public string hinh_thuc { get; set; } = "";
}

public class XepPhongThi
{
    [Required, MinLength(1), MaxLength(40)] public List<int> phong_ids { get; set; } = new();
}
