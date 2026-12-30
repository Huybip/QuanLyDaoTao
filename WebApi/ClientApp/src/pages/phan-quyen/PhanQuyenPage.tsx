import { useEffect, useState, type FormEvent } from 'react'
import { phanQuyenApi, type MaTran } from '../../api/phanQuyenApi'

export default function PhanQuyenPage() {
  const [mt, setMt] = useState<MaTran>()
  const [vaiTro, setVaiTro] = useState('QUAN_TRI')
  const [chon, setChon] = useState<string[]>([])
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => phanQuyenApi.maTran().then(setMt, baoLoi)
  useEffect(() => { void tai() }, [])
  useEffect(() => { setChon(mt?.quyen.filter(q => q.vai_tro === vaiTro).map(q => q.chuc_nang) ?? []) }, [mt, vaiTro])

  const luu = () => phanQuyenApi.luu(vaiTro, chon).then(async () => {
    setLoi('')
    await tai()
    setTin('Lưu phân quyền thành công. Người dùng cần tải lại trang để thấy menu mới.')
  }, baoLoi)

  function them(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    phanQuyenApi.themVaiTro(String(f.get('ma')), String(f.get('ten'))).then(async () => {
      form.reset()
      setLoi('')
      await tai()
      setTin('Tạo vai trò thành công.')
    }, baoLoi)
  }

  return <>
    <h1>Phân quyền</h1>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <form className="cong-cu" onSubmit={them}>
      <input name="ma" aria-label="Mã vai trò" placeholder="MA_VAI_TRO" required pattern="[A-Z0-9_]{2,30}" />
      <input name="ten" aria-label="Tên vai trò" placeholder="Tên vai trò" required maxLength={100} />
      <button>Tạo vai trò</button>
    </form>
    <div className="khoi bieu-mau">
      <label>Vai trò<select value={vaiTro} onChange={e => { setVaiTro(e.target.value); setTin('') }}>
        {mt?.vai_tro.map(v => <option key={v.ma} value={v.ma}>{v.ten}</option>)}</select></label>
      <fieldset><legend>Chức năng được dùng</legend>{mt?.chuc_nang.map(c => {
        const khoa = vaiTro === 'QUAN_TRI' ? c.bat_buoc : c.chi_quan_tri
        return <label key={c.ma} className="chon-o"><input type="checkbox" disabled={khoa} checked={chon.includes(c.ma)}
          onChange={e => setChon(e.target.checked ? [...chon, c.ma] : chon.filter(m => m !== c.ma))} />{c.ten}</label>
      })}</fieldset>
      <p><button onClick={luu} disabled={!mt}>Lưu quyền</button></p>
    </div>
  </>
}
