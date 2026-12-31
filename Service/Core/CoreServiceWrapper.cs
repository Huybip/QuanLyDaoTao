using Contract.Service.Core;
using Service.Base;

namespace Service.Core;

public class CoreServiceWrapper : BaseService, ICoreServiceWrapper
{
    private IExceptionService? _exceptionService;
    private ISystemService? _systemService;

    public CoreServiceWrapper(IServiceProvider serviceProvider) : base(serviceProvider)
    {
    }

    public IExceptionService Exception => _exceptionService ??= new ExceptionService(_serviceProvider);

    public ISystemService System => _systemService ??= new SystemService(_serviceProvider);

    public IPhanQuyenService PhanQuyen => new PhanQuyenService(_serviceProvider);

    public IBaoCaoService BaoCao => new BaoCaoService(_serviceProvider);

    public ICauHinhService CauHinh => new CauHinhService(_serviceProvider);

    public ISinhVienService SinhVien => new SinhVienService(_serviceProvider);

    public IGiangVienService GiangVien => new GiangVienService(_serviceProvider);

    public IHocVuService HocVu => new HocVuService(_serviceProvider);

    public ITongQuanService TongQuan => new TongQuanService(_serviceProvider);

    public IKhaoThiService KhaoThi => new KhaoThiService(_serviceProvider);

    public ITaiChinhService TaiChinh => new TaiChinhService(_serviceProvider);

    public IGiaoDichService GiaoDich => new GiaoDichService(_serviceProvider);

    public IThongBaoService ThongBao => new ThongBaoService(_serviceProvider);

    public ITotNghiepService TotNghiep => new TotNghiepService(_serviceProvider);

    public ICtdtService Ctdt => new CtdtService(_serviceProvider);

    public IDiemService Diem => new DiemService(_serviceProvider);

    public ILichHocService LichHoc => new LichHocService(_serviceProvider);

    public IDangKyService DangKy => new DangKyService(_serviceProvider);

    public IDaoTaoService DaoTao => new DaoTaoService(_serviceProvider);

    public IDonViService DonVi => new DonViService(_serviceProvider);

    public ITaiKhoanService TaiKhoan => new TaiKhoanService(_serviceProvider);
}
