import { useEffect, useState, type FormEvent, type ReactNode } from 'react'
import { AlertIcon, BookIcon, CheckIcon, PencilIcon, TrashIcon } from '@primer/octicons-react'
import './HopThoai.css'

export function HopThoai({
  mo,
  loai = 'them',
  tieuDe,
  moTa,
  nho = false,
  onDong,
  children,
  chan,
}: {
  mo: boolean
  loai?: 'them' | 'sua' | 'xoa'
  tieuDe: string
  moTa?: string
  nho?: boolean
  onDong: () => void
  children: ReactNode
  chan?: ReactNode
}) {
  useEffect(() => {
    if (!mo) return
    function onKey(e: KeyboardEvent) {
      if (e.key === 'Escape') onDong()
    }
    document.addEventListener('keydown', onKey)
    return () => document.removeEventListener('keydown', onKey)
  }, [mo, onDong])

  if (!mo) return null

  const iconCls = loai === 'xoa' ? 'ht-icon ht-icon-xoa' : loai === 'sua' ? 'ht-icon ht-icon-sua' : 'ht-icon ht-icon-them'
  const Icon = loai === 'xoa' ? TrashIcon : loai === 'sua' ? PencilIcon : BookIcon

  return (
    <div className="ht-nen" onMouseDown={e => { if (e.target === e.currentTarget) onDong() }}>
      <section className={nho ? 'ht-hop ht-hop-nho' : 'ht-hop'} role="dialog" aria-modal="true">
        <header className="ht-dau">
          <div className="ht-dau-trai">
            <span className={iconCls} aria-hidden="true"><Icon size={17} /></span>
            <div>
              <h2 className="ht-tieu-de">{tieuDe}</h2>
              {moTa && <p className="ht-mo-ta">{moTa}</p>}
            </div>
          </div>
          <button type="button" className="ht-nut-dong" aria-label="Đóng hộp thoại" onClick={onDong}>×</button>
        </header>
        {children}
        {chan && <footer className="ht-chan">{chan}</footer>}
      </section>
    </div>
  )
}

export function HopThoaiXacNhanXoa({
  mo,
  tieuDe,
  moTa = 'Thao tác này không thể hoàn tác sau khi xác nhận',
  maXacNhan,
  tenDoiTuong,
  thongTinPhu,
  trangThaiTag,
  canhBao,
  nhanNut = 'Xác nhận xóa',
  onDong,
  onXacNhan,
}: {
  mo: boolean
  tieuDe: string
  moTa?: string
  maXacNhan: string
  tenDoiTuong: string
  thongTinPhu?: string
  trangThaiTag?: string
  canhBao: string
  nhanNut?: string
  onDong: () => void
  onXacNhan: () => Promise<void> | void
}) {
  const [nhapMa, setNhapMa] = useState('')
  const [loi, setLoi] = useState('')
  const [dangXoa, setDangXoa] = useState(false)

  useEffect(() => {
    if (mo) {
      setNhapMa('')
      setLoi('')
      setDangXoa(false)
    }
  }, [mo, maXacNhan])

  const khop = nhapMa.trim().toUpperCase() === maXacNhan.trim().toUpperCase()

  async function gui(e: FormEvent) {
    e.preventDefault()
    if (!khop) return
    setDangXoa(true)
    setLoi('')
    try {
      await onXacNhan()
    } catch (err) {
      setLoi(err instanceof Error ? err.message : 'Không thể thực hiện thao tác xóa.')
      setDangXoa(false)
    }
  }

  return (
    <HopThoai mo={mo} loai="xoa" tieuDe={tieuDe} moTa={moTa} nho onDong={onDong}>
      <form onSubmit={gui}>
        <div className="ht-than">
          <p style={{ margin: 0, fontSize: 13.5, color: '#334155' }}>
            Bạn có chắc chắn muốn xóa mục dưới đây khỏi hệ thống không?
          </p>

          <div className="ht-xoa-the">
            <div className="ht-xoa-the-dau">
              <span className="ht-xoa-ma">{maXacNhan}</span>
              {trangThaiTag && <span className="tq-the-nho">{trangThaiTag}</span>}
            </div>
            <strong style={{ fontSize: 14, color: '#0f172a' }}>{tenDoiTuong}</strong>
            {thongTinPhu && <span style={{ fontSize: 12.5, color: '#64748b' }}>{thongTinPhu}</span>}
          </div>

          <div className="ht-xoa-canh-bao">
            <AlertIcon size={16} />
            <span>{canhBao}</span>
          </div>

          <div className="ht-truong">
            <label className="ht-nhan" htmlFor="ht-xac-nhan-ma">
              Nhập mã <strong style={{ color: '#dc2626' }}>{maXacNhan}</strong> để xác nhận
            </label>
            <input
              id="ht-xac-nhan-ma"
              className="ht-o-nhap"
              value={nhapMa}
              onChange={e => setNhapMa(e.target.value)}
              placeholder={maXacNhan}
              autoFocus
            />
          </div>

          {loi && <p role="alert" style={{ margin: 0, fontSize: 12.5 }}>{loi}</p>}
        </div>

        <footer className="ht-chan">
          <div className="ht-chan-phai">
            <button type="button" className="ht-nut-huy" onClick={onDong}>Hủy bỏ</button>
            <button type="submit" className="ht-nut-xoa-do" disabled={!khop || dangXoa}>
              <TrashIcon size={14} /> {dangXoa ? 'Đang xử lý...' : nhanNut}
            </button>
          </div>
        </footer>
      </form>
    </HopThoai>
  )
}

export function NutLuu({ nhan }: { nhan: string }) {
  return (
    <button type="submit" className="ht-nut-luu">
      <CheckIcon size={14} /> {nhan}
    </button>
  )
}
