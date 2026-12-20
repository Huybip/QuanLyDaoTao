using Model.Table;

namespace Contract.Service.Core;

/// <summary>Một kênh gửi thông báo (email, SMS...). Nhà cung cấp mới chỉ cần thêm một lớp thực hiện giao diện này.</summary>
public interface INguoiGui
{
    string Kenh { get; }

    /// <summary>Chưa cấu hình thì hàng đợi của kênh này không bị lấy ra gửi.</summary>
    bool DaCauHinh { get; }

    /// <summary>Ném FormatException nếu địa chỉ không hợp lệ (không thử lại); lỗi khác sẽ được thử lại.</summary>
    Task GuiAsync(ThongBaoGui tb, CancellationToken ct);
}
