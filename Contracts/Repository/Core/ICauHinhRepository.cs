using Model.Table;

namespace Contract.Repository.Core;

public interface ICauHinhRepository
{
    Task<IEnumerable<int>> KhoaHocAsync();
    Task<IEnumerable<CauHinhHocVuDong>> HocVuAsync(int khoaHoc);
    Task<int> LuuHocVuAsync(LuuCauHinhHocVu cauHinh, int tk);
    Task<int> XoaHocVuAsync(int khoaHoc, string ma, int tk);
}
