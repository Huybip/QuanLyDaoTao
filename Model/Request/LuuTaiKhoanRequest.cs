using System.ComponentModel.DataAnnotations;

namespace Model.Request;

public class LuuTaiKhoanRequest
{
    public int id { get; set; } // 0 = tạo mới
    [Required, StringLength(100)] public string ten_dang_nhap { get; set; } = "";
    [Required, StringLength(200)] public string ho_ten { get; set; } = "";
    [StringLength(128)] public string? mat_khau { get; set; } // bỏ trống khi sửa = giữ nguyên
    [Required, MaxLength(15)] public List<string> vai_tro { get; set; } = new();
    [EmailAddress, StringLength(200)] public string? email { get; set; }
    [RegularExpression(@"^\+?[0-9]{8,15}$", ErrorMessage = "Số điện thoại gồm 8 đến 15 chữ số.")] public string? so_dien_thoai { get; set; }
    public bool bi_khoa { get; set; }
}
