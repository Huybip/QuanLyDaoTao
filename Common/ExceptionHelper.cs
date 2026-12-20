
namespace Common;

/// <summary>
///     Ghi lỗi ra file log (qua LogWriter). Dùng ở những chỗ không có IServiceWrapper
///     hoặc khi chính việc ghi lỗi vào DB có thể lỗi (vd: cache, middleware).
/// </summary>
public static class ExceptionHelper
{
    public static void SaveLog(this Exception ex, string url = "", string userId = "")
    {
        LogWriter.Writer(BuildMessage(ex), url, userId);
    }

    public static string BuildMessage(Exception? ex)
    {
        if (ex == null) return string.Empty;
        var message = $"{ex.GetType().FullName}: {ex.Message}";
        if (ex.InnerException != null) message += $" | Inner: {ex.InnerException.Message}";
        return message;
    }
}
