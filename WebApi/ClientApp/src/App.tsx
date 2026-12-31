import { useEffect, useState } from 'react'
import { BellIcon, HubotIcon, SearchIcon, ThreeBarsIcon } from '@primer/octicons-react'
import { authApi, type NguoiDung } from './api/authApi'
import { phanQuyenApi, type ChucNang } from './api/phanQuyenApi'
import { ICON } from './content/menu'
import { THUONG_HIEU } from './thuong-hieu'
import DangNhapPage from './pages/dang-nhap/DangNhapPage'
import TongQuanPage from './pages/tong-quan/TongQuanPage'
import TaiKhoanPage from './pages/quan-ly-nguoi-dung/TaiKhoanPage'
import { DonViPage, NhatKyPage } from './pages/don-vi/DonViPage'
import DaoTaoPage from './pages/dao-tao/DaoTaoPage'
import { DangKyPage, DotDangKyPage } from './pages/dang-ky/DangKyPage'
import ThoiKhoaBieuPage from './pages/thoi-khoa-bieu/ThoiKhoaBieuPage'
import KetQuaPage from './pages/ket-qua/KetQuaPage'
import { SinhVienPage, HoSoPage } from './pages/sinh-vien/SinhVienPage'
import GiangVienPage from './pages/giang-vien/GiangVienPage'
import CanhBaoPage from './pages/canh-bao/CanhBaoPage'
import KhaoThiPage from './pages/khao-thi/KhaoThiPage'
import TaiChinhPage from './pages/tai-chinh/TaiChinhPage'
import ThongBaoPage from './pages/thong-bao/ThongBaoPage'
import TotNghiepPage from './pages/tot-nghiep/TotNghiepPage'
import CtdtPage, { TienDoPage } from './pages/ctdt/CtdtPage'
import PhanQuyenPage from './pages/phan-quyen/PhanQuyenPage'
import BaoCaoPage from './pages/bao-cao/BaoCaoPage'
import CauHinhPage from './pages/cau-hinh/CauHinhPage'

const NHOM_MENU: { ten: string; ma: string[] }[] = [
  { ten: 'Tổng quan', ma: ['TONG_QUAN'] },
  { ten: 'Đào tạo & Giảng dạy', ma: ['DAO_TAO', 'HOC_PHAN', 'LOP_HP', 'CTDT', 'DOT_DK', 'DANG_KY', 'THOI_KHOA_BIEU', 'KHAO_THI', 'KET_QUA'] },
  { ten: 'Sinh viên & Học vụ', ma: ['SINH_VIEN', 'HO_SO', 'TIEN_DO', 'CANH_BAO', 'TOT_NGHIEP', 'TAI_CHINH'] },
  { ten: 'Quản trị & Hệ thống', ma: ['NGUOI_DUNG', 'GIANG_VIEN', 'DON_VI', 'PHAN_QUYEN', 'THONG_BAO', 'NHAT_KY', 'BAO_CAO', 'CAU_HINH'] },
]

export default function App() {
  const [nguoiDung, setNguoiDung] = useState<NguoiDung | null>()
  const [quyen, setQuyen] = useState<ChucNang[]>()
  const [mo, setMo] = useState(window.innerWidth > 800)
  const [muc, setMuc] = useState('')
  const [loi, setLoi] = useState('')
  const [vnpayReturned, setVnpayReturned] = useState(false)

  useEffect(() => { authApi.toi().then(setNguoiDung, () => setNguoiDung(null)) }, [])
  useEffect(() => {
    setQuyen(undefined)
    setLoi('')
    if (nguoiDung) phanQuyenApi.cuaToi().then(setQuyen, (e: Error) => setLoi(e.message))
  }, [nguoiDung])
  useEffect(() => {
    if (!quyen) return
    const url = new URL(window.location.href)
    if (url.searchParams.get('thanh-toan') !== 'vnpay') return
    setVnpayReturned(true)
    if (quyen.some(q => q.ma === 'TAI_CHINH')) setMuc('TAI_CHINH')
    url.searchParams.delete('thanh-toan')
    window.history.replaceState(window.history.state, '', `${url.pathname}${url.search}${url.hash}`)
  }, [quyen])

  const dangXuat = () => authApi.dangXuat().then(() => { setMuc(''); setNguoiDung(null) }, (e: Error) => setLoi(e.message))

  if (nguoiDung === undefined) return <p>Đang tải...</p>
  if (nguoiDung === null) return <DangNhapPage xong={setNguoiDung} />
  if (!quyen) return <p>{loi || 'Đang tải...'} <button onClick={dangXuat}>Đăng xuất</button></p>

  const menu = quyen.filter(q => ICON[q.ma])
  const chon = menu.find(m => m.ma === muc) ?? menu[0]
  const daXep = new Set(NHOM_MENU.flatMap(n => n.ma))
  const nhomHienThi = [
    ...NHOM_MENU.map(n => ({ ten: n.ten, mucs: menu.filter(m => n.ma.includes(m.ma)) })),
    { ten: 'Khác', mucs: menu.filter(m => !daXep.has(m.ma)) },
  ].filter(n => n.mucs.length > 0)
  const chuCaiDau = nguoiDung.ho_ten
    .trim()
    .split(/\s+/)
    .slice(-2)
    .map(w => w[0]?.toUpperCase() ?? '')
    .join('') || 'ND'

  function trang() {
    switch (chon?.ma) {
      case undefined: return <h1>Tài khoản chưa được cấp chức năng nào</h1>
      case 'TONG_QUAN': return <TongQuanPage vaiTro={nguoiDung!.vai_tro} hoTen={nguoiDung!.ho_ten} moMuc={ma => { if (menu.some(m => m.ma === ma)) setMuc(ma) }} />
      case 'NGUOI_DUNG': return <TaiKhoanPage />
      case 'DON_VI': return <DonViPage suaDuoc={quyen!.some(q => q.ma === 'DON_VI_SUA')} />
      case 'NHAT_KY': return <NhatKyPage />
      case 'DAO_TAO': case 'HOC_PHAN': case 'LOP_HP':
        return <DaoTaoPage key={chon!.ma} ma={chon!.ma as 'DAO_TAO'} quyen={quyen!.map(q => q.ma)} />
      case 'THOI_KHOA_BIEU': return <ThoiKhoaBieuPage suaDuoc={quyen!.some(q => q.ma === 'THOI_KHOA_BIEU_SUA')} />
      case 'KET_QUA': return <KetQuaPage quyen={quyen!.map(q => q.ma)} />
      case 'SINH_VIEN': return <SinhVienPage suaDuoc={quyen!.some(q => q.ma === 'SINH_VIEN_SUA')} />
      case 'GIANG_VIEN': return <GiangVienPage suaDuoc={quyen!.some(q => q.ma === 'GIANG_VIEN_SUA')} />
      case 'HO_SO': return <HoSoPage />
      case 'CANH_BAO': return <CanhBaoPage />
      case 'KHAO_THI': return <KhaoThiPage quanLy={quyen!.some(q => q.ma === 'KHAO_THI_SUA')} />
      case 'TAI_CHINH': return <TaiChinhPage quanLy={quyen!.some(q => q.ma === 'TAI_CHINH_SUA')} vnpayReturned={vnpayReturned} />
      case 'THONG_BAO': return <ThongBaoPage suaDuoc={quyen!.some(q => q.ma === 'THONG_BAO_SUA')} />
      case 'TOT_NGHIEP': return <TotNghiepPage suaDuoc={quyen!.some(q => q.ma === 'TOT_NGHIEP_SUA')} />
      case 'CTDT': return <CtdtPage suaDuoc={quyen!.some(q => q.ma === 'CTDT_SUA')} />
      case 'TIEN_DO': return <TienDoPage />
      case 'DANG_KY': return <DangKyPage />
      case 'DOT_DK': return <DotDangKyPage suaDuoc={quyen!.some(q => q.ma === 'DOT_DK_SUA')} />
      case 'PHAN_QUYEN': return <PhanQuyenPage />
      case 'BAO_CAO': return <BaoCaoPage />
      case 'CAU_HINH': return <CauHinhPage />
      default: return <h1>{chon!.ten}: đang xây dựng</h1>
    }
  }

  return <div className="khung">
    <nav className={mo ? '' : 'thu-gon'}>
      <div className="nav-dau">
        <div className="nav-logo" aria-hidden="true">
          <svg width="16" height="16" viewBox="0 0 18 18" fill="none">
            <path d="M4 4h10v2.4H6.6v2.1h6v2.2h-6v2.3H14V15.4H4V4Z" fill="currentColor" />
          </svg>
        </div>
        <h3>{THUONG_HIEU.ten.toUpperCase()}<small>{THUONG_HIEU.moTa}</small></h3>
      </div>
      <div className="nav-menu">
        {nhomHienThi.map(n => (
          <div key={n.ten} className="nav-nhom">
            {n.ten !== 'Tổng quan' && <span className="nav-nhom-ten">{n.ten}</span>}
            {n.mucs.map(m => {
              const Icon = ICON[m.ma]
              return (
                <button key={m.ma} title={m.ten} className={m === chon ? 'chon' : ''} onClick={() => setMuc(m.ma)}>
                  <Icon size={16} />
                  <span>{m.ten}</span>
                </button>
              )
            })}
          </div>
        ))}
      </div>
      <div className="nav-chan">
        <div className="tro-ly">
          <div className="tro-ly-tieu-de"><HubotIcon size={15} /><strong>{THUONG_HIEU.ten.toUpperCase()} AI Assistant</strong></div>
          <div className="tro-ly-chi-tiet">
            <p>Trợ lý hỗ trợ tra cứu học vụ và quy chế đào tạo.</p>
            <button type="button" className="tro-ly-nut" onClick={() => setLoi('Trợ lý AI đang được phát triển.')}>Trò chuyện ngay →</button>
          </div>
        </div>
        <button type="button" title={`${THUONG_HIEU.ten.toUpperCase()} AI Assistant`} className="tro-ly-thu-gon" onClick={() => setLoi('Trợ lý AI đang được phát triển.')}>
          <HubotIcon size={16} />
        </button>
        <small className="nav-phien-ban">Phiên bản {THUONG_HIEU.phienBan}</small>
      </div>
    </nav>
    <div className="noi-dung">
      <div className="thanh-tren">
        <button className="nut-menu" aria-label="Ẩn/hiện menu" onClick={() => setMo(!mo)}><ThreeBarsIcon size={16} /></button>
        <div className="o-tim-kiem">
          <SearchIcon size={14} />
          <input aria-label="Tìm kiếm" placeholder="Tìm kiếm chức năng, sinh viên, lớp học..." />
          <kbd>Ctrl + K</kbd>
        </div>
        <button className="nut-chuong" type="button" aria-label="Thông báo"><BellIcon size={16} /></button>
        <div className="nguoi-dung-chip">
          <span className="anh-dai-dien" aria-hidden="true">{chuCaiDau}</span>
          <span className="ten-nguoi-dung">{nguoiDung.ho_ten}</span>
        </div>
        <button className="nut-dang-xuat" onClick={dangXuat}>Đăng xuất</button>
      </div>
      <main>{loi && <p role="alert">{loi}</p>}{trang()}</main>
    </div>
  </div>
}
