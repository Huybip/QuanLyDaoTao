using System.ComponentModel.DataAnnotations;

namespace Model.Request;

public class DangNhapRequest
{
    [Required, StringLength(100)] public string ten_dang_nhap { get; set; } = "";
    [Required, StringLength(128)] public string mat_khau { get; set; } = "";
}
