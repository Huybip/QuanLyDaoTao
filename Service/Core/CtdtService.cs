using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class CtdtService : BaseService, ICtdtService
{
    public CtdtService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<LuaChon>> LuaChonAsync(int tk) => _repositoryWrapper.Core.Ctdt.LuaChonAsync(tk);
    public Task<IEnumerable<CtdtDong>> ChuongTrinhAsync(int nganh, int khoaHoc, int tk) => _repositoryWrapper.Core.Ctdt.ChuongTrinhAsync(nganh, khoaHoc, tk);
    public Task<IEnumerable<NhomTuChon>> NhomAsync(int nganh, int khoaHoc, int tk) => _repositoryWrapper.Core.Ctdt.NhomAsync(nganh, khoaHoc, tk);
    public Task<int> LuuNhomAsync(NhomTuChon n, int tk) => _repositoryWrapper.Core.Ctdt.LuuNhomAsync(n, tk);
    public Task<int> XoaNhomAsync(int id, int tk) => _repositoryWrapper.Core.Ctdt.XoaNhomAsync(id, tk);
    public Task<int> SaoChepAsync(SaoChepCtdt s, int tk) => _repositoryWrapper.Core.Ctdt.SaoChepAsync(s, tk);
    public Task<int> LuuAsync(LuuCtdt c, int tk) => _repositoryWrapper.Core.Ctdt.LuuAsync(c, tk);
    public Task<int> XoaAsync(int nganh, int khoaHoc, int hocPhan, int tk) => _repositoryWrapper.Core.Ctdt.XoaAsync(nganh, khoaHoc, hocPhan, tk);
    public Task<int> TuChonAsync(LuuTuChon t, int tk) => _repositoryWrapper.Core.Ctdt.TuChonAsync(t, tk);
    public Task<IEnumerable<TienQuyetDong>> TienQuyetAsync() => _repositoryWrapper.Core.Ctdt.TienQuyetAsync();
    public Task<int> LuuTienQuyetAsync(LuuTienQuyet t, int tk) => _repositoryWrapper.Core.Ctdt.LuuTienQuyetAsync(t, tk);
    public Task<int> XoaTienQuyetAsync(int hocPhan, int tienQuyet, int tk) => _repositoryWrapper.Core.Ctdt.XoaTienQuyetAsync(hocPhan, tienQuyet, tk);
    public Task<IEnumerable<TienDoDong>> TienDoAsync(string? maSv, int tk) => _repositoryWrapper.Core.Ctdt.TienDoAsync(maSv, tk);
}
