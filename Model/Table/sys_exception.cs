namespace Model.Table;

public class sys_exception
{
    public int id { get; set; }
    public string? exception_message { get; set; }
    public string? user_name { get; set; }
    public string? url { get; set; }
    public DateTime created_time { get; set; }
}
