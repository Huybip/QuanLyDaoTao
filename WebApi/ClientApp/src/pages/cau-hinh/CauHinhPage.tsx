import { useEffect, useState } from 'react'
import { AppButton, Button, Page, PageCaption } from '../../components-ui'
import { cauHinhApi, type CauHinhHocVu } from '../../api/cauHinhApi'
import './CauHinhPage.css'

const NHOM: Record<CauHinhHocVu['nhom'], string> = {
  CANH_BAO: 'Cảnh báo học vụ',
  CHAN_DANG_KY: 'Công nợ và tiên quyết',
  TOT_NGHIEP: 'Điều kiện tốt nghiệp',
}

function gioiHan(ma: string): { min: number; max: number; step: number } {
  if (ma.startsWith('gpa_') || ma === 'tot_nghiep_gpa_toi_thieu') return { min: 0, max: 4, step: 0.01 }
  if (ma === 'cong_no_chan_so_ngay') return { min: 1, max: 3650, step: 1 }
  if (ma === 'cong_no_chan_so_tien') return { min: 0, max: 1000000000, step: 1 }
  if (ma === 'tot_nghiep_ha_bac_hoc_lai_phan_tram') return { min: 0, max: 100, step: 0.01 }
  return { min: 0, max: 400, step: 1 }
}

function laBatTat(ma: string) {
  return [
    'cong_no_chan_dang_ky', 'cong_no_chan_bang_diem', 'ctdt_chan_tien_quyet',
    'tot_nghiep_het_no', 'tot_nghiep_chuan_dau_ra', 'tot_nghiep_yeu_cau_ctdt',
  ].includes(ma)
}

export default function CauHinhPage() {
  const [khoaHoc, setKhoaHoc] = useState<number[]>([])
  const [khoa, setKhoa] = useState<number>()
  const [ds, setDs] = useState<CauHinhHocVu[]>([])
  const [nhap, setNhap] = useState<Record<string, number>>({})
  const [dangTai, setDangTai] = useState(true)
  const [dangLuu, setDangLuu] = useState('')
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')

  useEffect(() => {
    let active = true
    cauHinhApi.khoaHoc().then(
      dsKhoa => {
        if (!active) return
        setKhoaHoc(dsKhoa)
        setKhoa(dsKhoa[0])
        setLoi('')
      },
      (e: Error) => { if (active) setLoi(e.message) },
    ).finally(() => { if (active) setDangTai(false) })
    return () => { active = false }
  }, [])

  useEffect(() => {
    if (khoa === undefined) return
    let active = true
    setDangTai(true)
    cauHinhApi.hocVu(khoa).then(
      rows => {
        if (!active) return
        setDs(rows)
        setNhap(Object.fromEntries(rows.map(row => [row.ma, row.gia_tri])))
        setLoi('')
      },
      (e: Error) => { if (active) { setDs([]); setLoi(e.message) } },
    ).finally(() => { if (active) setDangTai(false) })
    return () => { active = false }
  }, [khoa])

  const taiLai = () => {
    if (khoa === undefined) return Promise.resolve()
    return cauHinhApi.hocVu(khoa).then(rows => {
      setDs(rows)
      setNhap(Object.fromEntries(rows.map(row => [row.ma, row.gia_tri])))
    })
  }

  const luu = (row: CauHinhHocVu) => {
    const giaTri = nhap[row.ma]
    const range = gioiHan(row.ma)
    if (!Number.isFinite(giaTri) || giaTri < range.min || giaTri > range.max || (laBatTat(row.ma) && giaTri !== 0 && giaTri !== 1)) {
      setTin('')
      setLoi(`Giá trị “${row.mo_ta}” không hợp lệ.`)
      return
    }
    setDangLuu(row.ma)
    cauHinhApi.luuHocVu({ khoa_hoc: row.khoa_hoc, ma: row.ma, gia_tri: giaTri }).then(async () => {
      setTin(`Đã lưu cấu hình khóa K${row.khoa_hoc}.`)
      setLoi('')
      try { await taiLai() } catch (e) { setLoi(e instanceof Error ? e.message : 'Không tải lại được cấu hình.') }
    }, (e: Error) => { setTin(''); setLoi(e.message) }).finally(() => setDangLuu(''))
  }

  const khoiPhuc = (row: CauHinhHocVu) => {
    setDangLuu(row.ma)
    cauHinhApi.khoiPhucHocVu(row.khoa_hoc, row.ma).then(async () => {
      setTin(`Đã khôi phục giá trị mặc định cho khóa K${row.khoa_hoc}.`)
      setLoi('')
      try { await taiLai() } catch (e) { setLoi(e instanceof Error ? e.message : 'Không tải lại được cấu hình.') }
    }, (e: Error) => { setTin(''); setLoi(e.message) }).finally(() => setDangLuu(''))
  }

  const nhom = (Object.keys(NHOM) as CauHinhHocVu['nhom'][]).map(key => ({
    key,
    rows: ds.filter(row => row.nhom === key),
  }))

  return (
    <Page>
      <PageCaption
        tieuDe="Cấu hình hệ thống"
        moTa="Điều chỉnh ngưỡng học vụ theo khóa; giá trị mặc định được giữ nguyên nếu không ghi đè."
      >
        <label className="ch-cot-khoa">Khóa học
          <select aria-label="Chọn khóa học" value={khoa ?? ''} onChange={e => { setKhoa(Number(e.target.value)); setLoi(''); setTin('') }}>
            {khoaHoc.map(k => <option key={k} value={k}>K{k}</option>)}
          </select>
        </label>
      </PageCaption>

      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
      {loi && <p className="ch-loi" role="alert">{loi}</p>}
      {dangTai && <p className="ch-trong">Đang tải cấu hình...</p>}
      {!dangTai && !khoaHoc.length && !loi && <p className="ch-trong">Chưa có khóa học để cấu hình.</p>}
      {!dangTai && !!khoaHoc.length && nhom.map(group => (
        <section className="ch-nhom" key={group.key}>
          <header><h2>{NHOM[group.key]}</h2><p>Các quy tắc áp dụng riêng cho sinh viên khóa K{khoa}.</p></header>
          <div className="ch-bang">
            {group.rows.map(row => {
              const range = gioiHan(row.ma)
              const batTat = laBatTat(row.ma)
              const giaTri = nhap[row.ma]
              const hopLe = Number.isFinite(giaTri) && giaTri >= range.min && giaTri <= range.max
                && (range.step !== 1 || Number.isInteger(giaTri))
                && (!batTat || giaTri === 0 || giaTri === 1)
              const thayDoi = hopLe && giaTri !== row.gia_tri
              return (
                <article className="ch-dong" key={row.ma}>
                  <div className="ch-mo-ta">
                    <strong>{row.mo_ta}</strong>
                    <small>{row.ghi_de ? `Đang ghi đè mặc định (${row.gia_tri_mac_dinh})` : `Mặc định: ${row.gia_tri_mac_dinh}`}</small>
                    {!hopLe && <small className="ch-gia-tri-loi">Nhập giá trị từ {range.min} đến {range.max}{batTat ? ' (chỉ bật/tắt)' : ''}.</small>}
                  </div>
                  {batTat
                    ? <select
                        aria-label={row.mo_ta}
                        value={Number.isFinite(giaTri) ? giaTri : ''}
                        onChange={e => setNhap(prev => ({ ...prev, [row.ma]: Number(e.target.value) }))}
                      >
                        <option value={0}>Tắt</option><option value={1}>Bật</option>
                      </select>
                    : <input
                        aria-label={row.mo_ta}
                        type="number"
                        min={range.min}
                        max={range.max}
                        step={range.step}
                        value={Number.isFinite(giaTri) ? giaTri : ''}
                        onChange={e => setNhap(prev => ({ ...prev, [row.ma]: e.target.value === '' ? Number.NaN : Number(e.target.value) }))}
                      />}
                  <div className="ch-thao-tac">
                    <AppButton onClick={() => luu(row)} disabled={!thayDoi || dangLuu !== ''}>
                      {dangLuu === row.ma ? 'Đang lưu...' : 'Lưu'}
                    </AppButton>
                    {row.ghi_de && <Button bienThe="vien" onClick={() => khoiPhuc(row)} disabled={dangLuu !== ''}>Mặc định</Button>}
                  </div>
                </article>
              )
            })}
          </div>
        </section>
      ))}
      {!dangTai && !!khoaHoc.length && !ds.length && !loi && <p className="ch-trong">Chưa có dữ liệu cấu hình học vụ.</p>}
      <p className="ch-ghi-chu">Thay đổi chỉ áp dụng cho khóa đã chọn và được ghi vào nhật ký hệ thống. Những khóa chưa cấu hình tiếp tục dùng giá trị mặc định hiện hành.</p>
    </Page>
  )
}
