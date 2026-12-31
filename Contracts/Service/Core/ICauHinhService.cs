using Model.Table;

namespace Contract.Service.Core;

public interface ICauHinhService
{
    Task<IEnumerable<int>> KhoaHocAsync();
    Task<IEnumerable<CauHinhHocVuDong>> HocVuAsync(int khoaHoc);
    Task<int> LuuHocVuAsync(LuuCauHinhHocVu cauHinh, int tk);
    Task<int> XoaHocVuAsync(int khoaHoc, string ma, int tk);
}
