using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class DiemLop
{
    public int id { get; set; }
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public string hoc_ky { get; set; } = "";
    public int so_tin_chi { get; set; }
    public int trong_so_cc { get; set; }
    public int trong_so_gk { get; set; }
    public int trong_so_ck { get; set; }
    public string trang_thai_diem { get; set; } = "";
    public int si_so { get; set; }
    public bool la_giang_vien { get; set; }
}

public class DiemDong
{
    public int dang_ky_id { get; set; }
    public string? ten_dang_nhap { get; set; }
    public string? ho_ten { get; set; }
    public string? ma_lop { get; set; }
    public string? ten { get; set; }
    public string? hoc_ky { get; set; }
    public int? so_tin_chi { get; set; }
    public decimal? diem_cc { get; set; }
    public decimal? diem_gk { get; set; }
    public decimal? diem_ck { get; set; }
    public decimal? tong_ket { get; set; }
    public string? chu { get; set; }
    public decimal? he4 { get; set; }
}

public class DiemNhap
{
    public int id { get; set; }
    [Range(0d, 10d)] public decimal? cc { get; set; }
    [Range(0d, 10d)] public decimal? gk { get; set; }
    [Range(0d, 10d)] public decimal? ck { get; set; }
}

public class TrongSo
{
    [Range(0, 100)] public int cc { get; set; }
    [Range(0, 100)] public int gk { get; set; }
    [Range(0, 100)] public int ck { get; set; }
}
