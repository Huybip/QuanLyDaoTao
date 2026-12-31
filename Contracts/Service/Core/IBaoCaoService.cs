namespace Contract.Service.Core;

public interface IBaoCaoService
{
    Task<string?> LayAsync(string? hocKy, int tk);
}
