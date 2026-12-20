using System.ComponentModel.DataAnnotations;

namespace Model.Table;

public class DaoTaoDong
{
    public int id { get; set; }
    public string ma { get; set; } = "";
    public string? ten { get; set; }
    public int cha_id { get; set; }
    public string? ten_cha { get; set; }
    public int? so { get; set; }
    public string? hoc_ky { get; set; }
    public int? giang_vien_id { get; set; }
    public string? ten_giang_vien { get; set; }
    public string? trang_thai { get; set; }
}

public class LuaChon
{
    public string nhom { get; set; } = "";
    public int id { get; set; }
    public string ten { get; set; } = "";
}

public class LuuDaoTao
{
    public int id { get; set; }
    [Required, StringLength(20)] public string ma { get; set; } = "";
    [StringLength(200)] public string? ten { get; set; }
    public int cha_id { get; set; }
    [Range(1, 500)] public int? so { get; set; }
    [StringLength(20)] public string? hoc_ky { get; set; }
    public int? giang_vien_id { get; set; }
}
