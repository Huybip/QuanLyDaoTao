using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class ChucNang
{
    public string ma { get; set; } = "";
    public string ten { get; set; } = "";
    public bool chi_quan_tri { get; set; }
    public bool bat_buoc { get; set; }
}

public class Quyen
{
    public string vai_tro { get; set; } = "";
    public string chuc_nang { get; set; } = "";
}

public class LuuQuyen
{
    [Required, StringLength(30)] public string vai_tro { get; set; } = "";
    [Required, MaxLength(60)] public List<string> chuc_nang { get; set; } = new();
}

public class VaiTroMoi
{
    [Required, RegularExpression("^[A-Z0-9_]{2,30}$", ErrorMessage = "Mã chỉ gồm chữ hoa, số, dấu _.")] public string ma { get; set; } = "";
    [Required, StringLength(100)] public string ten { get; set; } = "";
}
