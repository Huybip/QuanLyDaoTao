using Contract.Service.Core;
using Model.Table;
using Service.Base;
using Service.ThanhToan;

namespace Service.Core;

public class GiaoDichService : BaseService, IGiaoDichService
{
    public GiaoDichService(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public Task<GiaoDichMoi?> TaoAsync(int phieu, int sv, string nhaCungCap) => _repositoryWrapper.Core.GiaoDich.TaoAsync(phieu, sv, nhaCungCap);
    public Task<GiaoDichChiTiet?> LayAsync(string ma) => _repositoryWrapper.Core.GiaoDich.LayAsync(ma);
    public Task<int> XacNhanAsync(string ma, long soTien, bool thanhCong, string maNcc) => _repositoryWrapper.Core.GiaoDich.XacNhanAsync(ma, soTien, thanhCong, maNcc);
    public Task<IEnumerable<GiaoDichOnlineDong>> DanhSachAsync(string? trangThai) => _repositoryWrapper.Core.GiaoDich.DanhSachAsync(trangThai);
    public Task<int> HetHanAsync() => _repositoryWrapper.Core.GiaoDich.HetHanAsync();

    // Chữ ký sai trả -9, không đụng vào database
    public async Task<int> NhanIpnGiaLapAsync(IpnGiaLap ipn, string biMat) =>
        GiaLap.Dung(biMat, ipn.ma, ipn.so_tien, ipn.ket_qua, ipn.ma_ncc, ipn.sig)
            ? await XacNhanAsync(ipn.ma, ipn.so_tien, ipn.ket_qua == "OK", ipn.ma_ncc)
            : -9;

    public async Task<int> GiaLapAsync(string ma, bool thanhCong, int sv, string biMat)
    {
        var gd = await LayAsync(ma);
        if (gd is null || gd.sinh_vien_id != sv) return -2;
        var soTien = (long)gd.so_tien;
        var ketQua = thanhCong ? "OK" : "LOI";
        var maNcc = $"GL{ma}";
        return await NhanIpnGiaLapAsync(new IpnGiaLap { ma = ma, so_tien = soTien, ket_qua = ketQua, ma_ncc = maNcc, sig = GiaLap.Ky(biMat, ma, soTien, ketQua, maNcc) }, biMat);
    }
}
