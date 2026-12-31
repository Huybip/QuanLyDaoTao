import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { CalendarIcon, CheckCircleIcon, CopyIcon, CreditCardIcon, FileIcon, PlusIcon, ShieldCheckIcon } from '@primer/octicons-react'
import { taiChinhApi as api, type BiChan, type Chan, type MienTru, type DonGia, type GiaoDichMoi, type GiaoDichOnline, type MienGiam, type Phieu, type PhuongThucThanhToan } from '../../api/taiChinhApi'
import type { LuaChon } from '../../api/daoTaoApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import { HopThoai, HopThoaiXacNhanXoa, NutLuu } from '../tong-quan/HopThoai'
import './TaiChinhPage.css'

const TRANG_THAI = { CHUA_DONG: 'Chưa đóng', DONG_MOT_PHAN: 'Đóng một phần', DA_DONG: 'Đã đóng', QUA_HAN: 'Quá hạn' }
const tien = (n: number) => `${n.toLocaleString('vi-VN')} đ`
const ngay = (s: string | null) => (s ? new Date(s).toLocaleDateString('vi-VN') : '')

function BangPhieu({ ds, hanh, quanLy }: { ds: Phieu[]; hanh?: (p: Phieu) => JSX.Element; quanLy: boolean }) {
  return <div className="khoi cuon"><table>
    <thead><tr>{quanLy && <><th>Mã SV</th><th>Họ tên</th></>}<th>Học kỳ</th><th>Tín chỉ</th><th>Đơn giá</th><th>Miễn giảm</th><th>Phải đóng</th><th>Đã đóng</th><th>Còn nợ</th><th>Hạn đóng</th><th>Trạng thái</th>{hanh && <th />}</tr></thead>
    <tbody>{ds.map(p => <tr key={p.id}>{quanLy && <><td>{p.ma_sv}</td><td>{p.ho_ten}</td></>}<td>{p.hoc_ky}</td><td>{p.tong_tin_chi}</td><td>{tien(p.don_gia)}</td><td>{p.mien_giam}%</td>
      <td>{tien(p.phai_dong)}</td><td>{tien(p.da_dong)}</td><td>{tien(p.con_no)}</td><td>{ngay(p.han_dong)}</td><td>{TRANG_THAI[p.trang_thai]}</td>{hanh && <td>{hanh(p)}</td>}</tr>)}
      {!ds.length && <tr><td colSpan={12}>Chưa có phiếu học phí.</td></tr>}</tbody></table></div>
}

export default function TaiChinhPage({ quanLy, vnpayReturned = false }: { quanLy: boolean; vnpayReturned?: boolean }) {
  return quanLy ? <QuanLy /> : <CuaToi vnpayReturned={vnpayReturned} />
}

function CuaToi({ vnpayReturned }: { vnpayReturned: boolean }) {
  const [ds, setDs] = useState<Phieu[]>([])
  const [gd, setGd] = useState<GiaoDichMoi | null>(null)
  const [phuongThuc, setPhuongThuc] = useState<PhuongThucThanhToan | null>(null)
  const [chan, setChan] = useState<Chan | null>(null)
  const [hocKyChon, setHocKyChon] = useState('ALL')
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => api.cuaToi().then(setDs, baoLoi)
  useEffect(() => {
    void tai()
    api.phuongThucThanhToan().then(setPhuongThuc, baoLoi)
    api.chanCuaToi().then(setChan, () => undefined)
    if (vnpayReturned) setTin('Đã quay lại từ VNPay. Trạng thái được lấy từ hệ thống; nếu chưa cập nhật, vui lòng tải lại sau.')
  }, [vnpayReturned])

  const kyList = useMemo(() => [...new Set(ds.map(p => p.hoc_ky))], [ds])
  const phieuLoc = useMemo(() => (hocKyChon === 'ALL' ? ds : ds.filter(p => p.hoc_ky === hocKyChon)), [ds, hocKyChon])
  const tongPhaiDong = phieuLoc.reduce((t, p) => t + p.phai_dong, 0)
  const tongDaDong = phieuLoc.reduce((t, p) => t + p.da_dong, 0)
  const tongConNo = phieuLoc.reduce((t, p) => t + p.con_no, 0)
  const phieuNoDau = phieuLoc.find(p => p.con_no > 0) ?? ds.find(p => p.con_no > 0) ?? null
  const phieuChinh = phieuNoDau ?? phieuLoc[0] ?? null

  const tra = (p: Phieu) => api.taoGiaoDich(p.id).then(g => { setLoi(''); setTin(''); setGd(g) }, baoLoi)
  const traVnPay = (p: Phieu) => api.taoVnPay(p.id).then(g => { setLoi(''); window.location.assign(g.url) }, baoLoi)
  const ketQua = (ok: boolean) => api.giaLap(gd!.ma_giao_dich, ok).then(() => { setGd(null); setLoi(''); setTin(ok ? 'Thanh toán thành công.' : 'Giao dịch không thành công.'); return tai() }, baoLoi)

  const pillTrangThai = (tt: Phieu['trang_thai']) => {
    const cls = tt === 'DA_DONG' ? 'tc-pill-xanh' : tt === 'QUA_HAN' ? 'tc-pill-do' : 'tc-pill-cam'
    return <span className={cls}>{TRANG_THAI[tt]}</span>
  }

  const noiDungCk = phieuChinh ? `${phieuChinh.ma_sv ?? 'SV'} NOP HP ${phieuChinh.hoc_ky}` : ''

  return <>
    <div className="tc-dau">
      <div>
        <h1>Học phí & Tài chính</h1>
        <p>Theo dõi công nợ học phí, thanh toán trực tuyến và biên lai theo học kỳ</p>
      </div>
      <div className="tc-cong-cu">
        {kyList.length > 0 && (
          <ChonMuc
            ariaLabel="Lọc học kỳ học phí"
            giaTri={hocKyChon}
            danhSach={[
              { giaTri: 'ALL', nhan: 'Tất cả học kỳ' },
              ...kyList.map(k => ({ giaTri: k, nhan: `Học kỳ ${k}` })),
            ]}
            onChange={setHocKyChon}
          />
        )}
        {phuongThuc?.vnpay_kha_dung && <button
          type="button"
          className="tc-nut-chinh"
          disabled={!phieuNoDau}
          onClick={() => phieuNoDau && void traVnPay(phieuNoDau)}
        >
          <CreditCardIcon size={15} /> Thanh toán qua VNPay
        </button>}
        {phuongThuc?.gia_lap_kha_dung && <button
          type="button"
          disabled={!phieuNoDau}
          onClick={() => phieuNoDau && void tra(phieuNoDau)}
        >
          Thử cổng giả lập
        </button>}
        {phuongThuc && !phuongThuc.vnpay_kha_dung && !phuongThuc.gia_lap_kha_dung && <span>Cổng thanh toán chưa được cấu hình.</span>}
      </div>
    </div>

    {loi && <p role="alert">{loi}</p>}
    {tin && <p className="tc-thong-bao" role="status">{tin}</p>}
    {chan && <p role="alert">Bạn đang nợ quá hạn {chan.so_ngay_qua_han} ngày ({tien(chan.so_tien_no)}, học kỳ {chan.hoc_ky}).{chan.chan_dang_ky ? ' Chưa đăng ký tín chỉ mới được.' : ''}{chan.chan_bang_diem ? ' Chưa tải được bảng điểm.' : ''} Hãy đóng học phí hoặc liên hệ Phòng Tài chính.</p>}

    <div className="tc-kpi-luoi">
      <div className="tc-kpi-the">
        <div className="tc-kpi-chu">
          <span className="tc-kpi-nhan">Tổng học phí</span>
          <span className="tc-kpi-so">{tien(tongPhaiDong)}</span>
          <span className="tc-kpi-phu">{phieuLoc.reduce((s, p) => s + p.tong_tin_chi, 0)} tín chỉ</span>
        </div>
        <span className="tc-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
          <FileIcon size={16} />
        </span>
      </div>

      <div className="tc-kpi-the">
        <div className="tc-kpi-chu">
          <span className="tc-kpi-nhan">Đã thanh toán</span>
          <span className="tc-kpi-so" style={{ color: '#15803d' }}>{tien(tongDaDong)}</span>
          <span className="tc-kpi-phu">{tongPhaiDong ? `${Math.round((100 * tongDaDong) / tongPhaiDong)}% tổng học phí` : 'Chưa phát sinh'}</span>
        </div>
        <span className="tc-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
          <CheckCircleIcon size={16} />
        </span>
      </div>

      <div className="tc-kpi-the">
        <div className="tc-kpi-chu">
          <span className="tc-kpi-nhan">Còn phải nộp</span>
          <span className="tc-kpi-so" style={{ color: tongConNo > 0 ? '#d97706' : '#0f172a' }}>{tien(tongConNo)}</span>
          <span className="tc-kpi-phu">{phieuNoDau?.han_dong ? `Hạn nộp: ${ngay(phieuNoDau.han_dong)}` : 'Không có công nợ đến hạn'}</span>
        </div>
        <span className="tc-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
          <CalendarIcon size={16} />
        </span>
      </div>

      <div className="tc-kpi-the">
        <div className="tc-kpi-chu">
          <span className="tc-kpi-nhan">Trạng thái công nợ</span>
          <span className="tc-kpi-so">{tongConNo === 0 ? 'Đã hoàn tất' : 'Chưa hoàn tất'}</span>
          <span className="tc-kpi-phu">{phieuLoc.filter(p => p.con_no > 0).length} phiếu chờ nộp</span>
        </div>
        <span className="tc-kpi-icon" style={{ background: '#f1f5f9', color: '#475569' }}>
          <ShieldCheckIcon size={16} />
        </span>
      </div>
    </div>

    {gd && <div className="khoi bieu-mau" style={{ marginBottom: 16 }}>
      <h2>Cổng thanh toán giả lập (chỉ để thử, không có tiền thật)</h2>
      <p>Mã giao dịch <strong>{gd.ma_giao_dich}</strong>, số tiền <strong>{tien(gd.so_tien)}</strong>. Giao dịch hết hạn sau 15 phút.</p>
      <p className="cong-cu">
        <button type="button" className="tc-nut-chinh" onClick={() => void ketQua(true)}>Thanh toán thành công</button>
        <button type="button" onClick={() => void ketQua(false)}>Thanh toán thất bại</button>
        <button type="button" onClick={() => setGd(null)}>Đóng</button>
      </p>
    </div>}

    <div className="tc-hang-giua">
      <section className="khoi">
        <div className="tq-khoi-dau">
          <div>
            <h2 className="tq-khoi-tieu-de">Bảng kê phiếu học phí theo học kỳ</h2>
            <span style={{ fontSize: 12, color: '#64748b' }}>Chi tiết đơn giá tín chỉ, miễn giảm và trạng thái thanh toán</span>
          </div>
          <span className="tq-the-nho">{phieuLoc.length} phiếu</span>
        </div>
        <div className="cuon">
          <table className="tq-bang">
            <thead>
              <tr><th>Học kỳ</th><th>Tín chỉ</th><th>Đơn giá</th><th>Miễn giảm</th><th>Phải đóng</th><th>Đã đóng</th><th>Còn nợ</th><th>Hạn đóng</th><th>Trạng thái</th><th /></tr>
            </thead>
            <tbody>
              {phieuLoc.map(p => (
                <tr key={p.id}>
                  <td><strong>{p.hoc_ky}</strong></td>
                  <td>{p.tong_tin_chi}</td>
                  <td>{tien(p.don_gia)}</td>
                  <td>{p.mien_giam}%</td>
                  <td>{tien(p.phai_dong)}</td>
                  <td>{tien(p.da_dong)}</td>
                  <td><strong>{tien(p.con_no)}</strong></td>
                  <td>{ngay(p.han_dong) || '—'}</td>
                  <td>{pillTrangThai(p.trang_thai)}</td>
                  <td>
                    {p.con_no > 0 && (
                      <button type="button" className="tc-nut-chinh" style={{ padding: '5px 10px', fontSize: 12 }} onClick={() => void tra(p)}>
                        Thanh toán
                      </button>
                    )}
                  </td>
                </tr>
              ))}
              {!phieuLoc.length && <tr><td colSpan={10}>Chưa có phiếu học phí.</td></tr>}
            </tbody>
          </table>
        </div>
      </section>

      <section className="khoi">
        <div className="tq-khoi-dau">
          <div>
            <h2 className="tq-khoi-tieu-de">Thông tin thanh toán</h2>
            <span style={{ fontSize: 12, color: '#64748b' }}>Thanh toán trực tuyến hoặc chuyển khoản đúng nội dung</span>
          </div>
        </div>
        {phieuChinh ? (
          <div className="tc-chuyen-khoan-hop">
            <div className="tc-ck-dong"><span>Học kỳ</span><strong>{phieuChinh.hoc_ky}</strong></div>
            <div className="tc-ck-dong"><span>Số tiền cần nộp</span><strong style={{ color: '#1d4ed8' }}>{tien(phieuChinh.con_no)}</strong></div>
            <div className="tc-ck-dong"><span>Hạn đóng</span><strong>{ngay(phieuChinh.han_dong) || 'Chưa đặt'}</strong></div>
            <div>
              <span style={{ fontSize: 12, color: '#64748b', display: 'block', marginBottom: 6 }}>Nội dung chuyển khoản</span>
              <div className="tc-ck-noi-dung">{noiDungCk}</div>
            </div>
            <button
              type="button"
              className="tc-nut-phu"
              onClick={() => {
                void navigator.clipboard?.writeText(noiDungCk)
                setTin('Đã sao chép nội dung chuyển khoản.')
              }}
            >
              <CopyIcon size={14} /> Sao chép nội dung CK
            </button>
          </div>
        ) : <p className="tq-trong">Hiện không có phiếu học phí nào.</p>}
      </section>
    </div>
  </>
}

function QuanLy() {
  const [tab, setTab] = useState<'phieu' | 'online' | 'chan' | 'don_gia' | 'mien_giam'>('phieu')
  const [hocKy, setHocKy] = useState<string[]>([])
  const [chon, setChon] = useState('')
  const [tuKhoa, setTuKhoa] = useState('')
  const [phieu, setPhieu] = useState<Phieu[]>([])
  const [donGia, setDonGia] = useState<DonGia[]>([])
  const [mienGiam, setMienGiam] = useState<MienGiam[]>([])
  const [nganh, setNganh] = useState<LuaChon[]>([])
  const [thu, setThu] = useState<Phieu | null>(null)
  const [moDonGia, setMoDonGia] = useState(false)
  const [moMienGiam, setMoMienGiam] = useState(false)
  const [xoaMg, setXoaMg] = useState<MienGiam | null>(null)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const taiPhieu = () => (chon ? api.phieu(chon, tuKhoa).then(setPhieu, baoLoi) : Promise.resolve())
  const taiKhac = () => Promise.all([api.donGia().then(setDonGia), api.mienGiam().then(setMienGiam)]).catch(baoLoi)
  useEffect(() => { api.hocKy().then(k => { setHocKy(k); setChon(k[0] ?? '') }, baoLoi); api.luaChon().then(setNganh, baoLoi); void taiKhac() }, [])
  useEffect(() => { void taiPhieu() }, [chon, tuKhoa])
  const xong = async (t = '') => {
    setLoi('')
    await Promise.all([taiPhieu(), taiKhac()])
    setTin(t)
  }

  function lap(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const han = String(new FormData(e.currentTarget).get('han') ?? '')
    api.lap(chon, han || null).then(k => xong(`Lập học phí thành công: tạo mới ${k.so_moi}, cập nhật ${k.so_cap_nhat}, giữ nguyên vì đã có thanh toán ${k.so_bo_qua}${k.so_thieu_don_gia ? `, bỏ qua vì thiếu đơn giá ${k.so_thieu_don_gia}` : ''}.`), baoLoi)
  }
  function ghi(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.thanhToan(thu!.id, Number(f.get('so_tien')), String(f.get('hinh_thuc')), String(f.get('ma_gd') ?? '') || null).then(() => { setThu(null); return xong('Ghi nhận thanh toán thành công.') }, baoLoi)
  }
  function luuDonGia(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuDonGia({ id: 0, nganh_id: Number(f.get('nganh')) || null, khoa_hoc: Number(f.get('khoa')) || null, don_gia: Number(f.get('gia')) }).then(() => {
      form.reset()
      setMoDonGia(false)
      return xong('Tạo đơn giá thành công. Lập lại học phí để áp dụng.')
    }, baoLoi)
  }
  function luuMienGiam(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuMienGiam({ loai: String(f.get('loai')), ma_sv: String(f.get('ma_sv')), hoc_ky: String(f.get('hk') ?? '') || null, phan_tram: Number(f.get('pt')), ly_do: String(f.get('ly_do')) }).then(() => {
      form.reset()
      setMoMienGiam(false)
      return xong('Thêm miễn giảm thành công. Lập lại học phí để áp dụng.')
    }, baoLoi)
  }

  return <>
    <h1>Tài chính - Học phí</h1>
    <p className="cong-cu">
      <button onClick={() => setTab('phieu')} disabled={tab === 'phieu'}>Phiếu học phí</button>
      <button onClick={() => setTab('online')} disabled={tab === 'online'}>Giao dịch online</button>
      <button onClick={() => setTab('chan')} disabled={tab === 'chan'}>Chặn do nợ</button>
      <button onClick={() => setTab('don_gia')} disabled={tab === 'don_gia'}>Đơn giá tín chỉ</button>
      <button onClick={() => setTab('mien_giam')} disabled={tab === 'mien_giam'}>Miễn giảm</button>
    </p>
    {tin && <p className="tc-thong-bao" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {tab === 'phieu' && <>
      <p className="cong-cu">
        <label>Học kỳ <select value={chon} onChange={e => setChon(e.target.value)}>{hocKy.map(k => <option key={k}>{k}</option>)}</select></label>
        <input aria-label="Tìm sinh viên" placeholder="Tìm theo mã hoặc họ tên" value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
      </p>
      <form className="khoi cong-cu" onSubmit={lap}>
        <label>Hạn đóng (để trống nếu giữ hạn đã đặt)<input name="han" type="date" /></label>
        <button disabled={!chon}>Lập học phí cho học kỳ {chon}</button>
      </form>
      {thu && <form key={thu.id} className="khoi bieu-mau" onSubmit={ghi}>
        <h2>Ghi thanh toán: {thu.ma_sv} - {thu.ho_ten}, còn nợ {tien(thu.con_no)}</h2>
        <label>Số tiền<input name="so_tien" type="number" min={1} max={thu.con_no} step={1} required defaultValue={thu.con_no} /></label>
        <label>Hình thức<select name="hinh_thuc"><option value="TIEN_MAT">Tiền mặt</option><option value="CHUYEN_KHOAN">Chuyển khoản</option></select></label>
        <label>Mã giao dịch (chuyển khoản, không được trùng)<input name="ma_gd" maxLength={50} /></label>
        <p><button>Ghi nhận</button> <button type="button" onClick={() => setThu(null)}>Hủy</button></p>
      </form>}
      <BangPhieu ds={phieu} quanLy hanh={p => p.con_no > 0 ? <button onClick={() => setThu(p)}>Ghi thanh toán</button> : <></>} />
    </>}
    {tab === 'online' && <GiaoDichOnlineTab />}
    {tab === 'chan' && <ChanTab />}
    {tab === 'don_gia' && <>
      <p className="cong-cu">
        <span>Đơn giá cụ thể nhất được áp dụng: ngành và khóa, rồi ngành, rồi khóa, rồi giá chung.</span>
        <button type="button" className="dt-nut-chinh" onClick={() => setMoDonGia(true)}><PlusIcon size={14} /> Thêm đơn giá mới</button>
      </p>
      <div className="khoi cuon"><table className="tq-bang"><thead><tr><th>Ngành</th><th>Khóa</th><th>Đơn giá</th></tr></thead>
        <tbody>{donGia.map(d => <tr key={d.id}><td>{d.ten_nganh ?? 'Mọi ngành'}</td><td>{d.khoa_hoc ? `K${d.khoa_hoc}` : 'Mọi khóa'}</td><td><strong>{tien(d.don_gia)}</strong></td></tr>)}</tbody></table></div>
    </>}
    {tab === 'mien_giam' && <>
      <p className="cong-cu">
        <button type="button" className="dt-nut-chinh" onClick={() => setMoMienGiam(true)}><PlusIcon size={14} /> Thêm miễn giảm mới</button>
      </p>
      <div className="khoi cuon"><table className="tq-bang"><thead><tr><th>Mã SV</th><th>Họ tên</th><th>Học kỳ</th><th>Miễn giảm</th><th>Lý do</th><th>Thao tác</th></tr></thead>
        <tbody>{mienGiam.map(m => <tr key={m.id}><td><strong>{m.ma_sv}</strong></td><td>{m.ho_ten}</td><td>{m.hoc_ky ?? 'Mọi học kỳ'}</td><td>{m.phan_tram}%{m.loai === 'NHA_NUOC' ? ' (Nhà nước, không trừ)' : ''}</td><td>{m.ly_do}</td>
          <td><button type="button" className="dt-nut-xoa" onClick={() => setXoaMg(m)}>Xóa</button></td></tr>)}</tbody></table></div>
    </>}

    <HopThoai mo={moDonGia} loai="them" tieuDe="Thêm đơn giá tín chỉ mới" moTa="Thiết lập đơn giá theo ngành và khóa tuyển sinh" nho onDong={() => setMoDonGia(false)}>
      <form onSubmit={luuDonGia}>
        <div className="ht-than">
          <div className="ht-luoi-2">
            <div className="ht-truong ht-truong-rong">
              <label className="ht-nhan" htmlFor="dg-nganh">Ngành</label>
              <select id="dg-nganh" name="nganh" className="ht-o-chon"><option value="">Mọi ngành</option>{nganh.map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select>
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="dg-khoa">Khóa (bỏ trống nếu mọi khóa)</label>
              <input id="dg-khoa" name="khoa" type="number" min={1} max={99} className="ht-o-nhap" />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="dg-gia">Đơn giá 1 tín chỉ (đồng)<span className="ht-bat-buoc">*</span></label>
              <input id="dg-gia" name="gia" type="number" min={1000} step={1000} className="ht-o-nhap" required />
            </div>
          </div>
        </div>
        <footer className="ht-chan"><div className="ht-chan-phai"><button type="button" className="ht-nut-huy" onClick={() => setMoDonGia(false)}>Hủy bỏ</button><NutLuu nhan="Lưu đơn giá mới" /></div></footer>
      </form>
    </HopThoai>

    <HopThoai mo={moMienGiam} loai="them" tieuDe="Thêm khoản miễn giảm mới" moTa="Áp dụng miễn giảm học phí cho sinh viên theo học kỳ" onDong={() => setMoMienGiam(false)}>
      <form onSubmit={luuMienGiam}>
        <div className="ht-than">
          <div className="ht-luoi-2">
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="mg-sv">Mã sinh viên<span className="ht-bat-buoc">*</span></label>
              <input id="mg-sv" name="ma_sv" className="ht-o-nhap" required maxLength={20} />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="mg-hk">Học kỳ (bỏ trống nếu mọi kỳ)</label>
              <input id="mg-hk" name="hk" className="ht-o-nhap" maxLength={20} placeholder="2026-2027.1" />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="mg-pt">Phần trăm miễn giảm (%)<span className="ht-bat-buoc">*</span></label>
              <input id="mg-pt" name="pt" type="number" min={1} max={100} step={0.5} className="ht-o-nhap" required />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="mg-loai">Nguồn miễn giảm</label>
              <select id="mg-loai" name="loai" className="ht-o-chon"><option value="TRUONG">Của trường (trừ vào phiếu)</option><option value="NHA_NUOC">Chính sách Nhà nước (không trừ)</option></select>
            </div>
            <div className="ht-truong ht-truong-rong">
              <label className="ht-nhan" htmlFor="mg-ly-do">Lý do<span className="ht-bat-buoc">*</span></label>
              <input id="mg-ly-do" name="ly_do" className="ht-o-nhap" required maxLength={200} />
            </div>
          </div>
        </div>
        <footer className="ht-chan"><div className="ht-chan-phai"><button type="button" className="ht-nut-huy" onClick={() => setMoMienGiam(false)}>Hủy bỏ</button><NutLuu nhan="Lưu miễn giảm mới" /></div></footer>
      </form>
    </HopThoai>

    <HopThoaiXacNhanXoa
      mo={xoaMg !== null}
      tieuDe="Xác nhận xóa miễn giảm"
      maXacNhan={xoaMg?.ma_sv ?? ''}
      tenDoiTuong={xoaMg ? `${xoaMg.ma_sv} - ${xoaMg.ho_ten}` : ''}
      thongTinPhu={xoaMg ? `${xoaMg.phan_tram}% · ${xoaMg.hoc_ky ?? 'Mọi học kỳ'} · ${xoaMg.ly_do}` : undefined}
      canhBao="Sau khi xóa khoản miễn giảm này, cần lập lại học phí để cập nhật số tiền phải đóng trên phiếu."
      onDong={() => setXoaMg(null)}
      onXacNhan={async () => {
        if (!xoaMg) return
        await api.xoaMienGiam(xoaMg.id)
        setXoaMg(null)
        await xong('Xóa miễn giảm thành công. Lập lại học phí để áp dụng.')
      }}
    />
  </>
}

const TT_GD = { CHO: 'Đang chờ', THANH_CONG: 'Thành công', THAT_BAI: 'Thất bại', HET_HAN: 'Hết hạn', CAN_XU_LY: 'Cần xử lý' }

function GiaoDichOnlineTab() {
  const [ds, setDs] = useState<GiaoDichOnline[]>([])
  const [loc, setLoc] = useState('')
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const tai = () => api.giaoDich(loc).then(d => { setLoi(''); setDs(d) }, (e: Error) => setLoi(e.message))
  useEffect(() => { void tai() }, [loc])
  return <>
    <p>Giao dịch "Cần xử lý" là cổng đã thu tiền nhưng phiếu không còn nợ để ghi (ví dụ đã đóng bằng cách khác): cần hoàn tiền cho sinh viên.</p>
    {tin && <p className="tc-thong-bao" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <label>Trạng thái <select value={loc} onChange={e => setLoc(e.target.value)}><option value="">Tất cả</option>{Object.entries(TT_GD).map(([k, v]) => <option key={k} value={k}>{v}</option>)}</select></label>
      <button onClick={() => api.hetHan().then(r => { setTin(`Đóng giao dịch thành công: đã đóng ${r.so_giao_dich} giao dịch chờ quá 15 phút.`); return tai() }, (e: Error) => setLoi(e.message))}>Đóng giao dịch chờ quá 15 phút</button>
    </p>
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã giao dịch</th><th>Mã SV</th><th>Họ tên</th><th>Học kỳ</th><th>Số tiền</th><th>Cổng</th><th>Trạng thái</th><th>Tạo lúc</th><th>Mã của cổng</th></tr></thead>
      <tbody>{ds.map(g => <tr key={g.id}><td>{g.ma_giao_dich}</td><td>{g.ma_sv}</td><td>{g.ho_ten}</td><td>{g.hoc_ky}</td><td>{tien(g.so_tien)}</td><td>{g.nha_cung_cap}</td>
        <td>{TT_GD[g.trang_thai]}</td><td>{new Date(g.created_time).toLocaleString('vi-VN')}</td><td>{g.ma_giao_dich_ncc}</td></tr>)}
        {!ds.length && <tr><td colSpan={9}>Chưa có giao dịch.</td></tr>}</tbody></table></div>
  </>
}

const ngayVn = (s: string) => new Date(s).toLocaleDateString('vi-VN')

function ChanTab() {
  const [chan, setChan] = useState<BiChan[]>([])
  const [mt, setMt] = useState<MienTru[]>([])
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => Promise.all([api.biChan().then(setChan), api.mienTru().then(setMt)]).catch(baoLoi)
  useEffect(() => { void tai() }, [])
  const xong = async (t: string) => { setLoi(''); await tai(); setTin(t) }

  function them(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuMienTru({ ma_sv: String(f.get('ma_sv')), den_ngay: String(f.get('den')), ly_do: String(f.get('ly_do')) }).then(() => { form.reset(); return xong('Cấp miễn trừ thành công.') }, baoLoi)
  }

  return <>
    <p>Quy tắc mặc định: có phiếu còn nợ từ 100.000 đ trở lên và quá hạn từ 7 ngày thì chặn đăng ký tín chỉ mới và tải bảng điểm. Sửa ở bảng <code>sys_cau_hinh_hoc_vu</code> (các mục <code>cong_no_chan_...</code>).</p>
    {tin && <p className="tc-thong-bao" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <form className="khoi bieu-mau" onSubmit={them}>
      <h2>Miễn trừ tạm thời (ví dụ cho gia hạn đóng)</h2>
      <label>Mã sinh viên<input name="ma_sv" required maxLength={20} /></label>
      <label>Đến ngày (tối đa 180 ngày)<input name="den" type="date" required /></label>
      <label>Lý do<input name="ly_do" required maxLength={200} /></label>
      <p><button>Miễn trừ</button></p>
    </form>
    <div className="khoi cuon"><h2>Đang bị chặn ({chan.length})</h2><table>
      <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Học kỳ nợ</th><th>Còn nợ</th><th>Quá hạn (ngày)</th></tr></thead>
      <tbody>{chan.map(c => <tr key={c.ma_sv}><td>{c.ma_sv}</td><td>{c.ho_ten}</td><td>{c.ma_lop}</td><td>{c.hoc_ky}</td><td>{tien(c.so_tien_no)}</td><td>{c.so_ngay_qua_han}</td></tr>)}
        {!chan.length && <tr><td colSpan={6}>Không có sinh viên nào đang bị chặn.</td></tr>}</tbody></table></div>
    <div className="khoi cuon"><h2>Miễn trừ đã cấp</h2><table>
      <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Đến ngày</th><th>Lý do</th><th /></tr></thead>
      <tbody>{mt.map(m => <tr key={m.id}><td>{m.ma_sv}</td><td>{m.ho_ten}</td><td>{ngayVn(m.den_ngay)}</td><td>{m.ly_do}</td>
        <td><button onClick={() => confirm('Thu hồi miễn trừ này?') && api.xoaMienTru(m.id).then(() => xong('Thu hồi miễn trừ thành công.'), baoLoi)}>Thu hồi</button></td></tr>)}</tbody></table></div>
  </>
}
