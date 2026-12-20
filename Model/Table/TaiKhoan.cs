using Model.Base;

namespace Model.Table;

public class TaiKhoan : modify_infor
{
    public int id { get; set; }
    public string ten_dang_nhap { get; set; } = "";
    public string mat_khau_hash { get; set; } = "";
    public string ho_ten { get; set; } = "";
    public string? vai_tro { get; set; } // các mã, cách nhau dấu phẩy
    public bool dang_khoa { get; set; }
    public bool bi_khoa { get; set; }
    public int phien_ban { get; set; }
    public int total_count { get; set; }
    public string? email { get; set; }
    public string? so_dien_thoai { get; set; }
    public int? khoa_id { get; set; }
    public int? bo_mon_id { get; set; }
}

public class VaiTro
{
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
}
