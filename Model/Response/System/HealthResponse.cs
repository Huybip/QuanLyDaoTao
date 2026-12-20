namespace Model.Response.System;

/// <summary>data của GET api/system/health. db = "ok" | "error".</summary>
public class HealthResponse
{
    public const string Ok = "ok";
    public const string Error = "error";

    public string app { get; set; } = Ok;
    public string db { get; set; } = Error;
    public DateTime? server_time { get; set; }
    public string version { get; set; } = string.Empty;
}
