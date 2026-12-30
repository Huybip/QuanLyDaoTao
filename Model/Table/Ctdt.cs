using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class CtdtDong
{
    public int hoc_phan_id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int so_tin_chi { get; set; }
    public string loai { get; set; } = "";
    public int? hoc_ky_goi_y { get; set; }
    public int? nhom_id { get; set; }
    public string? nhom { get; set; }
    public int tin_chi_tu_chon_toi_thieu { get; set; }
    public string? tien_quyet { get; set; }
}

public class TienQuyetDong
{
    public int hoc_phan_id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int tien_quyet_id { get; set; }
    public string ma_tien_quyet { get; set; } = "";
    public string ten_tien_quyet { get; set; } = "";
    public string loai { get; set; } = "";
}

public class TienDoDong
{
    public string? nhom { get; set; }
    public int? so_mon_toi_thieu { get; set; }
    public int? tin_chi_nhom { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int so_tin_chi { get; set; }
    public string loai { get; set; } = "";
    public int? hoc_ky_goi_y { get; set; }
    public string ten_nganh { get; set; } = "";
    public int tin_chi_toi_thieu { get; set; }
    public int tin_chi_tu_chon_toi_thieu { get; set; }
    public string? tien_quyet { get; set; }
    public decimal? tong_ket { get; set; }
    public string? chu { get; set; }
    public string trang_thai { get; set; } = "";
    public bool du_tien_quyet { get; set; }
}

public class NhomTuChon
{
    public int id { get; set; }
    public int nganh_id { get; set; }
    [Range(0, 99)] public int khoa_hoc { get; set; }
    [Required, StringLength(100)] public string ten { get; set; } = "";
    [Range(0, 50)] public int so_mon_toi_thieu { get; set; }
    [Range(0, 200)] public int tin_chi_toi_thieu { get; set; }
}

public class SaoChepCtdt
{
    public int nganh_id { get; set; }
    [Range(0, 99)] public int tu_khoa { get; set; }
    [Range(0, 99)] public int den_khoa { get; set; }
}

public class LuuCtdt
{
    [Range(0, 99)] public int khoa_hoc { get; set; }
    public int? nhom_id { get; set; }
    public int nganh_id { get; set; }
    public int hoc_phan_id { get; set; }
    [Required, RegularExpression("BAT_BUOC|TU_CHON")] public string loai { get; set; } = "";
    [Range(1, 16)] public int? hoc_ky_goi_y { get; set; }
}

public class LuuTuChon
{
    public int nganh_id { get; set; }
    [Range(0, 200)] public int tin_chi { get; set; }
}

public class LuuTienQuyet
{
    public int hoc_phan_id { get; set; }
    public int tien_quyet_id { get; set; }
    [Required, RegularExpression("DAT|HOC_TRUOC")] public string loai { get; set; } = "DAT";
}
