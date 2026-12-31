namespace Model.Table;

public class CauHinhHocVuDong
{
    public int khoa_hoc { get; set; }
    public string ma { get; set; } = "";
    public string mo_ta { get; set; } = "";
    public string nhom { get; set; } = "";
    public decimal gia_tri_mac_dinh { get; set; }
    public decimal gia_tri { get; set; }
    public bool ghi_de { get; set; }
}

public class LuuCauHinhHocVu
{
    [System.ComponentModel.DataAnnotations.Range(1, 99)]
    public int khoa_hoc { get; set; }

    [System.ComponentModel.DataAnnotations.Required, System.ComponentModel.DataAnnotations.StringLength(40)]
    public string ma { get; set; } = "";

    public decimal gia_tri { get; set; }
}
