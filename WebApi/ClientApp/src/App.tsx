import { useEffect, useState } from 'react'
import { BellIcon, ThreeBarsIcon } from '@primer/octicons-react'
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
import CanhBaoPage from './pages/canh-bao/CanhBaoPage'
import KhaoThiPage from './pages/khao-thi/KhaoThiPage'
import TaiChinhPage from './pages/tai-chinh/TaiChinhPage'
import ThongBaoPage from './pages/thong-bao/ThongBaoPage'
import TotNghiepPage from './pages/tot-nghiep/TotNghiepPage'
import CtdtPage, { TienDoPage } from './pages/ctdt/CtdtPage'
import PhanQuyenPage from './pages/phan-quyen/PhanQuyenPage'

export default function App() {
  const [nguoiDung, setNguoiDung] = useState<NguoiDung | null>()
  const [quyen, setQuyen] = useState<ChucNang[]>()
  const [mo, setMo] = useState(window.innerWidth > 800)
  const [muc, setMuc] = useState('')
  const [loi, setLoi] = useState('')

  useEffect(() => { authApi.toi().then(setNguoiDung, () => setNguoiDung(null)) }, [])
  useEffect(() => {
    setQuyen(undefined)
    setLoi('')
    if (nguoiDung) phanQuyenApi.cuaToi().then(setQuyen, (e: Error) => setLoi(e.message))
  }, [nguoiDung])

  const dangXuat = () => authApi.dangXuat().then(() => { setMuc(''); setNguoiDung(null) }, (e: Error) => setLoi(e.message))

  if (nguoiDung === undefined) return <p>Đang tải...</p>
  if (nguoiDung === null) return <DangNhapPage xong={setNguoiDung} />
  if (!quyen) return <p>{loi || 'Đang tải...'} <button onClick={dangXuat}>Đăng xuất</button></p>

  const menu = quyen.filter(q => ICON[q.ma])
  const chon = menu.find(m => m.ma === muc) ?? menu[0]

  function trang() {
    switch (chon?.ma) {
      case undefined: return <h1>Tài khoản chưa được cấp chức năng nào</h1>
      case 'TONG_QUAN': return <TongQuanPage />
      case 'NGUOI_DUNG': return <TaiKhoanPage />
      case 'DON_VI': return <DonViPage suaDuoc={quyen!.some(q => q.ma === 'DON_VI_SUA')} />
      case 'NHAT_KY': return <NhatKyPage />
      case 'DAO_TAO': case 'HOC_PHAN': case 'LOP_HP':
        return <DaoTaoPage key={chon!.ma} ma={chon!.ma as 'DAO_TAO'} quyen={quyen!.map(q => q.ma)} />
      case 'THOI_KHOA_BIEU': return <ThoiKhoaBieuPage suaDuoc={quyen!.some(q => q.ma === 'THOI_KHOA_BIEU_SUA')} />
      case 'KET_QUA': return <KetQuaPage quyen={quyen!.map(q => q.ma)} />
      case 'SINH_VIEN': return <SinhVienPage suaDuoc={quyen!.some(q => q.ma === 'SINH_VIEN_SUA')} />
      case 'HO_SO': return <HoSoPage />
      case 'CANH_BAO': return <CanhBaoPage />
      case 'KHAO_THI': return <KhaoThiPage quanLy={quyen!.some(q => q.ma === 'KHAO_THI_SUA')} />
      case 'TAI_CHINH': return <TaiChinhPage quanLy={quyen!.some(q => q.ma === 'TAI_CHINH_SUA')} />
      case 'THONG_BAO': return <ThongBaoPage suaDuoc={quyen!.some(q => q.ma === 'THONG_BAO_SUA')} />
      case 'TOT_NGHIEP': return <TotNghiepPage suaDuoc={quyen!.some(q => q.ma === 'TOT_NGHIEP_SUA')} />
      case 'CTDT': return <CtdtPage suaDuoc={quyen!.some(q => q.ma === 'CTDT_SUA')} />
      case 'TIEN_DO': return <TienDoPage />
      case 'DANG_KY': return <DangKyPage />
      case 'DOT_DK': return <DotDangKyPage suaDuoc={quyen!.some(q => q.ma === 'DOT_DK_SUA')} />
      case 'PHAN_QUYEN': return <PhanQuyenPage />
      default: return <h1>{chon!.ten}: đang xây dựng</h1>
    }
  }

  return <div className="khung">
    {mo && <nav>
      <h3>{THUONG_HIEU.ten}<small>{THUONG_HIEU.moTa}</small></h3>
      {menu.map(m => {
        const Icon = ICON[m.ma]
        return <button key={m.ma} className={m === chon ? 'chon' : ''} onClick={() => setMuc(m.ma)}><Icon /> {m.ten}</button>
      })}
      <div className="tro-ly"><strong>{THUONG_HIEU.ten} Assistant</strong><p>Trợ lý ảo hỗ trợ học vụ và đào tạo</p></div>
      <small>Phiên bản {THUONG_HIEU.phienBan}</small>
    </nav>}
    <div className="noi-dung">
      <div className="thanh-tren">
        <button aria-label="Ẩn/hiện menu" onClick={() => setMo(!mo)}><ThreeBarsIcon /></button>
        <input aria-label="Tìm kiếm" placeholder="Tìm kiếm chức năng, sinh viên, lớp học..." />
        <BellIcon /><span>{nguoiDung.ho_ten}</span><button onClick={dangXuat}>Đăng xuất</button>
      </div>
      <main>{loi && <p role="alert">{loi}</p>}{trang()}</main>
    </div>
  </div>
}
