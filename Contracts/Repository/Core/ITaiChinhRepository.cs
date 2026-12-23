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
    Task<ChanCongNo?> ChanCuaToiAsync(int tk);
    Task<IEnumerable<CongNoBiChan>> BiChanAsync();
    Task<IEnumerable<MienTruDong>> MienTruAsync();
    Task<int> LuuMienTruAsync(LuuMienTru m, int tk);
    Task<int> XoaMienTruAsync(int id, int tk);
    Task<IEnumerable<HuyDoNoDong>> XemHuyDoNoAsync(string hocKy);
    Task<int> HuyDoNoAsync(HuyDoNo h, int tk);
    Task<int> KhoiPhucDoNoAsync(KhoiPhucDoNo k, int tk);
}
