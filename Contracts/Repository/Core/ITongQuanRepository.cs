namespace Contract.Repository.Core;

public interface ITongQuanRepository
{
    /// <summary>Số liệu dashboard dạng JSON, đã lọc theo phạm vi người xem.</summary>
    Task<string?> LayAsync(string? hocKy, int tk);
}
