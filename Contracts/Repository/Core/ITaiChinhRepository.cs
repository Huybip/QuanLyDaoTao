using Model.Table;

namespace Contract.Repository.Core;

public interface ITaiChinhRepository
{
    Task<IEnumerable<PhieuHocPhiDong>> CuaToiAsync(int tk);
    Task<IEnumerable<string>> HocKyAsync();
    Task<IEnumerable<PhieuHocPhiDong>> PhieuAsync(string? hocKy, string tuKhoa);
    Task<KetQuaLap?> LapAsync(LapHocPhi l, int tk);
    Task<int> ThanhToanAsync(int phieu, ThanhToanMoi t, int tk);
    Task<IEnumerable<DonGiaDong>> DonGiaAsync();
    Task<int> LuuDonGiaAsync(LuuDonGia d, int tk);
    Task<IEnumerable<MienGiamDong>> MienGiamAsync();
    Task<int> LuuMienGiamAsync(LuuMienGiam m, int tk);
    Task<int> XoaMienGiamAsync(int id, int tk);
    Task<IEnumerable<LuaChon>> LuaChonAsync();
}
