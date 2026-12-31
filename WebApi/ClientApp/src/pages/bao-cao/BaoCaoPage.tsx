import { useEffect, useMemo, useState } from 'react'
import { GraphIcon, DownloadIcon, FileIcon } from '@primer/octicons-react'
import { zipSync, strToU8 } from 'fflate'
import { AppButton, Button, DaiTheSoLieu, Page, PageCaption } from '../../components-ui'
import { baoCaoApi, type BaoCao, type BaoCaoHocVu } from '../../api/baoCaoApi'
import './BaoCaoPage.css'

const so = (value: number | null | undefined) => (value ?? 0).toLocaleString('vi-VN')
const tien = (value: number | null | undefined) => `${so(value)} đ`

type Sheet = { name: string; rows: (string | number)[][] }

function cacBang(data: BaoCao): Sheet[] {
  const sheets: Sheet[] = []
  const hv = data.hoc_vu
  if (hv) {
    sheets.push({
      name: 'Hoc vu',
      rows: [
        ['Chỉ số', 'Giá trị'],
        ['Học kỳ', hv.hoc_ky], ['Tổng sinh viên', hv.tong_sv], ['Đang học', hv.dang_hoc],
        ['Đã tốt nghiệp', hv.da_tot_nghiep], ['Sinh viên đã đăng ký', hv.so_sv_dang_ky],
        ['Cảnh báo học vụ', hv.canh_bao_hoc_vu], ['Lượt đạt', hv.luot_dat], ['Lượt trượt', hv.luot_truot],
        ['Tỷ lệ đạt (%)', hv.ty_le_dat ?? 0],
        [],
        ['Theo khóa', 'Tổng sinh viên', 'Đang học', 'Đã tốt nghiệp'],
        ...hv.theo_khoa_hoc.map(row => [`K${row.khoa_hoc}`, row.tong_sv, row.dang_hoc, row.da_tot_nghiep]),
        [],
        ['Theo khoa', 'Tổng sinh viên', 'Đang học', 'Đã tốt nghiệp'],
        ...hv.theo_khoa.map(row => [row.ten_khoa, row.tong_sv, row.dang_hoc, row.da_tot_nghiep]),
      ],
    })
  }
  if (data.giang_vien) {
    sheets.push({
      name: 'Giang vien',
      rows: [
        ['Học kỳ', data.giang_vien.hoc_ky],
        ['Tổng giảng viên', data.giang_vien.tong_giang_vien],
        ['Tổng lớp', data.giang_vien.tong_lop],
        ['Tổng tín chỉ phân công', data.giang_vien.tong_tin_chi],
        [],
        ['Mã GV', 'Họ tên', 'Bộ môn', 'Học vị', 'Trạng thái', 'Số lớp', 'Tín chỉ'],
        ...data.giang_vien.danh_sach.map(row => [
          row.ma_gv, row.ho_ten, row.ten_bo_mon, row.hoc_vi ?? '', row.trang_thai, row.so_lop, row.tong_tin_chi,
        ]),
      ],
    })
  }
  if (data.tai_chinh) {
    const finance = data.tai_chinh
    sheets.push({
      name: 'Tai chinh',
      rows: [
        ['Chỉ số', 'Giá trị'],
        ['Học kỳ', finance.hoc_ky], ['Số phiếu', finance.so_phieu], ['Phải đóng', finance.phai_dong],
        ['Đã đóng', finance.da_dong], ['Còn nợ', finance.con_no], ['Đã thanh toán', finance.da_thanh_toan],
        ['Quá hạn', finance.qua_han], ['Đóng một phần', finance.dong_mot_phan], ['Chưa đóng', finance.chua_dong],
      ],
    })
  }
  if (data.khao_thi) {
    sheets.push({
      name: 'Khao thi',
      rows: [
        ['Chỉ số', 'Giá trị'],
        ['Học kỳ', data.khao_thi.hoc_ky], ['Tổng lịch thi', data.khao_thi.tong_lich],
        ['Đã công bố', data.khao_thi.da_cong_bo], ['Bản nháp', data.khao_thi.ban_nhap],
        ['Lớp chưa có lịch', data.khao_thi.lop_chua_co_lich], ['Tổng thí sinh', data.khao_thi.tong_thi_sinh],
        ['Đã xếp chỗ', data.khao_thi.da_xep_cho],
        [],
        ['Ngày thi', 'Số lịch thi', 'Số thí sinh'],
        ...data.khao_thi.theo_ngay.map(row => [row.ngay_thi, row.so_lich, row.so_thi_sinh]),
      ],
    })
  }
  return sheets
}

function csvValue(value: string | number) {
  let text = String(value)
  if (/^[\s]*[=+\-@]/.test(text)) text = `'${text}`
  return `"${text.replaceAll('"', '""')}"`
}

function taiCsv(data: BaoCao) {
  const rows = cacBang(data).flatMap(sheet => [[sheet.name], ...sheet.rows, []])
  const blob = new Blob(['\uFEFF', rows.map(row => row.map(csvValue).join(',')).join('\r\n')], { type: 'text/csv;charset=utf-8' })
  taiBlob(blob, `bao-cao-${data.hoc_ky ?? 'tong-hop'}.csv`)
}

function xml(value: string) {
  return value
    .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, '')
    .replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&apos;')
}

function cotExcel(index: number) {
  let name = ''
  while (index > 0) {
    const mod = (index - 1) % 26
    name = String.fromCharCode(65 + mod) + name
    index = Math.floor((index - 1) / 26)
  }
  return name
}

function taoTrangTinh(rows: (string | number)[][]) {
  const body = rows.map((row, rowIndex) => `<row r="${rowIndex + 1}">${row.map((value, colIndex) => {
    const ref = `${cotExcel(colIndex + 1)}${rowIndex + 1}`
    if (typeof value === 'number' && Number.isFinite(value)) return `<c r="${ref}"><v>${value}</v></c>`
    return `<c r="${ref}" t="inlineStr"><is><t xml:space="preserve">${xml(String(value ?? ''))}</t></is></c>`
  }).join('')}</row>`).join('')
  return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>${body}</sheetData></worksheet>`
}

function taiExcel(data: BaoCao) {
  const sheets = cacBang(data)
  const workbookSheets = sheets.map((sheet, index) => `<sheet name="${xml(sheet.name)}" sheetId="${index + 1}" r:id="rId${index + 1}"/>`).join('')
  const relationships = sheets.map((_, index) => `<Relationship Id="rId${index + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${index + 1}.xml"/>`).join('')
  const types = sheets.map((_, index) => `<Override PartName="/xl/worksheets/sheet${index + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>`).join('')
  const files: Record<string, Uint8Array> = {
    '[Content_Types].xml': strToU8(`<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>${types}</Types>`),
    '_rels/.rels': strToU8('<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'),
    'xl/workbook.xml': strToU8(`<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>${workbookSheets}</sheets></workbook>`),
    'xl/_rels/workbook.xml.rels': strToU8(`<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${relationships}</Relationships>`),
  }
  sheets.forEach((sheet, index) => { files[`xl/worksheets/sheet${index + 1}.xml`] = strToU8(taoTrangTinh(sheet.rows)) })
  const buffer = zipSync(files)
  taiBlob(new Blob([buffer], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' }), `bao-cao-${data.hoc_ky ?? 'tong-hop'}.xlsx`)
}

async function taiPdf(data: BaoCao) {
  const body: (string | number)[][] = [['Nhóm', 'Chỉ số', 'Giá trị']]
  const hv = data.hoc_vu
  if (hv) {
    body.push(
      ['Học vụ', 'Tổng sinh viên', hv.tong_sv],
      ['Học vụ', 'Đang học', hv.dang_hoc],
      ['Học vụ', 'Đã tốt nghiệp', hv.da_tot_nghiep],
      ['Học vụ', 'Đã đăng ký', hv.so_sv_dang_ky],
      ['Học vụ', 'Cảnh báo học vụ', hv.canh_bao_hoc_vu],
      ['Kết quả', 'Lượt đạt', hv.luot_dat],
      ['Kết quả', 'Lượt trượt', hv.luot_truot],
      ['Kết quả', 'Tỷ lệ đạt (%)', hv.ty_le_dat ?? 0],
    )
    hv.theo_khoa_hoc.forEach(row => body.push(['Theo khóa', `K${row.khoa_hoc}`, `${row.tong_sv} sinh viên`]))
  }
  if (data.giang_vien) {
    body.push(
      ['Giảng viên', 'Tổng giảng viên', data.giang_vien.tong_giang_vien],
      ['Giảng viên', 'Tổng lớp', data.giang_vien.tong_lop],
      ['Giảng viên', 'Tổng tín chỉ', data.giang_vien.tong_tin_chi],
    )
    data.giang_vien.danh_sach.forEach(row => body.push(['Giảng viên', row.ho_ten, `${row.so_lop} lớp, ${row.tong_tin_chi} tín chỉ`]))
  }
  if (data.tai_chinh) {
    body.push(
      ['Tài chính', 'Số phiếu', data.tai_chinh.so_phieu],
      ['Tài chính', 'Phải đóng', tien(data.tai_chinh.phai_dong)],
      ['Tài chính', 'Đã đóng', tien(data.tai_chinh.da_dong)],
      ['Tài chính', 'Còn nợ', tien(data.tai_chinh.con_no)],
      ['Tài chính', 'Phiếu quá hạn', data.tai_chinh.qua_han],
    )
  }
  if (data.khao_thi) {
    body.push(
      ['Khảo thí', 'Tổng lịch thi', data.khao_thi.tong_lich],
      ['Khảo thí', 'Đã công bố', data.khao_thi.da_cong_bo],
      ['Khảo thí', 'Bản nháp', data.khao_thi.ban_nhap],
      ['Khảo thí', 'Lớp chưa có lịch', data.khao_thi.lop_chua_co_lich],
      ['Khảo thí', 'Tổng thí sinh', data.khao_thi.tong_thi_sinh],
      ['Khảo thí', 'Đã xếp chỗ', data.khao_thi.da_xep_cho],
    )
  }
  const [pdfMake, pdfFonts] = await Promise.all([
    import('pdfmake/build/pdfmake'),
    import('pdfmake/build/vfs_fonts'),
  ])
  pdfMake.addVirtualFileSystem(pdfFonts.default.pdfMake.vfs)
  pdfMake.createPdf({
    pageOrientation: 'landscape',
    content: [
      { text: `BÁO CÁO TỔNG HỢP - ${data.hoc_ky ?? 'Toàn bộ học kỳ'}`, style: 'header' },
      { text: `Ngày xuất: ${new Date().toLocaleDateString('vi-VN')}`, margin: [0, 0, 0, 12] },
      { table: { headerRows: 1, widths: ['auto', '*', 'auto'], body }, layout: 'lightHorizontalLines' },
    ],
    styles: { header: { fontSize: 16, bold: true, margin: [0, 0, 0, 8] } },
    defaultStyle: { font: 'Roboto', fontSize: 9 },
  }).download(`bao-cao-${data.hoc_ky ?? 'tong-hop'}.pdf`)
}

function taiBlob(blob: Blob, ten: string) {
  const url = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = url
  link.download = ten
  link.click()
  window.setTimeout(() => URL.revokeObjectURL(url), 1000)
}

function TheNhom({ hocVu }: { hocVu: BaoCaoHocVu }) {
  return <div className="bc-bang cuon">
    <table>
      <caption>Thống kê theo khóa học</caption>
      <thead><tr><th>Khóa</th><th>Tổng sinh viên</th><th>Đang học</th><th>Đã tốt nghiệp</th></tr></thead>
      <tbody>{hocVu.theo_khoa_hoc.map(row => <tr key={row.khoa_hoc}>
        <td>K{row.khoa_hoc}</td><td>{so(row.tong_sv)}</td><td>{so(row.dang_hoc)}</td><td>{so(row.da_tot_nghiep)}</td>
      </tr>)}</tbody>
    </table>
  </div>
}

export default function BaoCaoPage() {
  const [report, setReport] = useState<BaoCao>()
  const [hocKy, setHocKy] = useState('')
  const [dangTai, setDangTai] = useState(true)
  const [loi, setLoi] = useState('')
  const [exportLoi, setExportLoi] = useState('')

  useEffect(() => {
    let active = true
    setDangTai(true)
    setReport(undefined)
    baoCaoApi.lay(hocKy || undefined).then(data => {
      if (!active) return
      setReport(data)
      setLoi('')
      if (!hocKy && data.hoc_ky) setHocKy(data.hoc_ky)
    }, (e: Error) => { if (active) setLoi(e.message) }).finally(() => { if (active) setDangTai(false) })
    return () => { active = false }
  }, [hocKy])

  const hocKyOptions = useMemo(() => report?.danh_sach_hoc_ky ?? [], [report])
  const coBaoCao = !!report && (!!report.hoc_vu || !!report.giang_vien || !!report.tai_chinh || !!report.khao_thi)
  const xuat = async (type: 'csv' | 'excel' | 'pdf') => {
    if (!report) return
    try {
      setExportLoi('')
      if (type === 'csv') taiCsv(report)
      else if (type === 'excel') taiExcel(report)
      else await taiPdf(report)
    } catch (e) {
      setExportLoi(e instanceof Error ? e.message : 'Không thể tạo tệp báo cáo.')
    }
  }

  return (
    <Page>
      <PageCaption tieuDe="Báo cáo & thống kê" moTa="Số liệu tổng hợp được lọc theo phạm vi quyền; báo cáo tài chính chỉ hiện cho tài khoản được cấp quyền quản lý tài chính.">
        <label className="bc-hoc-ky">Học kỳ
          <select aria-label="Chọn học kỳ báo cáo" value={hocKy} onChange={e => setHocKy(e.target.value)}>
            {!hocKyOptions.some(item => item.hoc_ky === hocKy) && hocKy && <option value={hocKy}>{hocKy}</option>}
            {hocKyOptions.map(item => <option key={item.hoc_ky} value={item.hoc_ky}>{item.hoc_ky}</option>)}
          </select>
        </label>
        <div className="bc-xuat">
          <Button bienThe="vien" onClick={() => void xuat('csv')} disabled={!coBaoCao || dangTai}><DownloadIcon size={14} />CSV</Button>
          <Button bienThe="vien" onClick={() => void xuat('excel')} disabled={!coBaoCao || dangTai}><FileIcon size={14} />Excel</Button>
          <AppButton onClick={() => void xuat('pdf')} disabled={!coBaoCao || dangTai}><GraphIcon size={14} />PDF</AppButton>
        </div>
      </PageCaption>
      {loi && <p className="bc-loi" role="alert">{loi}</p>}
      {exportLoi && <p className="bc-loi" role="alert">{exportLoi}</p>}
      {dangTai && <p className="bc-trong">Đang tải báo cáo...</p>}
      {!dangTai && !loi && !coBaoCao && <p className="bc-trong">Không có nhóm báo cáo nào trong phạm vi quyền hiện tại.</p>}

      {!dangTai && report?.hoc_vu && <section className="bc-nhom">
        <header><h2>Học vụ & kết quả học tập</h2><span>Học kỳ {report.hoc_vu.hoc_ky}</span></header>
        <div className="bc-kpi">
          <DaiTheSoLieu nhan="Sinh viên trong phạm vi" giaTri={so(report.hoc_vu.tong_sv)} />
          <DaiTheSoLieu nhan="Đang học" giaTri={so(report.hoc_vu.dang_hoc)} bienThe="xanh-la" />
          <DaiTheSoLieu nhan="Đã tốt nghiệp" giaTri={so(report.hoc_vu.da_tot_nghiep)} bienThe="tim" />
          <DaiTheSoLieu nhan="Đã đăng ký học kỳ" giaTri={so(report.hoc_vu.so_sv_dang_ky)} bienThe="cam" />
          <DaiTheSoLieu nhan="Cảnh báo học vụ" giaTri={so(report.hoc_vu.canh_bao_hoc_vu)} bienThe="do" />
          <DaiTheSoLieu nhan="Tỷ lệ đạt" giaTri={`${so(report.hoc_vu.ty_le_dat)}%`} chiTiet={`${so(report.hoc_vu.luot_dat)} đạt / ${so(report.hoc_vu.luot_truot)} trượt`} />
        </div>
        <TheNhom hocVu={report.hoc_vu} />
        <div className="bc-bang cuon">
          <table><caption>Thống kê theo khoa</caption>
            <thead><tr><th>Khoa</th><th>Tổng sinh viên</th><th>Đang học</th><th>Đã tốt nghiệp</th></tr></thead>
            <tbody>{report.hoc_vu.theo_khoa.map(row => <tr key={row.khoa_id}>
              <td>{row.ten_khoa}</td><td>{so(row.tong_sv)}</td><td>{so(row.dang_hoc)}</td><td>{so(row.da_tot_nghiep)}</td>
            </tr>)}</tbody>
          </table>
        </div>
      </section>}

      {!dangTai && report?.giang_vien && <section className="bc-nhom">
        <header><h2>Khối lượng giảng viên</h2><span>Học kỳ {report.giang_vien.hoc_ky}</span></header>
        <div className="bc-kpi">
          <DaiTheSoLieu nhan="Giảng viên" giaTri={so(report.giang_vien.tong_giang_vien)} />
          <DaiTheSoLieu nhan="Lớp được phân công" giaTri={so(report.giang_vien.tong_lop)} bienThe="tim" />
          <DaiTheSoLieu nhan="Tín chỉ phân công" giaTri={so(report.giang_vien.tong_tin_chi)} bienThe="xanh-la" />
        </div>
        <div className="bc-bang cuon">
          <table><caption>Khối lượng theo giảng viên</caption>
            <thead><tr><th>Mã GV</th><th>Họ tên</th><th>Bộ môn</th><th>Học vị</th><th>Trạng thái</th><th>Số lớp</th><th>Tín chỉ</th></tr></thead>
            <tbody>{report.giang_vien.danh_sach.map(row => <tr key={row.ma_gv}>
              <td>{row.ma_gv}</td><td>{row.ho_ten}</td><td>{row.ten_bo_mon}</td><td>{row.hoc_vi ?? '—'}</td>
              <td>{row.trang_thai}</td><td>{so(row.so_lop)}</td><td>{so(row.tong_tin_chi)}</td>
            </tr>)}</tbody>
          </table>
        </div>
      </section>}

      {!dangTai && report?.tai_chinh && <section className="bc-nhom">
        <header><h2>Tài chính & học phí</h2><span>Học kỳ {report.tai_chinh.hoc_ky}</span></header>
        <div className="bc-kpi">
          <DaiTheSoLieu nhan="Số phiếu" giaTri={so(report.tai_chinh.so_phieu)} />
          <DaiTheSoLieu nhan="Phải đóng" giaTri={tien(report.tai_chinh.phai_dong)} bienThe="tim" />
          <DaiTheSoLieu nhan="Đã đóng" giaTri={tien(report.tai_chinh.da_dong)} bienThe="xanh-la" />
          <DaiTheSoLieu nhan="Còn nợ" giaTri={tien(report.tai_chinh.con_no)} bienThe="cam" />
          <DaiTheSoLieu nhan="Phiếu quá hạn" giaTri={so(report.tai_chinh.qua_han)} bienThe="do" />
        </div>
        <div className="bc-tinh-trang" aria-label="Trạng thái phiếu học phí">
          <span>Đã thanh toán: <strong>{so(report.tai_chinh.da_thanh_toan)}</strong></span>
          <span>Đóng một phần: <strong>{so(report.tai_chinh.dong_mot_phan)}</strong></span>
          <span>Chưa đóng: <strong>{so(report.tai_chinh.chua_dong)}</strong></span>
        </div>
      </section>}

      {!dangTai && report?.khao_thi && <section className="bc-nhom">
        <header><h2>Khảo thí & lịch thi</h2><span>Học kỳ {report.khao_thi.hoc_ky}</span></header>
        <div className="bc-kpi">
          <DaiTheSoLieu nhan="Tổng lịch thi" giaTri={so(report.khao_thi.tong_lich)} />
          <DaiTheSoLieu nhan="Đã công bố" giaTri={so(report.khao_thi.da_cong_bo)} bienThe="xanh-la" />
          <DaiTheSoLieu nhan="Bản nháp" giaTri={so(report.khao_thi.ban_nhap)} bienThe="cam" />
          <DaiTheSoLieu nhan="Lớp chưa có lịch" giaTri={so(report.khao_thi.lop_chua_co_lich)} bienThe="do" />
          <DaiTheSoLieu nhan="Thí sinh" giaTri={so(report.khao_thi.tong_thi_sinh)} />
          <DaiTheSoLieu nhan="Đã xếp chỗ" giaTri={so(report.khao_thi.da_xep_cho)} bienThe="tim" />
        </div>
        <div className="bc-bang cuon">
          <table><caption>Lịch thi theo ngày</caption>
            <thead><tr><th>Ngày thi</th><th>Số lịch thi</th><th>Số thí sinh</th></tr></thead>
            <tbody>{report.khao_thi.theo_ngay.map(row => <tr key={row.ngay_thi}>
              <td>{new Date(`${row.ngay_thi}T00:00:00`).toLocaleDateString('vi-VN')}</td>
              <td>{so(row.so_lich)}</td><td>{so(row.so_thi_sinh)}</td>
            </tr>)}</tbody>
          </table>
        </div>
      </section>}
    </Page>
  )
}
