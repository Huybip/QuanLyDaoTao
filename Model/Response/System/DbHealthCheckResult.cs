namespace Model.Response.System;

/// <summary>Kết quả SP sys_health_check.</summary>
public class DbHealthCheckResult
{
    public int ok { get; set; }
    public DateTime server_time { get; set; }
}
