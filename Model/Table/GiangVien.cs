using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class GiangVienDong
{
    public int id { get; set; }
    public int tai_khoan_id { get; set; }
    public string ma_gv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string? ten_bo_mon { get; set; }
    public string? hoc_vi { get; set; }
    public string trang_thai { get; set; } = "";
    public string? hoc_ky { get; set; }
    public int so_lop { get; set; }
    public int tong_tin_chi { get; set; }
}

public class LuuGiangVien
{
    public int id { get; set; }
    public int tai_khoan_id { get; set; }
    [Required, StringLength(20)] public string ma_gv { get; set; } = "";
    [StringLength(50)] public string? hoc_vi { get; set; }
    [Required, RegularExpression("DANG_DAY|NGHI_PHEP|NGHI_VIEC")] public string trang_thai { get; set; } = "DANG_DAY";
}
