import { useEffect, useState, type FormEvent } from 'react'
import { PlusIcon } from '@primer/octicons-react'
import { donViApi, type DonVi, type NhatKy } from '../../api/donViApi'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'

export function DonViPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<DonVi[]>([])
  const [moThem, setMoThem] = useState(false)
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
      setMoThem(false)
      setLoi('')
      await tai()
      setTin(khoa ? 'Tạo bộ môn thành công.' : 'Tạo khoa thành công.')
    } catch (err) { baoLoi(err instanceof Error ? err : new Error('Không tạo được đơn vị.')) }
  }

  return <>
    <div className="dt-dau">
      <div>
        <h1>{suaDuoc ? 'Khoa & Bộ môn' : 'Đơn vị của tôi'}</h1>
        <p>Danh sách các Khoa và Bộ môn trực thuộc trong cơ cấu tổ chức nhà trường</p>
      </div>
      {suaDuoc && (
        <button type="button" className="dt-nut-chinh" onClick={() => setMoThem(true)}>
          <PlusIcon size={14} /> Thêm đơn vị mới
        </button>
      )}
    </div>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <div className="khoi cuon"><table className="tq-bang"><thead><tr><th>Loại</th><th>Mã</th><th>Tên</th></tr></thead>
      <tbody>
        {ds.map(d => <tr key={d.loai + d.id}><td>{d.loai === 'KHOA' ? <span className="dt-tag-xanh">Khoa</span> : '— Bộ môn'}</td><td><strong>{d.ma}</strong></td><td>{d.ten}</td></tr>)}
        {!ds.length && <tr><td colSpan={3}>Chưa có đơn vị nào trong phạm vi của bạn.</td></tr>}
      </tbody></table></div>

    <HopThoai
      mo={moThem}
      loai="them"
      tieuDe="Thêm mới Khoa / Bộ môn"
      moTa="Khai báo đơn vị tổ chức mới vào hệ thống"
      nho
      onDong={() => setMoThem(false)}
    >
      <form onSubmit={them}>
        <div className="ht-than">
          <div className="ht-luoi-2">
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="dv-ma">Mã đơn vị<span className="ht-bat-buoc">*</span></label>
              <input id="dv-ma" name="ma" className="ht-o-nhap" placeholder="VD: CNTT" required maxLength={20} />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="dv-khoa">Trực thuộc</label>
              <select id="dv-khoa" name="khoa_id" className="ht-o-chon">
                <option value="">Là một khoa</option>
                {ds.filter(d => d.loai === 'KHOA').map(k => <option key={k.id} value={k.id}>Bộ môn thuộc {k.ten}</option>)}
              </select>
            </div>
            <div className="ht-truong ht-truong-rong">
              <label className="ht-nhan" htmlFor="dv-ten">Tên đơn vị<span className="ht-bat-buoc">*</span></label>
              <input id="dv-ten" name="ten" className="ht-o-nhap" placeholder="Tên khoa hoặc bộ môn..." required maxLength={200} />
            </div>
          </div>
        </div>
        <footer className="ht-chan">
          <div className="ht-chan-phai">
            <button type="button" className="ht-nut-huy" onClick={() => setMoThem(false)}>Hủy bỏ</button>
            <NutLuu nhan="Lưu đơn vị mới" />
          </div>
        </footer>
      </form>
    </HopThoai>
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
