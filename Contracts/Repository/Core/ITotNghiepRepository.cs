using Model.Table;

namespace Contract.Repository.Core;

public interface ITotNghiepRepository
{
    Task<IEnumerable<XetTotNghiepDong>> XetAsync(string tuKhoa, int tk);
    Task<IEnumerable<TotNghiepDong>> DaCongNhanAsync(int tk);
    Task<KetQuaCongNhan?> CongNhanAsync(CongNhanTotNghiep c, int tk);
    Task<int> LuuChuanDauRaAsync(LuuChuanDauRa c, int tk);
    Task<IEnumerable<YeuCauNganh>> YeuCauAsync(int tk);
    Task<int> LuuYeuCauAsync(LuuYeuCauNganh y, int tk);
}
