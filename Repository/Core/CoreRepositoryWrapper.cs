using Contract.Repository.Base;
using Contract.Repository.Core;
using Repository.Base;

namespace Repository.Core;

public class CoreRepositoryWrapper : BaseRepository, ICoreRepositoryWrapper
{
    private IExceptionRepository? _exceptionRepository;
    private ISystemRepository? _systemRepository;

    public CoreRepositoryWrapper(IDbConnectionQuery dbConnection) : base(dbConnection)
    {
    }

    public IExceptionRepository Exception => _exceptionRepository ??= new ExceptionRepository(_dbConnection);

    public ISystemRepository System => _systemRepository ??= new SystemRepository(_dbConnection);

    public IPhanQuyenRepository PhanQuyen => new PhanQuyenRepository(_dbConnection);

    public IBaoCaoRepository BaoCao => new BaoCaoRepository(_dbConnection);

    public ICauHinhRepository CauHinh => new CauHinhRepository(_dbConnection);

    public ISinhVienRepository SinhVien => new SinhVienRepository(_dbConnection);

    public IGiangVienRepository GiangVien => new GiangVienRepository(_dbConnection);

    public IHocVuRepository HocVu => new HocVuRepository(_dbConnection);

    public ITongQuanRepository TongQuan => new TongQuanRepository(_dbConnection);

    public IKhaoThiRepository KhaoThi => new KhaoThiRepository(_dbConnection);

    public ITaiChinhRepository TaiChinh => new TaiChinhRepository(_dbConnection);

    public IGiaoDichRepository GiaoDich => new GiaoDichRepository(_dbConnection);

    public IThongBaoRepository ThongBao => new ThongBaoRepository(_dbConnection);

    public ITotNghiepRepository TotNghiep => new TotNghiepRepository(_dbConnection);

    public ICtdtRepository Ctdt => new CtdtRepository(_dbConnection);

    public IDiemRepository Diem => new DiemRepository(_dbConnection);

    public ILichHocRepository LichHoc => new LichHocRepository(_dbConnection);

    public IDangKyRepository DangKy => new DangKyRepository(_dbConnection);

    public IDaoTaoRepository DaoTao => new DaoTaoRepository(_dbConnection);

    public IDonViRepository DonVi => new DonViRepository(_dbConnection);

    public ITaiKhoanRepository TaiKhoan => new TaiKhoanRepository(_dbConnection);
}
