using Contract.Service;
using Service.ThongBao;

namespace WebApi.Workers;

/// <summary>
/// Tiến trình nền gửi thông báo, mặc định TẮT. Bật bằng ESSOFT_THONG_BAO_TU_DONG=1.
/// Mỗi 30 giây gửi một lô; mỗi 10 phút quét tạo thông báo mới (học phí, lịch thi, cảnh báo học vụ).
/// </summary>
public class GuiThongBaoWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<GuiThongBaoWorker> _log;

    public GuiThongBaoWorker(IServiceScopeFactory scopeFactory, ILogger<GuiThongBaoWorker> log)
    {
        _scopeFactory = scopeFactory;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        if (Environment.GetEnvironmentVariable("ESSOFT_THONG_BAO_TU_DONG") != "1") return;

        var nguoiGui = NguoiGuiMacDinh.Tao();
        for (var vong = 0; !ct.IsCancellationRequested; vong++)
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                var sv = scope.ServiceProvider.GetRequiredService<IServiceWrapper>();
                if (vong % 20 == 0) await sv.Core.ThongBao.TaoTuDongAsync();
                await sv.Core.ThongBao.GuiChoAsync(50, nguoiGui, ct);
                await Task.Delay(TimeSpan.FromSeconds(30), ct);
            }
            catch (OperationCanceledException)
            {
                break;
            }
            catch (Exception e)
            {
                _log.LogError(e, "Lỗi trong tiến trình gửi thông báo");
                try { await Task.Delay(TimeSpan.FromSeconds(30), ct); } catch (OperationCanceledException) { break; }
            }
        }
    }
}
