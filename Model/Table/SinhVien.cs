using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class LopHc
{
    public int id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int nganh_id { get; set; }
    public string? ten_nganh { get; set; }
    public int khoa_hoc { get; set; }
    public int? co_van_id { get; set; }
    public string? ten_co_van { get; set; }
    public int si_so { get; set; }
}

public class LuuLopHc
{
    public int id { get; set; }
    [Required, StringLength(20)] public string ma { get; set; } = "";
    [Required, StringLength(200)] public string ten { get; set; } = "";
    public int nganh_id { get; set; }
    [Range(1, 99)] public int khoa_hoc { get; set; }
    public int? co_van_id { get; set; }
}

public class SinhVienDong
{
    public int id { get; set; }
    public int tai_khoan_id { get; set; }
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public int lop_id { get; set; }
    public string ma_lop { get; set; } = "";
    public string ten_nganh { get; set; } = "";
    public int khoa_hoc { get; set; }
    public string? ten_co_van { get; set; }
    public string trang_thai { get; set; } = "";
}

public class LuuSinhVien
{
    public int id { get; set; }
    public int tai_khoan_id { get; set; }
    [Required, StringLength(20)] public string ma_sv { get; set; } = "";
    public int lop_id { get; set; }
    [Required, RegularExpression("DANG_HOC|BAO_LUU|THOI_HOC|TOT_NGHIEP")] public string trang_thai { get; set; } = "DANG_HOC";
}
