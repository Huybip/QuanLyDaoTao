using Contract.Service.Core;
using Service.Base;

namespace Service.Core;

public class TongQuanService : BaseService, ITongQuanService
{
    public TongQuanService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<string?> LayAsync(string? hocKy, int tk) => _repositoryWrapper.Core.TongQuan.LayAsync(hocKy, tk);
}
