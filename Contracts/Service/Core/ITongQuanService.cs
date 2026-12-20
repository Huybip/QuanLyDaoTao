namespace Contract.Service.Core;

public interface ITongQuanService
{
    /// <summary>Số liệu dashboard dạng JSON, đã lọc theo phạm vi người xem.</summary>
    Task<string?> LayAsync(string? hocKy, int tk);
}
