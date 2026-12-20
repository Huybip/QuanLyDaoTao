using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class DangKyService : BaseService, IDangKyService
{
    public DangKyService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<DotDangKy>> DotAsync() => _repositoryWrapper.Core.DangKy.DotAsync();
    public Task<int> LuuDotAsync(DotDangKy d, int nguoi) => _repositoryWrapper.Core.DangKy.LuuDotAsync(d, nguoi);
    public Task<IEnumerable<LopDangKy>> LopAsync(int sv) => _repositoryWrapper.Core.DangKy.LopAsync(sv);
    public Task<int> DangKyAsync(int sv, int lop) => _repositoryWrapper.Core.DangKy.DangKyAsync(sv, lop);
    public Task<int> HuyAsync(int sv, int lop) => _repositoryWrapper.Core.DangKy.HuyAsync(sv, lop);
}
