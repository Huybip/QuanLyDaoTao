import { useEffect, useState, type FormEvent } from 'react'
import { PlusIcon, TrashIcon } from '@primer/octicons-react'
import { khaoThiApi as api, type LichThi, type ThiSinh } from '../../api/khaoThiApi'
import type { LuaChon } from '../../api/daoTaoApi'
import { HopThoai, HopThoaiXacNhanXoa, NutLuu } from '../tong-quan/HopThoai'

const ngay = (s: string) => new Date(s).toLocaleDateString('vi-VN')

export default function KhaoThiPage({ quanLy }: { quanLy: boolean }) {
  const [ds, setDs] = useState<LichThi[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [sua, setSua] = useState<Partial<LichThi> | null>(null)
  const [xoaItem, setXoaItem] = useState<LichThi | null>(null)
  const [xep, setXep] = useState<LichThi | null>(null)
  const [chonPhong, setChonPhong] = useState<number[]>([])
  const [thiSinh, setThiSinh] = useState<{ lich: LichThi; ds: ThiSinh[] } | null>(null)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => Promise.all([api.lich().then(setDs), quanLy ? api.luaChon().then(setLc) : 0]).catch(baoLoi)
  useEffect(() => { void tai() }, [])
  const xong = async (thongDiep: string) => {
    setLoi('')
    setSua(null)
    setXep(null)
    await tai()
    setTin(thongDiep)
  }
  const nhom = (n: string) => lc.filter(x => x.nhom === n)

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luu({ id: sua?.id ?? 0, lop_id: Number(f.get('lop') ?? sua?.lop_id), ngay_thi: String(f.get('ngay')), ca_thi: Number(f.get('ca')), hinh_thuc: String(f.get('hinh_thuc')) })
      .then(() => xong(sua?.id ? 'Cập nhật lịch thi thành công.' : 'Tạo lịch thi thành công.'), baoLoi)
  }

  return <>
    <div className="dt-dau">
      <div>
        <h1>Khảo thí</h1>
        <p>{quanLy ? 'Mỗi lớp học phần có một lịch thi. Xếp phòng sẽ chia thí sinh vào các phòng đã chọn và đánh số báo danh.' : 'Lịch thi đã được công bố.'}</p>
      </div>
      {quanLy && (
        <button type="button" className="dt-nut-chinh" onClick={() => setSua({})}>
          <PlusIcon size={14} /> Thêm lịch thi mới
        </button>
      )}
    </div>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}

    {xep && <div className="khoi bieu-mau">
      <h2>Xếp phòng thi: {xep.ma_lop}, {xep.si_so} thí sinh</h2>
      <fieldset><legend>Chọn phòng (không được trùng lịch thi khác cùng ngày, ca)</legend>
        {nhom('PHONG').map(x => <label key={x.id} className="chon-o"><input type="checkbox" checked={chonPhong.includes(x.id)}
          onChange={e => setChonPhong(e.target.checked ? [...chonPhong, x.id] : chonPhong.filter(i => i !== x.id))} />{x.ten}</label>)}</fieldset>
      <p><button disabled={!chonPhong.length} onClick={() => api.xepPhong(xep.id, chonPhong).then(() => xong('Xếp phòng thi thành công.'), baoLoi)}>Xếp phòng</button> <button onClick={() => setXep(null)}>Hủy</button></p>
    </div>}

    {thiSinh && <div className="khoi cuon" style={{ marginBottom: 16 }}><h2>Thí sinh lớp {thiSinh.lich.ma_lop}</h2><p><button onClick={() => setThiSinh(null)}>Đóng</button></p>
      <table className="tq-bang"><thead><tr><th>SBD</th><th>Mã SV</th><th>Họ tên</th><th>Phòng</th></tr></thead>
        <tbody>{thiSinh.ds.map(t => <tr key={t.so_bao_danh}><td>{t.so_bao_danh}</td><td>{t.ma_sv}</td><td>{t.ho_ten}</td><td>{t.phong}</td></tr>)}
          {!thiSinh.ds.length && <tr><td colSpan={4}>Chưa xếp phòng.</td></tr>}</tbody></table></div>}

    <div className="khoi cuon"><table className="tq-bang">
      <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Ngày</th><th>Giờ</th><th>Hình thức</th><th>Phòng</th><th>SBD của tôi</th>{quanLy && <><th>Xếp chỗ</th><th>Trạng thái</th></>}<th>Thao tác</th></tr></thead>
      <tbody>{ds.map(d => <tr key={d.id}><td>{d.hoc_ky}</td><td><strong>{d.ma_lop}</strong></td><td>{d.ten}</td><td>{ngay(d.ngay_thi)}</td><td>{d.gio_bat_dau} ({d.thoi_luong_phut} phút)</td><td>{d.hinh_thuc}</td>
        <td>{d.phong_cua_toi ?? d.phong ?? '—'}</td><td>{d.so_bao_danh ?? '—'}</td>
        {quanLy && <><td>{d.so_xep}/{d.si_so}</td><td><span className={d.trang_thai === 'CONG_BO' ? 'dt-tag-xanh' : 'dt-tag-cam'}>{d.trang_thai === 'CONG_BO' ? 'Đã công bố' : 'Nháp'}</span></td></>}
        <td>
          <div className="dt-thao-tac">
            <button type="button" className="dt-nut-sua" onClick={() => api.thiSinh(d.id).then(x => setThiSinh({ lich: d, ds: x }), baoLoi)}>Thí sinh</button>
            {quanLy && d.trang_thai === 'NHAP' && <>
              <button type="button" className="dt-nut-sua" onClick={() => setSua(d)}>Sửa</button>
              <button type="button" className="dt-nut-sua" onClick={() => { setXep(d); setChonPhong([]) }}>Xếp phòng</button>
              <button type="button" className="dt-nut-duyet" onClick={() => api.congBo(d.id).then(() => xong('Công bố lịch thi thành công.'), baoLoi)}>Công bố</button>
              <button type="button" className="dt-nut-xoa" onClick={() => setXoaItem(d)}>Xóa</button></>}
            {quanLy && d.trang_thai === 'CONG_BO' && <button type="button" className="dt-nut-sua" onClick={() => api.huyCongBo(d.id).then(() => xong('Hủy công bố lịch thi thành công.'), baoLoi)}>Hủy công bố</button>}
          </div>
        </td></tr>)}
        {!ds.length && <tr><td colSpan={11}>Chưa có lịch thi.</td></tr>}</tbody></table></div>

    <HopThoai
      mo={sua !== null}
      loai={sua?.id ? 'sua' : 'them'}
      tieuDe={sua?.id ? 'Chỉnh sửa lịch thi' : 'Thêm mới lịch thi'}
      moTa="Chọn lớp học phần, ngày thi, ca thi và hình thức thi"
      nho
      onDong={() => setSua(null)}
    >
      {sua && (
        <form key={sua.id ?? 0} onSubmit={luu}>
          <div className="ht-than">
            {sua.id && (
              <div className="ht-tom-tat">
                <div className="ht-tom-tat-trai">
                  <span className="ht-ma-tag">{sua.ma_lop}</span>
                  <span className="ht-tom-tat-ten">{sua.ten}</span>
                </div>
                <span className="ht-tom-tat-phu">{sua.hoc_ky}</span>
              </div>
            )}
            <div className="ht-luoi-2">
              {!sua.id && (
                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="kt-lop">Lớp học phần (chưa có lịch thi)<span className="ht-bat-buoc">*</span></label>
                  <select id="kt-lop" name="lop" className="ht-o-chon" required>
                    <option value="">Chọn lớp học phần</option>
                    {nhom('LOP').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                  </select>
                </div>
              )}
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="kt-ngay">Ngày thi<span className="ht-bat-buoc">*</span></label>
                <input id="kt-ngay" name="ngay" type="date" className="ht-o-nhap" required defaultValue={sua.ngay_thi?.slice(0, 10)} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="kt-ca">Ca thi</label>
                <select id="kt-ca" name="ca" className="ht-o-chon" defaultValue={sua.ca_thi ?? 1}>
                  {nhom('CA').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                </select>
              </div>
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="kt-ht">Hình thức thi<span className="ht-bat-buoc">*</span></label>
                <input id="kt-ht" name="hinh_thuc" className="ht-o-nhap" required maxLength={50} placeholder="Tự luận, trắc nghiệm..." defaultValue={sua.hinh_thuc} />
              </div>
            </div>
          </div>
          <footer className="ht-chan">
            {sua.id && (
              <button
                type="button"
                className="ht-nut-xoa-chu"
                onClick={() => {
                  const muc = ds.find(x => x.id === sua.id)
                  setSua(null)
                  if (muc) setXoaItem(muc)
                }}
              >
                <TrashIcon size={14} /> Xóa lịch thi này
              </button>
            )}
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setSua(null)}>Hủy bỏ</button>
              <NutLuu nhan={sua.id ? 'Lưu thay đổi' : 'Lưu lịch thi mới'} />
            </div>
          </footer>
        </form>
      )}
    </HopThoai>

    <HopThoaiXacNhanXoa
      mo={xoaItem !== null}
      tieuDe="Xác nhận xóa lịch thi"
      maXacNhan={xoaItem?.ma_lop ?? ''}
      tenDoiTuong={xoaItem ? `${xoaItem.ma_lop} - ${xoaItem.ten}` : ''}
      thongTinPhu={xoaItem ? `${ngay(xoaItem.ngay_thi)} · ${xoaItem.gio_bat_dau} · ${xoaItem.hinh_thuc}` : undefined}
      trangThaiTag="Nháp"
      canhBao="Lịch thi và toàn bộ phân công phòng thi/số báo danh của lớp này (nếu có) sẽ bị xóa."
      onDong={() => setXoaItem(null)}
      onXacNhan={async () => {
        if (!xoaItem) return
        await api.xoa(xoaItem.id)
        setXoaItem(null)
        await xong('Xóa lịch thi thành công.')
      }}
    />
  </>
}
