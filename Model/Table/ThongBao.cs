namespace Model.Table;

public class ThongBaoGui
{
    public long id { get; set; }
    public string kenh { get; set; } = "";
    public string dia_chi { get; set; } = "";
    public string tieu_de { get; set; } = "";
    public string noi_dung { get; set; } = "";
    public int so_lan_thu { get; set; }
}

public class ThongBaoDong
{
    public long id { get; set; }
    public string loai { get; set; } = "";
    public string kenh { get; set; } = "";
    public string nguoi_nhan { get; set; } = "";
    public string dia_chi { get; set; } = "";
    public string tieu_de { get; set; } = "";
    public string noi_dung { get; set; } = "";
    public string trang_thai { get; set; } = "";
    public int so_lan_thu { get; set; }
    public string? loi { get; set; }
    public DateTime created_time { get; set; }
    public DateTime? gui_luc { get; set; }
}

public class ThongBaoDem
{
    public string kenh { get; set; } = "";
    public string trang_thai { get; set; } = "";
    public int so { get; set; }
}
