using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class Phong
{
    public int id { get; set; }
    [Required, StringLength(20)] public string ma { get; set; } = "";
    [Required, StringLength(200)] public string ten { get; set; } = "";
    [Range(1, 1000)] public int suc_chua { get; set; }
}

public class LichDong
{
    public int id { get; set; }
    public int lop_id { get; set; }
    public string ma_lop { get; set; } = "";
    public string ten { get; set; } = "";
    public string hoc_ky { get; set; } = "";
    public int thu { get; set; }
    public int tiet_bat_dau { get; set; }
    public int so_tiet { get; set; }
    public int phong_id { get; set; }
    public string ma_phong { get; set; } = "";
    public string? giang_vien { get; set; }
}

public class LuuLich
{
    public int id { get; set; }
    public int lop_id { get; set; }
    [Range(2, 8)] public int thu { get; set; }
    [Range(1, 14)] public int tiet_bat_dau { get; set; }
    [Range(1, 6)] public int so_tiet { get; set; }
    public int phong_id { get; set; }
}
