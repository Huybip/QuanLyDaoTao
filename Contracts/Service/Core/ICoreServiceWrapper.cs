using Contract.Service.Base;

namespace Contract.Service.Core;

public interface ICoreServiceWrapper : IBaseService
{
    IExceptionService Exception { get; }
    ISystemService System { get; }
    ITaiKhoanService TaiKhoan { get; }
    IDonViService DonVi { get; }
    IDaoTaoService DaoTao { get; }
    IDangKyService DangKy { get; }
    ILichHocService LichHoc { get; }
    IDiemService Diem { get; }
    ICtdtService Ctdt { get; }
    ITotNghiepService TotNghiep { get; }
    IThongBaoService ThongBao { get; }
    IGiaoDichService GiaoDich { get; }
    ITaiChinhService TaiChinh { get; }
    IKhaoThiService KhaoThi { get; }
    ITongQuanService TongQuan { get; }
    IHocVuService HocVu { get; }
    ISinhVienService SinhVien { get; }
    IGiangVienService GiangVien { get; }
    IPhanQuyenService PhanQuyen { get; }
    IBaoCaoService BaoCao { get; }
    ICauHinhService CauHinh { get; }
}
