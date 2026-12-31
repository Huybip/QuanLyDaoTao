namespace Contract.Repository.Core;

public interface IBaoCaoRepository
{
    Task<string?> LayAsync(string? hocKy, int tk);
}
