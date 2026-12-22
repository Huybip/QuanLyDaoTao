using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class XetTotNghiepDong
{
    public int sinh_vien_id { get; set; }
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string ma_lop { get; set; } = "";
    public string ten_nganh { get; set; } = "";
    public int khoa_hoc { get; set; }
    public int tc_tl { get; set; }
    public int tin_chi_toi_thieu { get; set; }
    public decimal? gpa_tl { get; set; }
    public string? xep_loai { get; set; }
    public decimal tong_no { get; set; }
    public bool ngoai_ngu { get; set; }
    public bool tin_hoc { get; set; }
    public bool du_dieu_kien { get; set; }
    public bool dung_han { get; set; }
    public string? ly_do { get; set; }
}

public class TotNghiepDong
{
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string ma_lop { get; set; } = "";
    public string ten_nganh { get; set; } = "";
    public DateTime ngay_cong_nhan { get; set; }
    public string so_quyet_dinh { get; set; } = "";
    public decimal? gpa_tl { get; set; }
    public int tin_chi_tich_luy { get; set; }
    public string? xep_loai { get; set; }
    public bool dung_han { get; set; }
}

public class YeuCauNganh
{
    public int id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public string ten_khoa { get; set; } = "";
    public int tin_chi_toi_thieu { get; set; }
    public int tin_chi_tu_chon_toi_thieu { get; set; }
    public decimal so_nam_chuan { get; set; }
}

public class LuuYeuCauNganh
{
    public int id { get; set; }
    [Range(1, 400)] public int tin_chi_toi_thieu { get; set; }
    [Range(1, 8)] public decimal so_nam_chuan { get; set; }
}

public class LuuChuanDauRa
{
    [Required, StringLength(20)] public string ma_sv { get; set; } = "";
    public bool ngoai_ngu { get; set; }
    public bool tin_hoc { get; set; }
    [StringLength(200)] public string? ghi_chu { get; set; }
}

public class CongNhanTotNghiep
{
    [Required, MinLength(1), MaxLength(500)] public List<int> sinh_vien_ids { get; set; } = new();
    [Required, StringLength(50)] public string so_quyet_dinh { get; set; } = "";
    public DateTime ngay { get; set; }
}

public class KetQuaCongNhan
{
    public int so_cong_nhan { get; set; }
    public int so_bo_qua { get; set; }
}
