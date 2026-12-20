using Model.Table;

namespace Contract.Repository.Core;

public interface IGiaoDichRepository
{
    Task<GiaoDichMoi?> TaoAsync(int phieu, int sv, string nhaCungCap);
    Task<GiaoDichChiTiet?> LayAsync(string ma);
    Task<int> XacNhanAsync(string ma, long soTien, bool thanhCong, string maNcc);
    Task<IEnumerable<GiaoDichOnlineDong>> DanhSachAsync(string? trangThai);
    Task<int> HetHanAsync();
}
