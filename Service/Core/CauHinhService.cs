using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class CauHinhService : BaseService, ICauHinhService
{
    public CauHinhService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<int>> KhoaHocAsync() => _repositoryWrapper.Core.CauHinh.KhoaHocAsync();
    public Task<IEnumerable<CauHinhHocVuDong>> HocVuAsync(int khoaHoc) => _repositoryWrapper.Core.CauHinh.HocVuAsync(khoaHoc);
    public Task<int> LuuHocVuAsync(LuuCauHinhHocVu cauHinh, int tk) => _repositoryWrapper.Core.CauHinh.LuuHocVuAsync(cauHinh, tk);
    public Task<int> XoaHocVuAsync(int khoaHoc, string ma, int tk) => _repositoryWrapper.Core.CauHinh.XoaHocVuAsync(khoaHoc, ma, tk);
}
