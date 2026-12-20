using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class DonVi
{
    [RegularExpression("KHOA|BO_MON")] public string loai { get; set; } = "KHOA";
    public int id { get; set; }
    public int? khoa_id { get; set; }
    [Required, StringLength(20)] public string ma { get; set; } = "";
    [Required, StringLength(200)] public string ten { get; set; } = "";
}

public class GanDonVi
{
    public int tai_khoan_id { get; set; }
    public int? khoa_id { get; set; }
    public int? bo_mon_id { get; set; }
}

public class NhatKy
{
    public long id { get; set; }
    public string? ten_dang_nhap { get; set; }
    public string hanh_dong { get; set; } = "";
    public int doi_tuong_id { get; set; }
    public string? noi_dung { get; set; }
    public DateTime created_time { get; set; }
}
