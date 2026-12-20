using Microsoft.Extensions.Configuration;

namespace Model.Static;

public static class AppSettings
{
    public static Dictionary<string, string> DbConnections { get; private set; } = new();
    public static Logging Logging { get; private set; } = new();
    public static string[] CorsWithOrigins { get; private set; } = Array.Empty<string>();

    public static void Ini(IConfiguration configuration)
    {
        DbConnections = new Dictionary<string, string>
        {
            { "DefaultConnection", configuration["ConnectionStrings:DefaultConnection"] ?? string.Empty }
        };
        Logging = new Logging
        {
            Enable = !bool.TryParse(configuration["Logging:Enable"], out var enable) || enable
        };
        CorsWithOrigins = (configuration["CorsWithOrigins"] ?? string.Empty)
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
    }
}

public class Logging
{
    public bool Enable { get; set; }
}
