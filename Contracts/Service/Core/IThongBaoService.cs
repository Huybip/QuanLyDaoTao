using Model.Table;

namespace Contract.Service.Core;

public interface IThongBaoService
{
    Task<int> TaoTuDongAsync();
    Task<int> GuiChoAsync(int toiDa, IReadOnlyList<INguoiGui> nguoiGui, CancellationToken ct);
    Task<IEnumerable<ThongBaoDong>> DanhSachAsync(string? trangThai, string? kenh);
    Task<IEnumerable<ThongBaoDem>> DemAsync();
    Task<int> GuiLaiAsync(long id, int tk);
}
