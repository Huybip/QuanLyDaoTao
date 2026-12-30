import { useEffect, useState, type FormEvent } from 'react'
import { daoTaoApi, type Dong, type LuaChon } from '../../api/daoTaoApi'

const CAU_HINH = {
  DAO_TAO: { loai: 'nganh', ten: 'Ngành', cha: 'Khoa', so: '' },
  HOC_PHAN: { loai: 'hoc-phan', ten: 'Học phần', cha: 'Bộ môn', so: 'Số tín chỉ' },
  LOP_HP: { loai: 'lop', ten: 'Lớp học phần', cha: 'Học phần', so: 'Sĩ số tối đa' },
}

export default function DaoTaoPage({ ma, quyen }: { ma: keyof typeof CAU_HINH; quyen: string[] }) {
  const c = CAU_HINH[ma]
  const lop = ma === 'LOP_HP'
  const suaDuoc = quyen.includes(`${ma}_SUA`)
  const [ds, setDs] = useState<Dong[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [sua, setSua] = useState<Partial<Dong> | null>(null)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => daoTaoApi.danhSach(c.loai).then(setDs, baoLoi)
  useEffect(() => { void tai(); if (suaDuoc) daoTaoApi.luaChon(c.loai).then(setLc, baoLoi) }, [])
  const xong = async (thongDiep: string) => {
    setLoi('')
    await tai()
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    const chu = (k: string) => String(f.get(k) ?? '') || null
    daoTaoApi.luu(c.loai, {
      id: sua?.id ?? 0, ma: chu('ma'), ten: chu('ten'), cha_id: Number(f.get('cha_id')),
      so: Number(f.get('so')) || null, hoc_ky: chu('hoc_ky'), giang_vien_id: Number(f.get('gv')) || null,
    }).then(() => {
      const thongDiep = sua?.id ? `Cập nhật ${c.ten.toLowerCase()} thành công.` : `Tạo ${c.ten.toLowerCase()} thành công.`
      setSua(null)
      return xong(thongDiep)
    }, baoLoi)
  }

  return <>
    <h1>{c.ten}</h1>
    <p className="cong-cu">
      {suaDuoc && <button onClick={() => setSua({})}>Thêm</button>}
      {quyen.includes('DAO_TAO_XUAT') && <a href={`/api/dao-tao/${c.loai}/xuat`} download>Xuất CSV</a>}
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {sua && <form key={sua.id ?? 0} className="khoi bieu-mau" onSubmit={luu}>
      <label>Mã<input name="ma" required maxLength={20} defaultValue={sua.ma} /></label>
      {!lop && <label>Tên<input name="ten" required maxLength={200} defaultValue={sua.ten ?? ''} /></label>}
      <label>{c.cha}<select name="cha_id" required defaultValue={sua.cha_id ?? ''}><option value="">Chọn</option>
        {lc.filter(x => x.nhom === 'CHA').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
      {c.so && <label>{c.so}<input name="so" type="number" required min={1} max={lop ? 500 : 20} defaultValue={sua.so ?? ''} /></label>}
      {lop && <label>Học kỳ<input name="hoc_ky" required maxLength={20} placeholder="2026-2027.1" defaultValue={sua.hoc_ky ?? ''} /></label>}
      {lop && <label>Giảng viên<select name="gv" defaultValue={sua.giang_vien_id ?? ''}><option value="">Chưa phân công</option>
        {lc.filter(x => x.nhom === 'GV').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>}
      <p><button>Lưu</button> <button type="button" onClick={() => setSua(null)}>Hủy</button></p>
    </form>}
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã</th><th>Tên</th><th>{c.cha}</th>{c.so && <th>{c.so}</th>}{lop && <><th>Học kỳ</th><th>Giảng viên</th></>}{ma === 'HOC_PHAN' && <th>Trạng thái</th>}<th /></tr></thead>
      <tbody>
        {ds.map(d => <tr key={d.id}><td>{d.ma}</td><td>{d.ten}</td><td>{d.ten_cha}</td>{c.so && <td>{d.so}</td>}
          {lop && <><td>{d.hoc_ky}</td><td>{d.ten_giang_vien ?? 'Chưa phân công'}</td></>}
          {ma === 'HOC_PHAN' && <td>{d.trang_thai === 'DA_DUYET' ? 'Đã duyệt' : 'Chờ duyệt'}</td>}
          <td>{suaDuoc && <button onClick={() => setSua(d)}>Sửa</button>}
            {d.trang_thai === 'NHAP' && quyen.includes('HOC_PHAN_DUYET') && <button onClick={() => daoTaoApi.duyet(d.id).then(() => xong('Duyệt học phần thành công.'), baoLoi)}>Duyệt</button>}</td></tr>)}
        {!ds.length && <tr><td colSpan={8}>Chưa có dữ liệu trong phạm vi của bạn.</td></tr>}
      </tbody>
    </table></div>
  </>
}
