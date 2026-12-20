using Model.Table;

namespace Contract.Service.Core;

public interface IGiaoDichService
{
    Task<GiaoDichMoi?> TaoAsync(int phieu, int sv, string nhaCungCap);
    Task<GiaoDichChiTiet?> LayAsync(string ma);
    Task<int> XacNhanAsync(string ma, long soTien, bool thanhCong, string maNcc);
    /// <summary>Mô phỏng cổng gửi kết quả về, đi cùng đường kiểm tra chữ ký như IPN thật. -2 nếu giao dịch không phải của sinh viên.</summary>
    Task<int> GiaLapAsync(string ma, bool thanhCong, int sv, string biMat);
    Task<int> NhanIpnGiaLapAsync(IpnGiaLap ipn, string biMat);
    Task<IEnumerable<GiaoDichOnlineDong>> DanhSachAsync(string? trangThai);
    Task<int> HetHanAsync();
}
