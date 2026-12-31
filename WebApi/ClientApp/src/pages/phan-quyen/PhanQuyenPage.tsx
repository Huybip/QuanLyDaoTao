import { useEffect, useState, type FormEvent } from 'react'
import { PlusIcon } from '@primer/octicons-react'
import { phanQuyenApi, type MaTran } from '../../api/phanQuyenApi'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'

export default function PhanQuyenPage() {
  const [mt, setMt] = useState<MaTran>()
  const [vaiTro, setVaiTro] = useState('QUAN_TRI')
  const [chon, setChon] = useState<string[]>([])
  const [moThem, setMoThem] = useState(false)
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
      setMoThem(false)
      setLoi('')
      await tai()
      setTin('Tạo vai trò thành công.')
    }, baoLoi)
  }

  return <>
    <div className="dt-dau">
      <div>
        <h1>Phân quyền</h1>
        <p>Thiết lập vai trò và danh sách chức năng được phép sử dụng</p>
      </div>
      <button type="button" className="dt-nut-chinh" onClick={() => setMoThem(true)}>
        <PlusIcon size={14} /> Tạo vai trò mới
      </button>
    </div>

    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}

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

    <HopThoai
      mo={moThem}
      loai="them"
      tieuDe="Tạo vai trò mới"
      moTa="Khai báo mã vai trò (chữ hoa, số, gạch dưới) và tên hiển thị"
      nho
      onDong={() => setMoThem(false)}
    >
      <form onSubmit={them}>
        <div className="ht-than">
          <div className="ht-luoi-2">
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="vt-ma">Mã vai trò<span className="ht-bat-buoc">*</span></label>
              <input id="vt-ma" name="ma" className="ht-o-nhap" placeholder="MA_VAI_TRO" required pattern="[A-Z0-9_]{2,30}" />
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="vt-ten">Tên vai trò<span className="ht-bat-buoc">*</span></label>
              <input id="vt-ten" name="ten" className="ht-o-nhap" placeholder="Tên vai trò" required maxLength={100} />
            </div>
          </div>
        </div>
        <footer className="ht-chan">
          <div className="ht-chan-phai">
            <button type="button" className="ht-nut-huy" onClick={() => setMoThem(false)}>Hủy bỏ</button>
            <NutLuu nhan="Lưu vai trò mới" />
          </div>
        </footer>
      </form>
    </HopThoai>
  </>
}
