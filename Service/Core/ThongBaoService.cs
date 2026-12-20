using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class ThongBaoService : BaseService, IThongBaoService
{
    public ThongBaoService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<int> TaoTuDongAsync() => _repositoryWrapper.Core.ThongBao.TaoTuDongAsync();
    public Task<IEnumerable<ThongBaoDong>> DanhSachAsync(string? trangThai, string? kenh) => _repositoryWrapper.Core.ThongBao.DanhSachAsync(trangThai, kenh);
    public Task<IEnumerable<ThongBaoDem>> DemAsync() => _repositoryWrapper.Core.ThongBao.DemAsync();
    public Task<int> GuiLaiAsync(long id, int tk) => _repositoryWrapper.Core.ThongBao.GuiLaiAsync(id, tk);

    // Chỉ lấy các kênh đã cấu hình. Trả số thông báo đã xử lý (thành công hoặc không).
    public async Task<int> GuiChoAsync(int toiDa, IReadOnlyList<INguoiGui> nguoiGui, CancellationToken ct)
    {
        var kenh = string.Join(',', nguoiGui.Where(g => g.DaCauHinh).Select(g => g.Kenh));
        if (kenh.Length == 0) return 0;

        var repo = _repositoryWrapper.Core.ThongBao;
        var ds = (await repo.LayChoGuiAsync(toiDa, kenh)).ToList();
        foreach (var tb in ds)
        {
            var g = nguoiGui.First(x => x.Kenh == tb.kenh);
            try
            {
                await g.GuiAsync(tb, ct);
                await repo.KetQuaAsync(tb.id, true, false, "");
            }
            catch (FormatException)
            {
                await repo.KetQuaAsync(tb.id, false, true, "Địa chỉ nhận không hợp lệ.");
            }
            catch (Exception e) when (e is not OperationCanceledException)
            {
                await repo.KetQuaAsync(tb.id, false, false, $"{e.GetType().Name}: {e.Message}");
            }
        }

        return ds.Count;
    }
}
