using Contract.Service.Core;
using Service.Base;

namespace Service.Core;

public class BaoCaoService : BaseService, IBaoCaoService
{
    public BaoCaoService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<string?> LayAsync(string? hocKy, int tk) => _repositoryWrapper.Core.BaoCao.LayAsync(hocKy, tk);
}
