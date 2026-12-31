using Contract.Repository.Base;

namespace Contract.Repository.Core;

public interface ICoreRepositoryWrapper : IBaseRepository
{
    IExceptionRepository Exception { get; }
    ISystemRepository System { get; }
    ITaiKhoanRepository TaiKhoan { get; }
    IDonViRepository DonVi { get; }
    IDaoTaoRepository DaoTao { get; }
    IDangKyRepository DangKy { get; }
    ILichHocRepository LichHoc { get; }
    IDiemRepository Diem { get; }
    ICtdtRepository Ctdt { get; }
    ITotNghiepRepository TotNghiep { get; }
    IThongBaoRepository ThongBao { get; }
    IGiaoDichRepository GiaoDich { get; }
    ITaiChinhRepository TaiChinh { get; }
    IKhaoThiRepository KhaoThi { get; }
    ITongQuanRepository TongQuan { get; }
    IHocVuRepository HocVu { get; }
    ISinhVienRepository SinhVien { get; }
    IGiangVienRepository GiangVien { get; }
    IPhanQuyenRepository PhanQuyen { get; }
    IBaoCaoRepository BaoCao { get; }
    ICauHinhRepository CauHinh { get; }
}
