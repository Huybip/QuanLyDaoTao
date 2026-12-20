namespace Common;

/// <summary>
///     Ghi log ra file text theo ngày (mặc định: {thư mục chạy app}/Logs/log_d_M_yyyy.txt).
/// </summary>
public static class LogWriter
{
    private static readonly object FileLock = new();
    private static string m_exePath = Path.Combine(AppContext.BaseDirectory, "Logs");

    public static void SetPath(string path)
    {
        m_exePath = path;
    }

    public static void Writer(string logMessage, string url, string userID)
    {
        LogWrite(logMessage, url, userID);
    }

    public static void LogWrite(string logMessage, string url, string userID)
    {
        try
        {
            Directory.CreateDirectory(m_exePath);
            var fileName = $"log_{DateTime.Now.Day}_{DateTime.Now.Month}_{DateTime.Now.Year}.txt";
            lock (FileLock)
            {
                using var w = File.AppendText(Path.Combine(m_exePath, fileName));
                Log(logMessage, w, url, userID);
            }
        }
        catch
        {
        }
    }

    public static void Log(string logMessage, TextWriter txtWriter, string url, string userID)
    {
        try
        {
            txtWriter.Write("\r\nTime: ");
            txtWriter.WriteLine("{0} {1}", DateTime.Now.ToLongTimeString(), DateTime.Now.ToLongDateString());
            txtWriter.WriteLine("User:{0}", userID);
            txtWriter.WriteLine("Url:{0}", url);
            txtWriter.WriteLine("Message:{0}", logMessage);
            txtWriter.WriteLine("-------------------------------");
        }
        catch
        {
        }
    }
}
