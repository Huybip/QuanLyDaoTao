namespace Model.Table;

public class HocVuDong
{
    public string? ma_sv { get; set; }
    public string? ho_ten { get; set; }
    public string? ma_lop { get; set; }
    public string? ten_co_van { get; set; }
    public string hoc_ky { get; set; } = "";
    public decimal? gpa_hk { get; set; }
    public int tc_dk { get; set; }
    public int tc_truot { get; set; }
    public decimal? gpa_tl { get; set; }
    public int tc_tl { get; set; }
    public int tc_f_ton { get; set; }
    public string? xep_loai_hk { get; set; }
    public string? xep_loai_tl { get; set; }
    public bool canh_bao { get; set; }
    public string? ly_do { get; set; }
    public int so_lan_lien_tiep { get; set; }
}
