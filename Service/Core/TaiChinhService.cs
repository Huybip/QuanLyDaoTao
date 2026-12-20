using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class TaiChinhService : BaseService, ITaiChinhService
{
    public TaiChinhService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<PhieuHocPhiDong>> CuaToiAsync(int tk) => _repositoryWrapper.Core.TaiChinh.CuaToiAsync(tk);
    public Task<IEnumerable<string>> HocKyAsync() => _repositoryWrapper.Core.TaiChinh.HocKyAsync();
    public Task<IEnumerable<PhieuHocPhiDong>> PhieuAsync(string? hocKy, string tuKhoa) => _repositoryWrapper.Core.TaiChinh.PhieuAsync(hocKy, tuKhoa.Trim());
    public Task<KetQuaLap?> LapAsync(LapHocPhi l, int tk) => _repositoryWrapper.Core.TaiChinh.LapAsync(l, tk);
    public Task<int> ThanhToanAsync(int phieu, ThanhToanMoi t, int tk) => _repositoryWrapper.Core.TaiChinh.ThanhToanAsync(phieu, t, tk);
    public Task<IEnumerable<DonGiaDong>> DonGiaAsync() => _repositoryWrapper.Core.TaiChinh.DonGiaAsync();
    public Task<int> LuuDonGiaAsync(LuuDonGia d, int tk) => _repositoryWrapper.Core.TaiChinh.LuuDonGiaAsync(d, tk);
    public Task<IEnumerable<MienGiamDong>> MienGiamAsync() => _repositoryWrapper.Core.TaiChinh.MienGiamAsync();
    public Task<int> LuuMienGiamAsync(LuuMienGiam m, int tk) => _repositoryWrapper.Core.TaiChinh.LuuMienGiamAsync(m, tk);
    public Task<int> XoaMienGiamAsync(int id, int tk) => _repositoryWrapper.Core.TaiChinh.XoaMienGiamAsync(id, tk);
    public Task<IEnumerable<LuaChon>> LuaChonAsync() => _repositoryWrapper.Core.TaiChinh.LuaChonAsync();
}
