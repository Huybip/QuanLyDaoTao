using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class DotDangKy
{
    public int id { get; set; }
    [Required, StringLength(20)] public string hoc_ky { get; set; } = "";
    public DateTime tu_ngay { get; set; }
    public DateTime den_ngay { get; set; }
    [Range(1, 50)] public int tin_chi_toi_da { get; set; }
}

public class LopDangKy
{
    public int lop_id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int so_tin_chi { get; set; }
    public string hoc_ky { get; set; } = "";
    public int si_so_toi_da { get; set; }
    public int da_dang_ky { get; set; }
    public string? giang_vien { get; set; }
    public string? lich { get; set; }
    public bool da_chon { get; set; }
    public bool dang_mo { get; set; }
    public int? tin_chi_toi_da { get; set; }
}
