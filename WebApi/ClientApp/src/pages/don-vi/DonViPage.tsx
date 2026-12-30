import { useEffect, useState, type FormEvent } from 'react'
import { donViApi, type DonVi, type NhatKy } from '../../api/donViApi'

export function DonViPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<DonVi[]>([])
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => donViApi.danhSach().then(setDs, baoLoi)
  useEffect(() => { void tai() }, [])

  async function them(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    const khoa = Number(f.get('khoa_id')) || null
    try {
      await donViApi.them({ loai: khoa ? 'BO_MON' : 'KHOA', khoa_id: khoa, ma: String(f.get('ma')), ten: String(f.get('ten')) })
      form.reset()
      setLoi('')
      await tai()
      setTin(khoa ? 'Tạo bộ môn thành công.' : 'Tạo khoa thành công.')
    } catch (err) { baoLoi(err instanceof Error ? err : new Error('Không tạo được đơn vị.')) }
  }

  return <>
    <h1>{suaDuoc ? 'Khoa & Bộ môn' : 'Đơn vị của tôi'}</h1>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {suaDuoc && <form className="cong-cu" onSubmit={them}>
      <input name="ma" aria-label="Mã" placeholder="Mã" required maxLength={20} />
      <input name="ten" aria-label="Tên" placeholder="Tên đơn vị" required maxLength={200} />
      <select name="khoa_id" aria-label="Trực thuộc"><option value="">Là một khoa</option>
        {ds.filter(d => d.loai === 'KHOA').map(k => <option key={k.id} value={k.id}>Bộ môn thuộc {k.ten}</option>)}</select>
      <button>Thêm</button>
    </form>}
    <div className="khoi cuon"><table><thead><tr><th>Loại</th><th>Mã</th><th>Tên</th></tr></thead>
      <tbody>
        {ds.map(d => <tr key={d.loai + d.id}><td>{d.loai === 'KHOA' ? 'Khoa' : '— Bộ môn'}</td><td>{d.ma}</td><td>{d.ten}</td></tr>)}
        {!ds.length && <tr><td colSpan={3}>Chưa có đơn vị nào trong phạm vi của bạn.</td></tr>}
      </tbody></table></div>
  </>
}

export function NhatKyPage() {
  const [ds, setDs] = useState<NhatKy[]>([])
  const [loi, setLoi] = useState('')
  useEffect(() => { donViApi.nhatKy().then(setDs, (e: Error) => setLoi(e.message)) }, [])
  return <>
    <h1>Nhật ký hệ thống</h1><p>200 sự kiện mới nhất</p>
    {loi && <p role="alert">{loi}</p>}
    <div className="khoi cuon"><table><thead><tr><th>Thời gian</th><th>Người thực hiện</th><th>Hành động</th><th>Đối tượng</th><th>Nội dung</th></tr></thead>
      <tbody>{ds.map(n => <tr key={n.id}><td>{new Date(n.created_time).toLocaleString('vi-VN')}</td><td>{n.ten_dang_nhap}</td><td>{n.hanh_dong}</td><td>{n.doi_tuong_id}</td><td>{n.noi_dung}</td></tr>)}</tbody>
    </table></div>
  </>
}
