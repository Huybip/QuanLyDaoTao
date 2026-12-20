using Model.Table;

namespace Contract.Repository.Core;

public interface IThongBaoRepository
{
    Task<int> TaoTuDongAsync();
    Task<IEnumerable<ThongBaoGui>> LayChoGuiAsync(int so, string kenh);
    Task KetQuaAsync(long id, bool thanhCong, bool boQua, string loi);
    Task<IEnumerable<ThongBaoDong>> DanhSachAsync(string? trangThai, string? kenh);
    Task<IEnumerable<ThongBaoDem>> DemAsync();
    Task<int> GuiLaiAsync(long id, int tk);
}
