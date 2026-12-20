using Contract.Service.Core;
using Model.Table;
using Service.Base;

namespace Service.Core;

public class DaoTaoService : BaseService, IDaoTaoService
{
    public DaoTaoService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<IEnumerable<DaoTaoDong>> LayAsync(string loai, int tk) => _repositoryWrapper.Core.DaoTao.LayAsync(loai, tk);
    public Task<IEnumerable<LuaChon>> LuaChonAsync(string loai, int tk) => _repositoryWrapper.Core.DaoTao.LuaChonAsync(loai, tk);
    public Task<int> LuuAsync(string loai, LuuDaoTao d, int tk) => _repositoryWrapper.Core.DaoTao.LuuAsync(loai, d, tk);
    public Task<int> DuyetAsync(int id, int tk) => _repositoryWrapper.Core.DaoTao.DuyetAsync(id, tk);

    // Ô bắt đầu bằng = + - @ được thêm dấu nháy để Excel không chạy như công thức
    public static string Csv(IEnumerable<DaoTaoDong> ds)
    {
        static string O(object? v)
        {
            var s = v?.ToString() ?? "";
            if (s.Length > 0 && "=+-@\t\r".Contains(s[0])) s = "'" + s;
            return $"\"{s.Replace("\"", "\"\"")}\"";
        }

        var dong = ds.Select(d => string.Join(',', new object?[] { d.ma, d.ten, d.ten_cha, d.so, d.hoc_ky, d.ten_giang_vien, d.trang_thai }.Select(O)));
        return "Mã,Tên,Trực thuộc,Tín chỉ/Sĩ số,Học kỳ,Giảng viên,Trạng thái\r\n" + string.Join("\r\n", dong);
    }
}
