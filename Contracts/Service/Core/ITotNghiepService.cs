using Model.Table;

namespace Contract.Service.Core;

public interface ITotNghiepService
{
    Task<IEnumerable<XetTotNghiepDong>> XetAsync(string tuKhoa, int tk);
    Task<IEnumerable<TotNghiepDong>> DaCongNhanAsync(int tk);
    Task<KetQuaCongNhan?> CongNhanAsync(CongNhanTotNghiep c, int tk);
    Task<int> LuuChuanDauRaAsync(LuuChuanDauRa c, int tk);
    Task<IEnumerable<YeuCauNganh>> YeuCauAsync(int tk);
    Task<int> LuuYeuCauAsync(LuuYeuCauNganh y, int tk);
}
