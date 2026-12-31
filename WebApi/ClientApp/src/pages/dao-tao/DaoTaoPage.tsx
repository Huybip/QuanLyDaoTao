import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { BookIcon, CheckCircleIcon, ClockIcon, DownloadIcon, MortarBoardIcon, PeopleIcon, PlusIcon, SearchIcon, StackIcon } from '@primer/octicons-react'
import { ctdtApi, type TienQuyet } from '../../api/ctdtApi'
import { daoTaoApi, type Dong, type LuaChon } from '../../api/daoTaoApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import './DaoTaoPage.css'

const CAU_HINH = {
  DAO_TAO: {
    loai: 'nganh',
    ten: 'Ngành',
    tieuDe: 'Quản lý danh mục ngành đào tạo',
    moTa: 'Quản lý mã ngành, đơn vị khoa phụ trách và cấu trúc đào tạo',
    cha: 'Khoa',
    so: '',
  },
  HOC_PHAN: {
    loai: 'hoc-phan',
    ten: 'Học phần',
    tieuDe: 'Quản lý danh mục học phần',
    moTa: 'Chuẩn hóa mã học phần, định mức tín chỉ, học phần tiên quyết và trạng thái phê duyệt',
    cha: 'Bộ môn',
    so: 'Số tín chỉ',
  },
  LOP_HP: {
    loai: 'lop',
    ten: 'Lớp học phần',
    tieuDe: 'Quản lý lớp học phần',
    moTa: 'Danh sách lớp học phần, sĩ số tối đa, học kỳ và phân công giảng viên',
    cha: 'Học phần',
    so: 'Sĩ số tối đa',
  },
}

export default function DaoTaoPage({ ma, quyen }: { ma: keyof typeof CAU_HINH; quyen: string[] }) {
  const c = CAU_HINH[ma]
  const lop = ma === 'LOP_HP'
  const hocPhan = ma === 'HOC_PHAN'
  const suaDuoc = quyen.includes(`${ma}_SUA`)

  const [ds, setDs] = useState<Dong[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [tq, setTq] = useState<TienQuyet[]>([])
  const [sua, setSua] = useState<Partial<Dong> | null>(null)
  const [tuKhoa, setTuKhoa] = useState('')
  const [chaLoc, setChaLoc] = useState('ALL')
  const [trangThaiLoc, setTrangThaiLoc] = useState<'ALL' | 'DA_DUYET' | 'NHAP'>('ALL')
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')

  const baoLoi = (e: Error) => {
    setTin('')
    setLoi(e.message)
  }

  const tai = () =>
    Promise.all([
      daoTaoApi.danhSach(c.loai).then(setDs),
      hocPhan ? ctdtApi.tienQuyet().then(setTq).catch(() => [] as TienQuyet[]) : Promise.resolve(),
    ]).catch(baoLoi)

  useEffect(() => {
    void tai()
    if (suaDuoc) daoTaoApi.luaChon(c.loai).then(setLc, baoLoi)
  }, [ma])

  const xong = async (thongDiep: string) => {
    setLoi('')
    await tai()
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    const chu = (k: string) => String(f.get(k) ?? '') || null
    daoTaoApi
      .luu(c.loai, {
        id: sua?.id ?? 0,
        ma: chu('ma'),
        ten: chu('ten'),
        cha_id: Number(f.get('cha_id')),
        so: Number(f.get('so')) || null,
        hoc_ky: chu('hoc_ky'),
        giang_vien_id: Number(f.get('gv')) || null,
      })
      .then(() => {
        const thongDiep = sua?.id ? `Cập nhật ${c.ten.toLowerCase()} thành công.` : `Tạo ${c.ten.toLowerCase()} thành công.`
        setSua(null)
        return xong(thongDiep)
      }, baoLoi)
  }

  const dsCha = useMemo(
    () => [...new Set(ds.map(d => d.ten_cha).filter((x): x is string => Boolean(x)))],
    [ds],
  )

  const dsLoc = useMemo(() => {
    const q = tuKhoa.trim().toLowerCase()
    return ds.filter(d => {
      if (chaLoc !== 'ALL' && d.ten_cha !== chaLoc) return false
      if (hocPhan && trangThaiLoc === 'DA_DUYET' && d.trang_thai !== 'DA_DUYET') return false
      if (hocPhan && trangThaiLoc === 'NHAP' && d.trang_thai === 'DA_DUYET') return false
      if (
        q &&
        !d.ma.toLowerCase().includes(q) &&
        !(d.ten ?? '').toLowerCase().includes(q) &&
        !(d.ten_cha ?? '').toLowerCase().includes(q)
      ) {
        return false
      }
      return true
    })
  }, [ds, chaLoc, trangThaiLoc, tuKhoa, hocPhan])

  const soDaDuyet = ds.filter(d => d.trang_thai === 'DA_DUYET').length
  const soChoDuyet = ds.length - soDaDuyet
  const mapTq = useMemo(() => {
    const m = new Map<number, string[]>()
    for (const t of tq) {
      const cu = m.get(t.hoc_phan_id) ?? []
      cu.push(t.ma_tien_quyet)
      m.set(t.hoc_phan_id, cu)
    }
    return m
  }, [tq])

  return (
    <>
      <div className="dt-dau">
        <div>
          <h1>{c.tieuDe}</h1>
          <p>{c.moTa}</p>
        </div>
        <div className="dt-cong-cu">
          {dsCha.length > 0 && (
            <ChonMuc
              ariaLabel={`Lọc theo ${c.cha}`}
              giaTri={chaLoc}
              danhSach={[
                { giaTri: 'ALL', nhan: `Tất cả ${c.cha} (${ds.length})` },
                ...dsCha.map(ten => ({ giaTri: ten, nhan: ten })),
              ]}
              onChange={setChaLoc}
            />
          )}
          {quyen.includes('DAO_TAO_XUAT') && (
            <a className="dt-nut-phu" href={`/api/dao-tao/${c.loai}/xuat`} download>
              <DownloadIcon size={14} /> Xuất CSV
            </a>
          )}
          {suaDuoc && (
            <button type="button" className="dt-nut-chinh" onClick={() => setSua({})}>
              <PlusIcon size={14} /> Tạo {c.ten.toLowerCase()} mới
            </button>
          )}
        </div>
      </div>

      {hocPhan ? (
        <div className="dt-kpi-luoi">
          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Tổng số học phần</span>
              <span className="dt-kpi-so">{ds.length} HP</span>
              <span className="dt-kpi-phu">Thuộc {dsCha.length} bộ môn</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
              <BookIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Đã phê duyệt</span>
              <span className="dt-kpi-so" style={{ color: '#15803d' }}>{soDaDuyet} HP</span>
              <span className="dt-kpi-phu">{ds.length ? `${Math.round((1000 * soDaDuyet) / ds.length) / 10}% danh mục` : '0%'}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
              <CheckCircleIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Chờ phê duyệt</span>
              <span className="dt-kpi-so" style={{ color: soChoDuyet ? '#d97706' : '#0f172a' }}>{soChoDuyet} HP</span>
              <span className="dt-kpi-phu">{ds.length ? `${Math.round((1000 * soChoDuyet) / ds.length) / 10}% danh mục` : '0%'}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
              <ClockIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Có học phần tiên quyết</span>
              <span className="dt-kpi-so">{mapTq.size} HP</span>
              <span className="dt-kpi-phu">Theo cấu hình tiên quyết</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#ede9fe', color: '#4f46e5' }}>
              <StackIcon size={17} />
            </span>
          </div>
        </div>
      ) : (
        <div className="dt-kpi-luoi" style={{ gridTemplateColumns: 'repeat(3, minmax(0, 1fr))' }}>
          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Tổng số {c.ten.toLowerCase()}</span>
              <span className="dt-kpi-so">{ds.length}</span>
              <span className="dt-kpi-phu">Đang quản lý trong hệ thống</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
              <MortarBoardIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Số {c.cha.toLowerCase()}</span>
              <span className="dt-kpi-so">{dsCha.length}</span>
              <span className="dt-kpi-phu">Đơn vị phụ trách</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
              <StackIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">{lop ? 'Đã phân công giảng viên' : 'Kết quả lọc'}</span>
              <span className="dt-kpi-so">
                {lop ? ds.filter(d => d.giang_vien_id != null).length : dsLoc.length}
              </span>
              <span className="dt-kpi-phu">{lop ? `Trên tổng ${ds.length} lớp` : `Đang hiển thị`}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
              <PeopleIcon size={17} />
            </span>
          </div>
        </div>
      )}

      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
      {loi && <p role="alert">{loi}</p>}

      {sua && (
        <form key={sua.id ?? 0} className="khoi bieu-mau" style={{ marginBottom: 16 }} onSubmit={luu}>
          <h2>{sua.id ? `Cập nhật ${c.ten.toLowerCase()}` : `Thêm ${c.ten.toLowerCase()} mới`}</h2>
          <label>Mã<input name="ma" required maxLength={20} defaultValue={sua.ma} /></label>
          {!lop && <label>Tên<input name="ten" required maxLength={200} defaultValue={sua.ten ?? ''} /></label>}
          <label>{c.cha}<select name="cha_id" required defaultValue={sua.cha_id ?? ''}><option value="">Chọn</option>
            {lc.filter(x => x.nhom === 'CHA').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
          {c.so && <label>{c.so}<input name="so" type="number" required min={1} max={lop ? 500 : 20} defaultValue={sua.so ?? ''} /></label>}
          {lop && <label>Học kỳ<input name="hoc_ky" required maxLength={20} placeholder="2026-2027.1" defaultValue={sua.hoc_ky ?? ''} /></label>}
          {lop && <label>Giảng viên<select name="gv" defaultValue={sua.giang_vien_id ?? ''}><option value="">Chưa phân công</option>
            {lc.filter(x => x.nhom === 'GV').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>}
          <p><button>Lưu</button> <button type="button" onClick={() => setSua(null)}>Hủy</button></p>
        </form>
      )}

      <section className="khoi">
        <div className="dt-thanh-loc">
          <div className="dt-loc-trai">
            <div className="dt-o-tim">
              <SearchIcon size={14} />
              <input
                placeholder={`Tìm mã hoặc tên ${c.ten.toLowerCase()}...`}
                value={tuKhoa}
                onChange={e => setTuKhoa(e.target.value)}
              />
            </div>
            {hocPhan && (
              <div className="dt-loc-pills">
                <button
                  type="button"
                  className={trangThaiLoc === 'ALL' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('ALL')}
                >
                  Tất cả ({ds.length})
                </button>
                <button
                  type="button"
                  className={trangThaiLoc === 'DA_DUYET' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('DA_DUYET')}
                >
                  Đã duyệt ({soDaDuyet})
                </button>
                <button
                  type="button"
                  className={trangThaiLoc === 'NHAP' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('NHAP')}
                >
                  Chờ duyệt ({soChoDuyet})
                </button>
              </div>
            )}
          </div>
          <span style={{ fontSize: 12.5, color: '#64748b' }}>Hiển thị {dsLoc.length} {c.ten.toLowerCase()}</span>
        </div>

        <div className="cuon">
          <table className="tq-bang">
            <thead>
              <tr>
                <th>Mã</th>
                <th>{c.ten}</th>
                <th>{c.cha}</th>
                {c.so && <th>{c.so}</th>}
                {lop && <><th>Học kỳ</th><th>Giảng viên</th></>}
                {hocPhan && <th>Trạng thái</th>}
                <th>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {dsLoc.map(d => {
                const dsTq = mapTq.get(d.id)
                return (
                  <tr key={d.id}>
                    <td><strong>{d.ma}</strong></td>
                    <td>
                      <strong>{d.ten}</strong>
                      {hocPhan && dsTq && dsTq.length > 0 && (
                        <span className="dt-ten-phu">Tiên quyết: {dsTq.join(', ')}</span>
                      )}
                    </td>
                    <td>{d.ten_cha}</td>
                    {c.so && <td>{d.so}</td>}
                    {lop && <><td>{d.hoc_ky}</td><td>{d.ten_giang_vien ?? 'Chưa phân công'}</td></>}
                    {hocPhan && (
                      <td>
                        <span className={d.trang_thai === 'DA_DUYET' ? 'dt-tag-xanh' : 'dt-tag-cam'}>
                          {d.trang_thai === 'DA_DUYET' ? 'Đã duyệt' : 'Chờ duyệt'}
                        </span>
                      </td>
                    )}
                    <td>
                      {suaDuoc && (
                        <button type="button" className="dt-nut-sua" onClick={() => setSua(d)}>
                          Chỉnh sửa
                        </button>
                      )}
                      {d.trang_thai === 'NHAP' && quyen.includes('HOC_PHAN_DUYET') && (
                        <button
                          type="button"
                          className="dt-nut-duyet"
                          onClick={() => daoTaoApi.duyet(d.id).then(() => xong('Duyệt học phần thành công.'), baoLoi)}
                        >
                          Duyệt
                        </button>
                      )}
                    </td>
                  </tr>
                )
              })}
              {!dsLoc.length && (
                <tr><td colSpan={8}>Chưa có dữ liệu trong phạm vi của bạn.</td></tr>
              )}
            </tbody>
          </table>
        </div>
      </section>
    </>
  )
}
