using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class PhieuHocPhiDong
{
    public int id { get; set; }
    public string? ma_sv { get; set; }
    public string? ho_ten { get; set; }
    public string? ma_lop { get; set; }
    public string hoc_ky { get; set; } = "";
    public int tong_tin_chi { get; set; }
    public decimal don_gia { get; set; }
    public decimal mien_giam { get; set; }
    public decimal phai_dong { get; set; }
    public decimal da_dong { get; set; }
    public decimal con_no { get; set; }
    public DateTime? han_dong { get; set; }
    public string trang_thai { get; set; } = "";
}

public class KetQuaLap
{
    public int so_moi { get; set; }
    public int so_cap_nhat { get; set; }
    public int so_bo_qua { get; set; }
    public int so_thieu_don_gia { get; set; }
}

public class LapHocPhi
{
    [Required, StringLength(20)] public string hoc_ky { get; set; } = "";
    public DateTime? han_dong { get; set; }
}

public class ThanhToanMoi
{
    [Range(1, 100000000000)] public decimal so_tien { get; set; }
    [Required, RegularExpression("TIEN_MAT|CHUYEN_KHOAN")] public string hinh_thuc { get; set; } = "";
    [StringLength(50)] public string? ma_giao_dich { get; set; }
}

public class DonGiaDong
{
    public int id { get; set; }
    public int? nganh_id { get; set; }
    public string? ten_nganh { get; set; }
    public int? khoa_hoc { get; set; }
    public decimal don_gia { get; set; }
}

public class LuuDonGia
{
    public int id { get; set; }
    public int? nganh_id { get; set; }
    [Range(1, 99)] public int? khoa_hoc { get; set; }
    [Range(1000, 1000000000)] public decimal don_gia { get; set; }
}

public class MienGiamDong
{
    public int id { get; set; }
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string? hoc_ky { get; set; }
    public decimal phan_tram { get; set; }
    public string ly_do { get; set; } = "";
    public string loai { get; set; } = "";
}

public class LuuMienGiam
{
    [Required, RegularExpression("TRUONG|NHA_NUOC")] public string loai { get; set; } = "TRUONG";
    [Required, StringLength(20)] public string ma_sv { get; set; } = "";
    [StringLength(20)] public string? hoc_ky { get; set; }
    [Range(0.01, 100)] public decimal phan_tram { get; set; }
    [Required, StringLength(200)] public string ly_do { get; set; } = "";
}

public class ChanCongNo
{
    public string hoc_ky { get; set; } = "";
    public decimal so_tien_no { get; set; }
    public int so_ngay_qua_han { get; set; }
    public bool chan_dang_ky { get; set; }
    public bool chan_bang_diem { get; set; }
}

public class CongNoBiChan
{
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string? ma_lop { get; set; }
    public string hoc_ky { get; set; } = "";
    public decimal so_tien_no { get; set; }
    public int so_ngay_qua_han { get; set; }
}

public class HuyDoNoDong
{
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public decimal so_tien_no { get; set; }
    public int so_lop { get; set; }
}

public class HuyDoNo
{
    [Required, StringLength(20)] public string hoc_ky { get; set; } = "";
}

public class KhoiPhucDoNo
{
    [Required, StringLength(20)] public string hoc_ky { get; set; } = "";
    [Required, StringLength(20)] public string ma_sv { get; set; } = "";
}

public class MienTruDong
{
    public int id { get; set; }
    public string ma_sv { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public DateTime den_ngay { get; set; }
    public string ly_do { get; set; } = "";
}

public class LuuMienTru
{
    [Required, StringLength(20)] public string ma_sv { get; set; } = "";
    public DateTime den_ngay { get; set; }
    [Required, StringLength(200)] public string ly_do { get; set; } = "";
}

public class BangDiemDong
{
    public string hoc_ky { get; set; } = "";
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public int so_tin_chi { get; set; }
    public decimal? tong_ket { get; set; }
    public string? chu { get; set; }
    public decimal? he4 { get; set; }
}
